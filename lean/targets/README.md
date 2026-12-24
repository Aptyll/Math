# Targets: the exact questions

Each folder holds one question in Lean. Read the plain version first:
`content/notes/the-exact-question.md`.

| Folder | Theorem to prove | In words |
|---|---|---|
| `lattice-mass-gap` | `YangMills.lattice_mass_gap` | On finer and finer grids, the gap stays positive and finite in physical units |
| `yang-mills-mass-gap` | `YangMills.existence_and_mass_gap` | For every compact simple group there is a theory with no grid, and it has a mass gap |

Each file also names a second theorem. `weak_lattice_gap` is an easier first step.
`every_theory_has_gap` is a stronger form. They are not judged by default. To aim at
one, copy the folder and change `theorems.txt`.

To try one, copy the folder, add `Solution.lean` (the same file with a real proof in
place of `sorry`), and run `lean/check.sh` on it. Do not edit `Challenge.lean`.

`Sanity.lean` holds small proven facts about the definitions, so we know they are not
empty or broken. Run them with `lean/targets/sanity.sh`.

The new parts of both questions were written by an AI. A question
can be wrong too. If you change one, have someone independent read it again.
