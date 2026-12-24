"""One run at a time on a shared part of the machine: locks that every agent takes.

Three locks. The first two were set by the author on 23 Dec 2026, the third on 24 Dec 2026, when many agents
at once filled every core:

    gpu     any command that puts work on the graphics card
    lake    any `lake` command (`lake build`, `lake env lean <file>`, `lake exe ...`): Lean fills the processor
            and the memory
    cpu     any experiment on the processor: a notebook run with `nbconvert`, a training or a sweep in Python

A run under `cpu` gets a cap on its threads, so that one run does not take every core: a quarter of the cores
for the number libraries of Python (`OMP_NUM_THREADS` and the like; a value already set is kept).

A run under `lake` starts **one Lean process at a time** (the author, 24 Dec 2026: the machine crashed when
three started together). One `lake build` starts as many Lean processes as it has worker threads, and each
loads its own copy of Mathlib, a few gigabytes; the lock allowed one `lake`, not one Lean. So the wrapper sets
`LEAN_NUM_THREADS=1`, also over a value already set, and three more things:

    before the start   it waits until 3 GB of memory are free, and gives up with exit code 75 after 20 minutes
    before the start   it says how many Lean processes already run outside the lock (an editor, a stray run)
    after the run      it says the largest number of Lean processes that ran at once, counted every 2 seconds

`MACHINE_LOCK_THREADS=<n>` sets the threads of either lock by hand, for a machine with more memory.

A command that runs under a lock may take the same lock again: the wrapper marks its command with
`MACHINE_LOCK_HELD_<LOCK>=1`, and a `run` that finds the mark starts its command at once. So a script that
starts Lean itself (`scripts/print_axioms.py`) takes the lock in its own code, and it is safe with or without
the wrapper round it. Under `CI=true` there is no lock and no wait: the runner is not shared.

    python scripts/machine_lock.py gpu run -- <command> [arguments ...]     # wait for the card, run, release
    python scripts/machine_lock.py lake run -- lake build                   # from the folder `book/`
    python scripts/machine_lock.py cpu run -- python -m jupyter nbconvert --to notebook --execute --inplace x.ipynb
    python scripts/machine_lock.py gpu status                               # who holds the card now
    python scripts/machine_lock.py status                                   # all three locks

`run` waits until no other `run` holds the same lock, then starts the command in the current folder and passes
on its exit code. A lock is a lock of the operating system on a file in `.git/` (`gpu.lock`, `lake.lock`), held
by this wrapper while the command runs. The system drops it when the wrapper ends, also when it is killed, so
a crashed run cannot leave the card or the build locked. The files are inside `.git`, so they are never
committed and every session in this checkout sees them.

Examples:

    python scripts/machine_lock.py gpu run -- "C:/ProgramData/miniconda3/python.exe" train.py --device cuda
    python scripts/machine_lock.py gpu run -- "C:/ProgramData/miniconda3/python.exe" -m jupyter nbconvert \
        --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base my_notebook.ipynb
    cd book && python ../scripts/machine_lock.py lake run -- lake env lean "why-networks-obey-it/folds/TentWave.lean"

A run that does not go through this wrapper is not seen by it. The rule for agents is in `CLAUDE.md`
("Who does what").
"""

import json
import os
import subprocess
import sys
import threading
import time
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESOURCES = {"gpu": "the graphics card", "lake": "the Lean build", "cpu": "the processor"}
# The environment variables that cap the threads of a run. `lake build` runs one Lean process per worker thread.
THREAD_VARIABLES = {
    "lake": ["LEAN_NUM_THREADS"],
    "cpu": ["OMP_NUM_THREADS", "MKL_NUM_THREADS", "OPENBLAS_NUM_THREADS", "NUMEXPR_NUM_THREADS"],
}
LEAN_PROCESSES_AT_ONCE = 1
SHARE_OF_THE_CORES_FOR_PYTHON = 4
FREE_MEMORY_NEEDED_IN_GB = {"lake": 3.0}
SECONDS_TO_WAIT_FOR_MEMORY = 1200
SECONDS_BETWEEN_COUNTS = 2
EXIT_CODE_NOT_ENOUGH_MEMORY = 75
SECONDS_BETWEEN_TRIES = 5
SECONDS_BETWEEN_MESSAGES = 60


def try_to_lock(handle) -> bool:
    """Take the lock without waiting. True if this process now holds it."""
    try:
        if os.name == "nt":
            import msvcrt
            handle.seek(0)
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
        return True
    except OSError:
        return False


def unlock(handle) -> None:
    try:
        if os.name == "nt":
            import msvcrt
            handle.seek(0)
            msvcrt.locking(handle.fileno(), msvcrt.LK_UNLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle.fileno(), fcntl.LOCK_UN)
    except OSError:
        pass


def get_lock_file(resource: str) -> Path:
    return ROOT / ".git" / f"{resource}.lock"


def get_holder_file(resource: str) -> Path:
    """Who holds the lock, for `status` and for the waiting message."""
    return ROOT / ".git" / f"{resource}.lock.holder.json"


def read_holder(resource: str) -> str:
    try:
        holder = json.loads(get_holder_file(resource).read_text(encoding="utf-8"))
        return f"{holder['command']} (since {holder['since']}, wrapper pid {holder['pid']})"
    except (OSError, ValueError, KeyError):
        return "another run"


def open_lock_file(resource: str):
    lock = get_lock_file(resource)
    if not lock.exists():
        lock.write_bytes(b"\0")
    return open(lock, "r+b")


def get_held_mark(resource: str) -> str:
    """The environment variable that tells a command it already runs under this lock."""
    return f"MACHINE_LOCK_HELD_{resource.upper()}"


def is_lock_not_needed(resource: str) -> bool:
    """True when this process already runs under the lock, or on a CI runner, which is not shared."""
    return bool(os.environ.get(get_held_mark(resource))) or os.environ.get("CI", "").lower() == "true"


def environment_with_capped_threads(resource: str) -> dict[str, str]:
    """The environment of the run: as ours, with the thread variables of this lock set, and the mark of the lock.

    For `lake` the value is forced to one Lean process, also over a value already set. For `cpu` a value already
    set is kept.
    """
    environment = dict(os.environ)
    environment[get_held_mark(resource)] = "1"
    by_hand = os.environ.get("MACHINE_LOCK_THREADS")
    if resource == "lake":
        for variable in THREAD_VARIABLES[resource]:
            environment[variable] = by_hand or str(LEAN_PROCESSES_AT_ONCE)
    elif resource in THREAD_VARIABLES:
        threads = by_hand or str(max(1, (os.cpu_count() or 4) // SHARE_OF_THE_CORES_FOR_PYTHON))
        for variable in THREAD_VARIABLES[resource]:
            environment.setdefault(variable, threads)
    return environment


def get_free_memory_in_gb() -> float | None:
    """The memory the system can still give out, in gigabytes; None where it cannot be read."""
    try:
        if os.name == "nt":
            import ctypes

            class MemoryStatus(ctypes.Structure):
                _fields_ = [("length", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
                    (name, ctypes.c_ulonglong) for name in (
                        "total_physical", "free_physical", "total_page_file", "free_page_file",
                        "total_virtual", "free_virtual", "free_extended_virtual")]

            memory_status = MemoryStatus()
            memory_status.length = ctypes.sizeof(MemoryStatus)
            if not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(memory_status)):
                return None
            return memory_status.free_physical / 2**30
        for line in Path("/proc/meminfo").read_text().splitlines():
            if line.startswith("MemAvailable:"):
                return int(line.split()[1]) / 2**20
    except (OSError, ValueError, AttributeError):
        pass
    return None


def count_lean_processes() -> int | None:
    """How many Lean processes run on the machine now, ours or not; None where they cannot be counted."""
    try:
        if os.name == "nt":
            listing = subprocess.run(
                ["tasklist", "/FI", "IMAGENAME eq lean.exe", "/FO", "CSV", "/NH"],
                capture_output=True, text=True, timeout=20).stdout
            return sum(1 for line in listing.splitlines() if line.lower().startswith('"lean.exe"'))
        listing = subprocess.run(["pgrep", "-x", "lean"], capture_output=True, text=True, timeout=20).stdout
        return len(listing.split())
    except (OSError, subprocess.SubprocessError):
        return None


def wait_for_free_memory(resource: str) -> bool:
    """Wait until the memory this lock needs is free. False when it did not come free in time."""
    needed = FREE_MEMORY_NEEDED_IN_GB.get(resource)
    waited = 0
    while needed is not None:
        free = get_free_memory_in_gb()
        if free is None or free >= needed:
            break
        if waited >= SECONDS_TO_WAIT_FOR_MEMORY:
            print(f"machine_lock: not started: {free:.1f} GB of memory free, {needed:.0f} GB needed, "
                  f"after {waited} s of waiting", flush=True)
            return False
        if waited % SECONDS_BETWEEN_MESSAGES == 0:
            print(f"machine_lock: waiting for memory, {free:.1f} GB free, {needed:.0f} GB needed", flush=True)
        time.sleep(SECONDS_BETWEEN_TRIES)
        waited += SECONDS_BETWEEN_TRIES
    return True


def run_and_count_lean_processes(command: list[str], environment: dict[str, str]) -> int:
    """Run a `lake` command and say the largest number of Lean processes seen at once while it ran."""
    already_running = count_lean_processes()
    if already_running:
        print(f"machine_lock: {already_running} Lean process(es) already run outside the lock "
              "(an editor, or a run that did not take the lock)", flush=True)
    most_at_once, is_finished = [0], threading.Event()

    def keep_counting() -> None:
        while not is_finished.wait(SECONDS_BETWEEN_COUNTS):
            most_at_once[0] = max(most_at_once[0], count_lean_processes() or 0)

    counter = threading.Thread(target=keep_counting, daemon=True)
    counter.start()
    try:
        return subprocess.call(command, env=environment)
    finally:
        is_finished.set()
        counter.join(timeout=30)
        print(f"machine_lock: at most {most_at_once[0]} Lean process(es) ran at once "
              f"({already_running or 0} of them from outside the lock)", flush=True)


def run(resource: str, command: list[str]) -> int:
    if is_lock_not_needed(resource):
        return subprocess.call(command)
    handle = open_lock_file(resource)
    name, holder_file = RESOURCES[resource], get_holder_file(resource)
    waited = 0
    while not try_to_lock(handle):
        if waited % SECONDS_BETWEEN_MESSAGES == 0:
            print(f"machine_lock: waiting for {name}, held by {read_holder(resource)}", flush=True)
        time.sleep(SECONDS_BETWEEN_TRIES)
        waited += SECONDS_BETWEEN_TRIES
    try:
        holder_file.write_text(json.dumps({
            "command": " ".join(command)[:300], "pid": os.getpid(),
            "since": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        }), encoding="utf-8")
        print(f"machine_lock: {name} is ours after {waited} s", flush=True)
        if not wait_for_free_memory(resource):
            return EXIT_CODE_NOT_ENOUGH_MEMORY
        environment = environment_with_capped_threads(resource)
        if resource == "lake":
            return run_and_count_lean_processes(command, environment)
        return subprocess.call(command, env=environment)
    finally:
        try:
            holder_file.unlink()
        except OSError:
            pass
        unlock(handle)
        handle.close()


def status(resource: str) -> int:
    handle = open_lock_file(resource)
    if try_to_lock(handle):
        unlock(handle)
        print(f"machine_lock: {RESOURCES[resource]} is free")
    else:
        print(f"machine_lock: {RESOURCES[resource]} is held by {read_holder(resource)}")
    handle.close()
    return 0


def main(arguments: list[str]) -> int:
    if arguments == ["status"]:
        return max(status(resource) for resource in RESOURCES)
    if len(arguments) >= 2 and arguments[0] in RESOURCES:
        resource, action, command = arguments[0], arguments[1], arguments[2:]
        if action == "status":
            return status(resource)
        if action == "run":
            if command[:1] == ["--"]:
                command = command[1:]
            if not command:
                print("machine_lock: no command after `run --`")
                return 2
            return run(resource, command)
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
