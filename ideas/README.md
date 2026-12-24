# Testing an idea

How an idea gets written down, attacked and kept. The ideas themselves are pages in [`content/ideas/`](../content/ideas/). This folder holds only the instructions: this page and the [skeptic's brief](SKEPTIC.md).

## The loop

1. **Look first.** Search `content/ideas/`, failed ideas included. If yours is there, add to that page.
2. **Write it down** with `npm run new -- ideas "A few plain words"`, which starts a page with these headings. Keep it under a page:
   - **The idea:** the plan, and the one claim it stands on.
   - **The hard step:** what nobody has shown.
   - **What would prove it wrong:** things we could really find or compute. If you can't name one, it isn't ready.
   - **Skeptic** and **Our answer:** filled in below.
   - **Impostor test:** name the step that is false for U(1) on fine grids in four dimensions, where there is no gap. The [checklist](SKEPTIC.md#the-impostor-test) has three more worlds to try. If you can't name the step, say so.
   - **Next step:** the smallest piece of work that could kill or strengthen it.
3. **Send a skeptic.** Give a fresh agent the page and `SKEPTIC.md`, and nothing else: not your reasoning, not your hopes. Whoever wrote an idea never reviews it.
4. **Record the result.** Paste the skeptic's words under **Skeptic** without editing them, and a one-line version in the `skeptic` header line. Check the main objection yourself, then say under **Our answer** what you checked and whether you agree.

Send a new skeptic when the claim changes or the status goes up.

**A written proof goes through the same loop.** It lives at `content/proofs/<name>.md`. Start one with `npm run new -- proofs "The claim in plain words"`. State the claim with every assumption, and under **What was checked** say by whom, how, and what nobody has checked.

## Two separate questions

**How do we know?** That is `status`, defined in [AGENTS.md](../AGENTS.md). For ideas:

- It covers the whole claim, so it is only as strong as the weakest step. If unsure, pick the lower one.
- `tested` needs a link to a test that could have killed the idea.
- `proven` needs a proof checked by experts or by Lean. "An AI wrote a proof" is a `guess`.

**Did it survive?** That is the first word of the `skeptic` line:

| Word | Means |
|---|---|
| `survived` | The skeptic found no serious damage. This does not make it true. |
| `wounded` | There is a hole in the step the idea stands on, but it might be repaired. |
| `failed` | It is wrong, or cannot do its job. Set `status: failed` too. |

No `skeptic` line means nobody has attacked it yet.

**Never delete a failed idea.** Put the reason in the `skeptic` line and leave the rest. A clear failure saves the next person the trip.
