# bash-main

My working repository for learning Bash scripting, one phase at a time. By the end it holds **`keep`**, a single-file directory snapshot and rotation tool, along with the notes, experiments, and tests from each phase.

## Phases

| Phase | Topic | Status |
| --- | --- | --- |
| 1 | How the shell reads a line: expansion, quoting, word splitting, exit statuses | in progress ([notes](NOTES.md), [experiments](phase1/)) |
| 2 | Conditionals, loops, and `keep snap` v0.1 | |
| 3 | Functions, arrays, parameter expansion, `keep list`, and a config file | |
| 4 | Text processing and pipelines: `keep prune` and `keep report` | |
| 5 | Robust scripts: strict mode, traps, `getopts`, locking | |
| 6 | ShellCheck, shfmt, bats-core tests, debugging | |
| 7 | Scheduling, macOS/Linux portability, CI, and a v1.0.0 release | |

## Setup

Requires Bash 5.x. macOS ships Bash 3.2, so install a current one (scripts use `#!/usr/bin/env bash` to find it):

```bash
brew install bash shellcheck shfmt bats-core jq
```

Put this repository's helpers on your `PATH` while working in it:

```bash
export PATH="$PWD/bin:$PATH"
```

## Layout

```
bin/args                 prints the arguments a command actually receives
phase1/experiments.sh    runnable Phase 1 experiments
phase1/experiments.out   their recorded output
NOTES.md                 Phase 1 notes (the deliverable)
```

Check everything with:

```bash
shellcheck bin/* phase1/*.sh
```
