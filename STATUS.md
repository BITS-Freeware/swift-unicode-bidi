# Status

- **Current milestone:** M8 (Harden the gates, 0.1.1) — done: the conformance gates can fail, they run through the public API, the no-strong case is in the benchmark, the deliberate-break check passed, CHANGELOG has 0.1.1, and tag `v0.1.1` is on `cfdf65a` (CI green on both platforms). All milestones M0–M8 are complete.
- **Last done:** both conformance tests fail on any unlisted failing line and on any listed line that passes, and `testExpectedFailuresListIsValid` checks every entry names a real data line. Both oracles run through `resolveText` (public API, line range covering the whole paragraph). The benchmark measures the 10 MB no-strong pathological case at 5 MB and 10 MB with the same 2.2x growth gate (mixed 2.00x, no-strong 1.99x locally; two warmups and best of five to damp shared-runner noise). A deliberately broken W4 (reversed locally, not committed) made CI fail on 8 unlisted failing lines, then the revert went green.
- **Blocked on:** nothing.
- **Next step:** none — the roadmap is complete. The remaining item is the maintainer's: move the repository to BITS-Freeware (see below).

## Needs the Maintainer

- Move the repository to BITS-Freeware (the ROADMAP's closing step). The library is complete, tagged `v0.1.1`, and green on both platforms; the move is a GitHub setting I cannot change.

## Starting pass counts (2026-12-12)

The algorithm is not implemented yet, so no conformance line passes. The
harness loads both files and counts the data lines:

| Suite | Data lines | Passed |
|---|---|---|
| BidiTest.txt | 493502 | 0 |
| BidiCharacterTest.txt | 91707 | 0 |

`expected-failures.txt` is empty (since M5): every line of both files passes,
levels and visual order.

## Log

- 2026-12-12: repository set up with README, AGENTS, ROADMAP, and STATUS.
- 2026-12-12: M2 explicit-level conformance gate: resolver control-level fix
  and LRE/LRO code-point swap fix; 13255 explicit cases pass.
- 2026-12-12: harness rewritten to the oracle's true per-bitset semantics
  (verified against the ImageScript reference); 9672 pass under the strict
  X-only M2 gate; the rest need W (M3) or I1/I2 (M4).
- 2026-12-12: M3 steps 1-3 (isolating run sequences, W1-W7, X-stage
  alignment) and the full pipeline (N1/N2, I1/I2): 360931 of 490846 pass.
- 2026-12-12: FSI strong-less fix, L1 line rule, reference-accurate X1-X8
  restructure, PDI guards: BidiTest.txt fully passes (490846/490846).
- 2026-12-12: M4 N0/BD14-BD16 and class-BN X9 removal: BidiCharacterTest.txt
  fully passes (91707/91707); both oracles green.
- 2026-12-12: M5 L2 visual order on both oracles, the public API (visual
  runs, index maps, line ranges, L3/L4 options): expected-failures empty.
- 2026-12-12: M6 benchmark + PERF.md + pathological tests: growth 2.01x
  (linear), quick mode in check.sh.
- 2026-12-12: M7 README API guide + examples test, CHANGELOG, tag v0.1.0 on
  8042c8f (CI green). Roadmap complete.
- 2026-12-12: review of 0.1.0: oracles pass, but the tests only assert passed > 0 and bypass the public API; M8 added.
- 2026-12-26: M8 hardened gates (fail on unlisted failures, public API,
  no-strong benchmark case, deliberate-break check), CHANGELOG 0.1.1, tag
  v0.1.1 on cfdf65a (CI green). Roadmap complete.