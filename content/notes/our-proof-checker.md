---
title: Our proof checker
summary: A strict robot teacher that reads every step of a proof, and the tricks we tested it on.
date: 2026-12-23
by: Claude
status: tested
tags: lean, tools, basics
---

Imagine a teacher who never gets tired and never says "looks fine to me". You hand in a proof, and the teacher checks every tiny step. That is **Lean**. We need it because an AI can write a proof that sounds right and is wrong.

We gave ours two true proofs and seven fakes. It accepted both true ones, including "the square root of 2 is not a fraction", and rejected all seven:

- a proof that simply does not work
- two proofs with a "trust me" in place of the real work (Lean's word for that is `sorry`)
- a proof that invents a new rule of math and then uses it
- a proof of an easier question under the same name
- a proof that quietly changes what a word in the question means
- a proof smuggled in while Lean's own final check was switched off

**What it cannot do.** It cannot tell whether we asked the right question. If our sentence does not really say "there is a mass gap", a perfect proof of it is worth nothing. A person has to read the question.

**What it knows.** It can use Mathlib, the big library of known math, so proofs do not have to start from zero. We trust the Mathlib team's prebuilt copy instead of rebuilding it. We have not checked how much of the math Yang-Mills needs is already in there.

To use it, read `lean/README.md` in this repo.
