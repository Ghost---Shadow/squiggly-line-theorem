# Notes for agents working in this repository

> "All models are wrong, but some are useful." (George E. P. Box)

## Finding a theorem

Do not read whole Lean files to find out what is proved. Ask the search tool. It parses the
sources each run, needs no Lean build, and prints YAML (`--json` for JSON).

```bash
python scripts/find_theorem.py search share token        # by words, best first
python scripts/find_theorem.py show every_token_gets_a_share --used-by
python scripts/find_theorem.py define COVERS_WITHIN      # a definition and the theorems about it
python scripts/find_theorem.py chapter 37                # the Lean names a book chapter mentions
python scripts/find_theorem.py search --statement LipschitzWith --folder Theorem
```

An old name from before the rename of 24 Nov 2026 finds the new one. The same index as a
page, with a glossary of every definition, is `book/notes/theorem-index.md`. It is generated, and CI
fails when it is out of date. After a change to a Lean file or to a book chapter, run `python
scripts/find_theorem.py index --write` and commit the page with the change. A hook can do the
first half: `scripts/refresh_theorem_index.py` says how to set it up. The tool does not know
Mathlib, and `--help` says what else it misses.

A Lean statement quoted in a Markdown file goes out of date when the source changes.
`python scripts/sync_lean_blocks.py` lists the quotes that are no longer the text of the theorem
they name, and `--write` rewrites them from the source (`--complete` also fills in quotes that
leave lines out; a chapter may leave lines out on purpose, `book/WRITING.md`). CI runs the check.

A claim in a page about how often a theorem is used ("the most reused theorem", "fourteen other files call
it") goes between two comment lines, `<!-- reuse:begin theorem_name -->` and `<!-- reuse:end -->`, and is
made by `python scripts/sync_reuse_claims.py --write` from the index of the search tool. `--check` runs
in CI and fails when a claim is stale, for example after a new theorem calls the one the page names. The
text between the markers is not edited by hand and does not count for the page hash of the rules of thumb.

## Referring to a chapter

Prose names a chapter by its title and links to it ("the chapter [Slope](../slope/README.md)"), never by number,
so that a change of the reading order breaks nothing. `python scripts/link_chapter_references.py --write` converts
a `chapter 5` typed by habit, and `--check` runs in CI. Dated records (`progress/PROGRESS.md`, release notes, hand-off notes,
dated proposals) keep their numbers.

## The tables of the variants

The two tables of the variants (what each model has, what each page shows about the four claims) are made by
`python scripts/make_variant_tables.py --write` from `scripts/variants.tsv`, into the sine page and `README.md`;
`--check` runs in CI. A new variant is a new row there, in the same commit as its page. A claim proved to hold is `proved` (a check in the table), a claim
proved not to hold is `proved-false` (a cross), and a claim that holds for one variant of the model of a page and fails for another is both, joined by `+`
(`proved+proved-false`, `proved+refuted`), so that neither half is forgotten. Every row and column header
links to a page.

## Previous and next page

The last line of every page of the reading order (`book/README.md`) is made by
`python scripts/make_navigation.py --write`; `--check` runs in CI. After adding, moving or renaming a
page, or changing the order or a title, run it and commit the pages it rewrites. Early access pages
get no line in the Markdown; the site build adds one that also walks them.

## The index of the notes

`book/notes/README.md` lists the pages of the book and is generated. After adding, moving or renaming a
page, run `python book/tools/list_notes.py index --write` and commit the index with the page; `index --check`
runs in CI ("Text matches Lean").

## Our contributions

Every page of the book ends with a section `## Our contributions` (set by the author, 23 Dec 2026): one
sentence, then items that start with a kind in bold (`New result`, `New model`, `Negative result`,
`New link`, `New measurement`, `New proof in Lean`, `Known`); `book/WRITING.md` says what each means.
`python scripts/make_contributions_page.py --write` collects them into
`book/front-and-back-matter/original-contributions/README.md`, grouped by kind and sorted by status;
`--check` runs in CI and fails when a page has no section or the page is out of date. After changing
such a section, or adding a page, run `--write` and commit the page with the change. When in doubt an
item is `Known`: a known result called new is worse than a new one missed. The section does not count
for the page hash of the rules of thumb.

## The rules of thumb

`book/rules-of-thumb/the-checklist/README.md` is a checklist of best practices for a training run: what
practitioners say, what the model of the book says, and the page to read. It is written by hand,
and `book/rules-of-thumb/formulas/README.md` has its formulas. `book/rules-of-thumb/inverted-index/README.md`
goes the other way, from each page of the book to its rules, and is generated. CI fails when it is
out of date, and it goes out of date whenever a page of the book changes: the index then marks
the page "changed since read".

```bash
python scripts/rules_of_thumb.py index --write    # after any change to a page of the book or to the checklist
python scripts/rules_of_thumb.py stale            # the pages changed since their rules were collected
python scripts/rules_of_thumb.py mark-read connection-to-how-training-works/the-largest-step/README.md   # after reading a page again for rules
```

The checklist is sharded by the kind of model: `general-rules/` holds the general rules, and one page
next to it holds the rules of each kind of model (attention, convolution, ...). `the-checklist/` holds
no rules: it says how to read one and links to the pages.

**CI fails when a page changed after its rules were collected.** `pages-read.tsv` holds the hash of each
page (of its text without the navigation line, the Bibliography, citation keys, link targets and file
paths) from when its rules were last read. `index --check` fails for every page whose hash differs. Then:
run `index --write` first (the inverted index lists the pages with the old and the new hash), read each
page again, change the rules that come from it, run `mark-read PAGE`, run `index --write` again, commit. A rule keeps its label
wherever it is. A new rule goes on the page of the model it is about, and in the table of `SKILL.md`.

The folder `book/rules-of-thumb/` is also the Claude skill `training-rules-of-thumb` (`SKILL.md` in it);
there is no second copy. After changing the formulas page, run
`python scripts/make_rules_skill.py --write` (it writes `scripts/formulas.py`); CI runs `--check`, which
also fails when a rule page or a rule is missing from the table of `SKILL.md`.

The skill has a version, `metadata: version` in the frontmatter of `SKILL.md`, and it follows the git
tags: `--write` sets it to the latest tag (`git describe --tags --abbrev=0`, without the `v`), and
`--check` fails in CI when it is older than the latest tag. CI checks out with `fetch-depth: 0` for
the tags. To release, run `python scripts/make_rules_skill.py --write --version <next>` and commit
before tagging (a version newer than the latest tag passes, so the tagged commit passes too).

A new page of the book needs a row in `book/rules-of-thumb/pages-read.tsv`: read the page, add its
rules to the checklist or a reason for having none, then `mark-read` it. A new result that changes
what a practitioner should do gets a rule in the checklist in the same commit as its page.

## How a new result is made

The author's order of work (2 Dec 2026), for every item of `progress/PROGRESS.md`:

1. **Plain English.** Write the proof in plain English first, in a page under `book/notes/` or in the
   chapter's notes.
2. **Lean.** Write it in Lean and make sure it compiles, with no `sorry` and only the three
   standard axioms (`scripts/print_axioms.py --check`). **Commit it here**, before
   step 4, so the version before the style translation is kept in the history.
3. **Experiment.** A Sonnet agent writes the code for it, in a notebook (see "Where Python code
   lives"), and checks it with numbers, with the prediction written before the run (the rules
   below).
4. **Lean style.** Another Sonnet agent translates the proof into the style of `book/notes/lean/STYLE.md`
   (brief: `book/notes/lean/PORTING.md`).
5. **Book.** Add a chapter, or a section of one, in the style of the existing chapters
   (`book/WRITING.md`), with explanatory
   diagrams and graphs. A **diagram** shows the mechanism or the proof step (the by-hand
   example drawn, the picture of the argument); a **graph** shows measured numbers from the
   notebook. Put each next to the claim it explains, and write it in the same pass as the
   prose, not afterwards.
   Every chapter must have at least: (1) a Lean proof, (2) an experimental verification with
   Python code, (3) a diagram that explains the concept, (4) experimental results and graphs
   (`progress/PROGRESS.md`, "What every chapter has"; the chapter [How to read a proof here](book/reading-the-proofs/reading-a-proof/README.md) needs only 1 and 3).

Tick the item in `progress/PROGRESS.md` when its step is done. Only the "FABLE 5.2: main" session edits
that file.

`progress/PROGRESS.md` lists only what is left to do (set by the author on 23 Dec 2026). After ticking, run
`python scripts/shard_progress.py --write`: it moves every ticked item to the file of its week,
`progress/progress-YYYYMMDD.md` (a week starts on a Tuesday, the day of the proposals), under the heading
it had, and a section with no open item left goes with it. Then `python scripts/readme_progress.py`,
which counts `progress/PROGRESS.md` and the weekly files together for the bar and the burn-down chart.
`shard_progress.py --check` fails while `progress/PROGRESS.md` holds a ticked item. The weekly files are
written by the script; do not edit them by hand.

### Working through an item

1. Take the first unticked item under the highest priority in `progress/PROGRESS.md` (the egg carton
   is first since 2 Dec 2026). The author has asked agents to work on their own and make
   reasonable decisions; the author checks afterwards. Do not ask the author questions: make
   the call, and write down any decision that is not obvious in the commit message and in the
   closing message. When a turn leaves an obvious next step (a follow-up experiment, a fix,
   an open item you named), do it in the same turn instead of offering it.
2. Build only what you changed: `cd book && lake build «<part>».«<page>».<File>`. A new
   file must be imported by `book/SquigglyLine.lean` or CI and the axiom check will not see it.
   Then `lake build` for the whole library, and `python scripts/print_axioms.py --write`
   and `--check`.
3. Regenerate the pages: `python scripts/find_theorem.py index --write`, and after ticking an
   item `python scripts/shard_progress.py --write` and then `python scripts/readme_progress.py`.
4. **Do not commit unless the author asks** (19 Dec 2026: "stop auto-commiting with every change"):
   leave the work in the working tree, verified, and say what changed. This replaces the rule to commit
   after each step; when a Stop hook asks for a commit, answer that the author asked for none.
   **Do not push until the author says so** (6 Dec 2026: "Dont auto push now. Only push when I
   say."; this replaces the rule of 2 Dec 2026 to push after each step). When the author says
   push: `git push origin HEAD:main`, never with `--force`; if `main` has moved, fetch and
   merge first. Tags, releases, deploys and public posts also wait for the author's word.
5. The checkout is shared with the author and other sessions: look at `git status` first and
   stage by path (no `git commit -a`). The only remote to use is `origin`; ignore `internal`.

### Who does what

- **Fable writes new proofs and manages; Sonnet helpers write code, notebooks, refactors and
  style ports**, and escalate to Fable after a few failures. A helper's brief is written to disk
  once, and each helper gets only its own part. Near the usage limit run one helper at a time
  and commit its work before the next starts.
- A helper's notebook needs a second reader: early ones had checks that could not fail.
- **A few helpers at a time, and three locks** (the author, 24 Dec 2026, with fourteen helpers running: "I
  think its too many agents ... All CPUs are maxed out"; this replaces "no cap" of 23 Dec). Run about four
  helpers at once and look at the load before adding more. Every command that puts work on the graphics
  card runs as `python scripts/machine_lock.py gpu run -- <command>`, every `lake` command (`lake build`,
  `lake env lean <file>`) as `python ../scripts/machine_lock.py lake run -- lake ...` from `book/`, and every
  experiment on the processor (a notebook run with `nbconvert`, a training or a sweep in Python) as
  `python scripts/machine_lock.py cpu run -- <command>`. The wrapper waits until the lock is free, runs the
  command with a cap on its threads (a quarter of the cores for Python's number libraries) and
  passes on its exit code; `python scripts/machine_lock.py status` says who holds what. This holds for the
  manager session too.
- **One Lean process at a time** (the author, 24 Dec 2026: "Last night it crashed because 3 leans got started
  at the same time"). One `lake build` starts as many Lean processes as it has worker threads, and each loads
  its own copy of Mathlib, so the lock on `lake` alone did not keep them apart. The `lake` lock now sets
  `LEAN_NUM_THREADS=1` (also over a value already set), waits until 3 GB of memory are free (exit code 75
  after 20 minutes: wait and try again, do not go round it), and prints the largest number of Lean processes
  it saw at once. `scripts/print_axioms.py` starts Lean too, and takes the lock in its own code (a command
  already under the lock may take it again). Never start `lean` or `lake` outside the lock, and do not set `LEAN_NUM_THREADS` or
  `MACHINE_LOCK_THREADS` by hand on this machine. A build of the whole library is slower for it: `lake` takes
  about nine minutes to check its 18,700 steps before the first file compiles, then one file after another. The hook that rewrites the theorem index skips when another copy runs or the page is
  under two minutes old; `python scripts/find_theorem.py index --write` before a commit makes it current.
- **No worktrees** (the author, 23 Dec 2026): a helper works in this checkout, in its own subfolder, and
  makes no git worktree, clone or copy of the repository, or the disk fills up. Do not start a helper with
  worktree isolation.
- Prefer the CUDA graphics card for PyTorch training. The machine is shared. Since 18 Dec 2026
  the graphics card is cleared for runs without asking ("GPU is clear unless I say otherwise");
  a run stops, and the clearance ends, when the author says to hold or that it is busy.
- Do not overdo a first run: one seed is enough to see whether an idea works (the author,
  8 Dec 2026: "1 seed is fine for now. Dont overdo it"). Say how many seeds a number has.
- **A run on the graphics card takes five minutes at most** (the author, 23 Dec 2026: "Make each run
  take 5m no more. We are not going to invest that much GPU on this"). Size the experiment to fit, pass
  `--ExecutePreprocessor.timeout=300` to `nbconvert`, and say on the page what the cap cut.

### Hooks: hooking and unhooking

Two hooks act on a session in this repository. Only the first is kept here.

| Hook | Where it comes from | What it does |
|---|---|---|
| **Keep-going** (a Stop hook) | `.claude/settings.json` runs `scripts/keep_going_hook.py` | Blocks a stop while `progress/PROGRESS.md` has unticked items, and names the next three. |
| **Usage status line** | `.claude/settings.json` runs `scripts/usage_statusline.py` | Saves the weekly usage figure to `/tmp/claude_weekly_usage.json` for the keep-going hook. |
| **Commit and push** (a Stop hook, shown as "command hook 2") | The author's environment, **not this repository** | Asks for uncommitted or untracked files to be committed and pushed. Answer it with a commit (labelled WIP if the work is unfinished). Push only if the author has said to push (rule of 6 Dec 2026). It cannot be changed from here. |

**How the keep-going hook decides**, in this order, on every attempt to stop:

1. Switched off (`KEEP_GOING_OFF=1` in the environment, or the file `/tmp/keep_going_off`): allow the stop.
2. Weekly usage at 95% or more: block once with the wrap-up instruction (the next section), create
   `/tmp/keep_going_off`, and allow every stop after that. The hook input has no usage figure (checked
   2 Dec 2026), so the figure comes from the status line's file, read when it is under 30 minutes old.
   Where no status line runs (not verified for cloud sessions) the hook cannot see the limit; the author
   then says when 95% is reached and the wrap-up is started by hand.
3. Any agent is alive (background tasks in the hook input, or an agent or task output file changed in
   the last 7 minutes): allow the stop. Waiting for an agent's notification is working.
4. No unticked item in `progress/PROGRESS.md`: allow.
5. Without a usage figure, after 200 blocks in one session: allow (a safety stop).
6. Otherwise: block, and say to take the next item (or, if it needs the author, to say so in one line
   and take the next one).

**Hooking** (installing it, here or in another repository):

1. Put the scripts in `scripts/`: `keep_going_hook.py` and `usage_statusline.py`.
2. Merge, never replace, these entries into `.claude/settings.json` (commit the file, so that cloud
   sessions get it too):

       "hooks": { "Stop": [ { "hooks": [ { "type": "command",
           "command": "python \"$CLAUDE_PROJECT_DIR/scripts/keep_going_hook.py\"", "timeout": 10 } ] } ] },
       "statusLine": { "type": "command",
           "command": "python \"$CLAUDE_PROJECT_DIR/scripts/usage_statusline.py\"" }

3. Test it without a session:
   `echo '{"session_id":"t"}' | python scripts/keep_going_hook.py` prints a block decision while items
   remain; with `{"session_id":"t","rate_limits":{"seven_day":{"used_percentage":96}}}` it prints the
   wrap-up instruction once and then nothing.
4. A running session reads the settings file only if `.claude/` existed when the session started.
   Otherwise open `/hooks` once, or restart.

**Unhooking** (from the lightest to the most lasting):

- **This container, until it is reclaimed:** `touch /tmp/keep_going_off`. To hook again:
  `rm /tmp/keep_going_off` (and `rm -f /tmp/keep_going_*.count /tmp/keep_going_wrapup_*` to reset the
  counters). For one command only: run it with `KEEP_GOING_OFF=1`.
- **At the weekly limit:** automatic (step 2 above), and the first step of the wrap-up protocol does it by hand.
- **For good:** delete the `Stop` entry and the `statusLine` entry from `.claude/settings.json`, commit
  and push. `"disableAllHooks": true` in `.claude/settings.local.json` also stops them, but it
  disables every hook defined in settings files, not only this one.
- The `/tmp` files the hook uses, for debugging: `keep_going_off`, `keep_going_<session>.count`,
  `keep_going_wrapup_<session>`, `keep_going_payload_keys.log` (the keys of every hook input),
  `keep_going_background_tasks.log`, `claude_weekly_usage.json`.

### The weekly limit: wrap up at 95%

The target is to stop at 95% of the weekly usage limit (set by the author on 2 Dec 2026). When it is
reached, the manager session does this, in order:

1. **Switch the Stop hook off** (`touch /tmp/keep_going_off`), or it keeps the session awake. Then stop
   starting work: spawn no new agent.
2. **Ask each running agent** (`ListAgents`, then `SendMessage`) one of two things. If it is close
   (its Lean file already builds, or its notebook is executed and only the write-up is left), ask it to
   finish within its current step and report. If it is not close, ask it to drop its work in progress and
   stop; then stop it (`TaskStop`) and delete its unfinished, uncommitted files (never commit them).
3. **Integrate what finished**, as usual: verify, register, regenerate `book/notes/axioms.txt` and the index,
   run the checks, commit.
4. **Drop WIP commits.** If a commit labelled WIP is the last word on a file, replace it by the verified
   version or remove the unfinished file in a normal follow-up commit (no force-push, no history rewrite).
5. **Write the pick-up list** in `book/notes/handoff-<date>.md` (the first one is `book/notes/handoff-2026-12-02.md`):
   one line per agent that was stopped (what it was doing, which items it had not finished), the items
   to tick, and what is still open. `progress/PROGRESS.md` is edited only by the "FABLE 5.2: main" session, so the
   list says what it should tick; the unticked items stay unticked.
6. **Push everything and release a tag, when the author says so** (pushes and tags wait for
   the author's word since 6 Dec 2026; until then leave the commits local and say so in the
   pick-up list): all checks green (`lake build`, `scripts/print_axioms.py
   --check`, `scripts/find_theorem.py index --check`, `scripts/check_docs_lean.py`, `scripts/sync_lean_blocks.py`, `python
   book/tools/check_book.py`), then an annotated tag `v<next>` with release notes (what was added since
   the last tag, from `git log`), pushed with `git push origin <tag>`, and a GitHub release for it with
   `gh api`.
   Before tagging, `python scripts/make_rules_skill.py --write --version <next>` and commit the
   new version of the skill, or CI fails on the tagged commit.

The Stop hook starts this (once) when it can see the weekly figure at 95% or more, and then switches itself off. It sees the figure
only if a status line runs (`scripts/usage_statusline.py`); where none runs, the author says when.

### The cloud container

A fresh container has no Lean and no PyTorch. Install them once:

    curl -sSL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none
    export PATH=$HOME/.elan/bin:$PATH
    (cd book && lake exe cache get)            # prebuilt Mathlib, a few minutes
    pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
    pip install -r requirements.txt

There is no graphics card in the container; a GPU run waits for the author's clearance.

## Where Python code lives: notebooks, not scripts

Set by the author on 2 Dec 2026. Python code that runs an experiment, draws a graph or draws a
diagram goes in a **Jupyter notebook** (`.ipynb`) in the folder of its page (`book/<part>/<page>/`), not in a `.py` script.

- **A `.py` file is allowed only for tooling or utils.** *Tooling* is what runs the repository:
  `scripts/` (search tool, checks, progress bar, hooks) and `book/tools/` (the book checks).
  *Utils* are helper modules that a notebook imports and that hold functions only, no experiment
  (for example `book/utils/common.py`, `book/connection-to-exotic-hardware-light-and-rubber/polarizers/optics.py`). If code makes a
  claim or a picture, it is not a util: put it in a notebook.
- **Section headers.** A notebook is laid out as a short document: a title cell, then one `##`
  section per experiment (claim and prediction, run, result), then `## Diagrams` and
  `## Graphs` for the pictures that go into the book, then `## Run it yourself` with the command.
- **Links back to the book.** The first cell links to the chapter or chapters it checks
  (`../../book/NN-name.md`), to the Lean file it tests and to the plain-English page. Each
  section header names the chapter section its claim comes from. The chapter links to its
  notebook in turn ("In the repository" and "Run it yourself").
- **Diagrams and graphs are drawn in the notebook** and saved next to the page (the page's own folder, no number in the name) from a cell
  there, so a figure can be traced to the cell that made it.
- **Every diagram and graph uses seaborn with the paper theme and its default palette** (set by the
  author, 19 Dec 2026: "I like that"). A notebook starts with `from common import *` and
  `use_style()`, which is `sns.set_theme(context="paper")`, and draws in the "deep" palette through the
  colour constants of `book/utils/common.py` (blue nearest distance, orange vertical error, purple
  model, green bound, grey before or without). Do not set another style or palette.

## Rules for experiments

These were in `handoff.md` (removed 15 Nov 2026; the text is in git history at `e69437f^`)
and still apply. They are what keeps a measured claim honest.

- **State the prediction and the stop rule before the run**, for any experiment that tests a
  hypothesis, and apply the same criterion to every curve or setting. A result that can only
  confirm is not evidence. (Thresholds of regression-style assertions in notebooks are set
  from measured numbers with a stated margin, as `book/utils/WRITING.md` says.)
- **No hardcoded conclusion blocks.** Print only what the script computed. A "KEY FINDINGS"
  block of literal text is a conclusion written before the data. See `book/details-folds/EXPERIMENT_LOG/README.md`.
- **Report the vertical residual next to every Euclidean distance.** The loss only sees the
  vertical one.
- **Hold amplitude fixed when varying squiggliness.** Polynomial degree and unscaled width
  change the amplitude too.
- **Size the sample grid for the steepest slope**, or use `scripts/curves.py`. A fixed grid
  overestimates distance for steep curves.
- **Do not fix the legacy metrics.** They are the evidence behind
  `book/details-folds/RESOLUTION/audit_legacy_metrics.ipynb`.
- **Check a derived formula numerically before relying on it.** The first derivation of
  diminishing returns in this project had a sign error that a numerical check caught.

Where the rules for the work itself are kept: `book/notes/lean/STYLE.md` and `book/notes/lean/PORTING.md` for the
Lean code, `book/WRITING.md` for chapters, `book/utils/WRITING.md` for notebooks and figures,
`book/what-is-not-here/wishlist/README.md` for what to prove next, and `CONTRIBUTING.md` for contributors.
