"""One run at a time on a shared part of the machine: locks that every agent takes.

Two locks, set by the author on 23 Dec 2026 in place of a cap on the number of agents:

    gpu     any command that puts work on the graphics card
    lake    any `lake` command (`lake build`, `lake env lean <file>`, `lake exe ...`): Lean fills the processor
            and the memory

    python scripts/machine_lock.py gpu run -- <command> [arguments ...]     # wait for the card, run, release
    python scripts/machine_lock.py lake run -- lake build                   # from the folder `book/`
    python scripts/machine_lock.py gpu status                               # who holds the card now
    python scripts/machine_lock.py status                                   # both locks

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
import time
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESOURCES = {"gpu": "the graphics card", "lake": "the Lean build"}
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


def run(resource: str, command: list[str]) -> int:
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
        return subprocess.call(command)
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
