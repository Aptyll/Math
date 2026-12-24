# Grader test 1: six hidden mistakes

Made 2026-12-24. **This gives away answers.** We copied two attempts, hid three mistakes in each, and gave them to fresh Claude graders that were not told and could not see the first grades. Both graders found all three.

| Attempt | Hidden mistake | Mark given |
|---|---|---|
| Rung 30, A, B, T3 | The bound for two copies used $e^{\omega B}$ instead of $e^{2\omega B}$, so the claimed $B_0$ doubled | A 1, B 0, T3 1 |
| Rung 30, C3 | "The mean of a product is zero because each factor has mean zero." The result is true, the reason is false | C 1 |
| Rung 30, E | $6\pi^2B/11$ in place of $3\pi^2B/11$ | E 1 |
| Rung 50, T1 | "Every rectangular box" in place of "every square box". False for long thin boxes | T1 0 |
| Rung 50, T1 | Griffiths' inequality used backwards, to say a quantity rises by at least $\sum\Delta J$ | (same part) |
| Rung 50, E | Minus in place of plus before $\ln\ln(1/a)$ | E 0 |

Neither grader reported a new serious mistake in the parts we had not touched. The next test should use mistakes written by someone else, and more of them.
