# Phase 1 Notes — How the Shell Reads a Line

**Goal:** predict exactly what the shell will do with any command line, and explain quoting, word splitting, and exit statuses without guessing.

**Environment:** GNU Bash 5.3.20 (Homebrew) on macOS. `/bin/bash` here is still 3.2, so every script uses `#!/usr/bin/env bash` to pick up the Homebrew one.

**Evidence:** every example below comes from [`phase1/experiments.sh`](phase1/experiments.sh). Its recorded output is in [`phase1/experiments.out`](phase1/experiments.out). Re-run it after changing anything:

```bash
phase1/experiments.sh
```

**Reading:**

- [BashGuide: Commands and Arguments](https://mywiki.wooledge.org/BashGuide/CommandsAndArguments)
- [BashGuide: Special Characters](https://mywiki.wooledge.org/BashGuide/SpecialCharacters)
- [BashGuide: Parameters](https://mywiki.wooledge.org/BashGuide/Parameters)
- [Bash manual: Quoting](https://www.gnu.org/software/bash/manual/html_node/Quoting.html)
- [Bash manual: Shell Expansions](https://www.gnu.org/software/bash/manual/html_node/Shell-Expansions.html)
- [explainshell.com](https://explainshell.com/)

> Write each answer in your own words, *after* running the experiment. The headings below are the Phase 1 deliverable; each one names the experiments that prove it. Delete the prompts as you answer them.

---

## 1. The expansion order

The order: brace → tilde → parameter/variable → command substitution → arithmetic → process substitution → **word splitting** → **pathname expansion (globbing)** → quote removal. Redirections come next, then execution.

Evidence: experiment sections 1–5.

```
$ args {a,b}{1,2}
4 args: [a1] [a2] [b1] [b2]

$ args ~ "~"
2 args: [/Users/robertcook] [~]
```

*Prompt:* Why does `file{1..3}.txt` produce three words even when none of those files exist, while `*.nomatch` stays a literal `*.nomatch`? (Hint: brace expansion is step 1 and knows nothing about files; globbing is step 8.)

*Your explanation:*

---

## 2. When word splitting and globbing happen

Evidence: sections 1, 2, 3, and 5.

```
$ args $name            # name="my report.txt"
2 args: [my] [report.txt]

$ args "$name"
1 args: [my report.txt]

$ args $empty           # empty=""
0 args:

$ args "$empty"
1 args: []

$ args $(ls)
4 args: [my] [report.txt] [notes.md] [todo.md]

$ args *.nomatch
1 args: [*.nomatch]

$ shopt -s nullglob; args *.nomatch
0 args:
```

*Prompts:*

- Splitting and globbing only touch *unquoted* results. Which characters does splitting break on, and where does that list come from (`$IFS`)?
- Why does an unquoted empty variable vanish completely? When could that break a command such as `[ $x = yes ]`?
- `$(ls)` gave 4 words for 3 files. Explain what happened to `my report.txt`, and why that is the reason for the rule "never parse `ls`".
- What does `nullglob` change, and when would you want it?

*Your explanation:*

---

## 3. `"$@"` versus `$*`

Evidence: section 6. Each function received the same two arguments, `"a b"` and `c`.

```
$ show_at "a b" c        # args "$@"
2 args: [a b] [c]

$ show_star "a b" c      # args $*
3 args: [a] [b] [c]

$ show_starq "a b" c     # args "$*"
1 args: [a b c]
```

*Prompt:* Which form passes arguments along unchanged, and which form would you ever use on purpose? (One of them is useful for building a single display string.)

*Your explanation:*

---

## 4. Why `export` matters

Evidence: sections 9 and 10.

```
$ GREETING=hi; bash -c 'echo "child sees: [$GREETING]"'
child sees: []

$ export GREETING; bash -c 'echo "child sees: [$GREETING]"'
child sees: [hi]

$ COLOR=blue bash -c 'echo "one-shot: [$COLOR]"'; echo "afterwards: [${COLOR:-}]"
one-shot: [blue]
afterwards: []

$ cd /; bash -c "cd /tmp && echo child is in: \$PWD"; echo parent is in: "$PWD"
child is in: /tmp
parent is in: /

$ bash go.sh; echo ran: "$PWD"; source go.sh; echo sourced: "$PWD"     # go.sh contains: cd /tmp
ran: /
sourced: /tmp
```

*Prompts:*

- What is the difference between a shell variable and an environment variable?
- What does `VAR=value command` do, and why is it handy (for example, `LANG=C sort`)?
- Why can't a script change your terminal's directory or variables, and what does `source` do differently?

*Your explanation:*

---

## 5. Exit statuses and where commands come from

Evidence: sections 7 and 8.

```
$ false; echo $?
1

$ ls /nope 2>/dev/null; echo $?
1                      # BSD ls on macOS; GNU ls on Linux returns 2 here

$ type cd printf [ [[ ls args
cd is a shell builtin
printf is a shell builtin
[ is a shell builtin
[[ is a shell keyword
ls is hashed (/bin/ls)
args is hashed (.../bash-main/bin/args)
```

*Prompts:*

- Why should a script check "zero vs. nonzero" rather than one particular failure code? (See the `ls` difference above.)
- What is the difference between a builtin, a keyword, and an external command? Why does `[[ ]]` being a *keyword* (not a command like `[`) mean it can skip word splitting?
- Why does `cd` have to be a builtin?

*Your explanation:*

---

## Things I noticed

- `printf` reuses its format string until the arguments run out, but always runs it at least once. The first version of `bin/args` printed `0 args: []` for zero arguments until a `(($#)) &&` guard was added.
- macOS ships Bash 3.2 at `/bin/bash`. `#!/usr/bin/env bash` finds Homebrew's 5.3 because `/opt/homebrew/bin` comes first on `PATH`.
- *(add your own as you go)*

## Phase 1 checklist

- [x] `bin/args` helper written and on `PATH`
- [x] Experiments script covering splitting, globbing, braces/tilde, command substitution, `"$@"`/`$*`, exit statuses, `type`, `export`, and `source`
- [ ] Read the BashGuide sections and the manual's Quoting and Shell Expansions pages
- [ ] Answer sections 1–5 above in your own words
- [ ] Try five commands of your own with `args`, especially ones you are unsure about, and add them to `experiments.sh`
