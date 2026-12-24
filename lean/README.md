# Lean proof checker

Lean is a strict teacher for math. You hand it a proof written in its language,
and it checks every single step. AI can write proofs that sound right and are
wrong, so a proof of ours should pass this checker before anyone leans on it.

## Use it

```sh
lean/install.sh                      # once per machine, about 3.3 GB
lean/install-mathlib.sh              # only for proofs that import Mathlib, about 8 GB
lean/check.sh lean/examples/good_proof
lean/test.sh                         # checks the checker
lean/check-all.sh                    # that, our questions, and every proof of ours
```

To check your own proof, make a folder `lean/proofs/<name>/` with three files:

| File | What goes in it | Who writes it |
|---|---|---|
| `Challenge.lean` | The statement to prove, with `sorry` as its proof | Whoever sets the problem |
| `Solution.lean` | The same statement, with a real proof | Whoever solves it |
| `theorems.txt` | Names of the theorems to judge, one per line | Whoever sets the problem |

The solver must not edit `Challenge.lean` or `theorems.txt`. Copy
`examples/good_proof` to start. Give the folder the same name as the page that
says in plain words what it proves, `content/proofs/<name>.md`.

The exit code is 0 for accepted, 1 for rejected, and 2 if the check could not run.

On `main`, every folder in `proofs/` must be accepted. GitHub runs `check-all.sh` on
each pull request that changes something here. Keep unfinished proofs on your branch.

The real questions to aim at are in `targets/`. See [targets/README.md](targets/README.md).

## Rules for agents

1. `ACCEPTED` is needed before a page with a Lean proof says `proven`, and it is
   not enough alone: someone independent must also agree that `Challenge.lean`
   says what the page claims. Until then, say "Lean accepted this exact statement".
   A clean `lake build` does not count: Lean gives no warning about an invented axiom.
2. Report exactly which theorem names were accepted. Only the names in
   `theorems.txt` are judged.
3. Never put an unproven assumption in as an `axiom`. Write it as a hypothesis
   (`theorem gap (h : MyAssumption) : ...`), so everyone can see that the result
   is conditional.
4. Do not use `native_decide`. It adds an axiom, so it will be rejected.

## What it catches

Each trick has an example in `examples/`, and `test.sh` makes sure it is still caught.

| Example | The trick |
|---|---|
| `bad_wrong_proof` | The proof does not work |
| `bad_sorry` | A helper says `sorry`, which means "trust me" |
| `bad_extra_axiom` | A new rule of math is invented and then used |
| `bad_changed_statement` | An easier statement is proven under the same name |
| `bad_changed_definition` | The statement looks the same, but a word in it was redefined |
| `bad_skip_kernel` | Lean's own final check is switched off |
| `bad_mathlib_sorry` | A true Mathlib statement, but with the proof missing |

Only Lean's three standard axioms are allowed: `propext`, `Quot.sound` and
`Classical.choice`.

## What it cannot catch

- **A badly stated question.** If `Challenge.lean` does not really say "mass
  gap", a perfect proof of it is still worthless. This is the biggest risk, and
  only careful reading helps.
- A bug shared by all of the checkers, or an escape from the sandbox. Both are
  unlikely, not impossible.

## How it works

`check.sh` is a thin wrapper around Lean's official `lake comparator`. For each
check it makes a fresh copy, writes the settings itself, drops from root to a
user with no privileges, builds inside a sandbox with no network, and runs with
`--paranoid`, which makes the other checkers bundled with Lean agree too.

Proofs may `import Mathlib`, the big library of known math. Its prebuilt files
come from the Mathlib team's server (`cache.mathlib.org`), and we trust them. A
Mathlib check takes about a minute, and a core Lean check about five seconds.
Lean prints a warning about "the module system" for these. It is harmless.
