# Performance

Numbers are measured in **release mode only** (`swift build -c release`),
as the ROADMAP requires; debug numbers do not count toward any milestone.

## How to reproduce

```sh
swift build -c release
.build/release/bidi-benchmark          # full: mixed + no-strong, 5 MB + 10 MB
.build/release/bidi-benchmark --quick  # quick mode (used by check.sh --quick)
```

The benchmark resolves and reorders two kinds of paragraph, each at 5 MB and
10 MB, and checks that the time grows no more than 2.2x when the input
doubles; it exits non-zero when either growth exceeds the limit. Each
measurement builds the text once, warms up with one run, and keeps the
minimum of three resolve+reorder runs, so the growth ratio reflects the
algorithm's true scaling rather than machine noise on a shared runner.

- **mixed**: Latin, Hebrew, Arabic, European digits, and brackets, with
  embeddings (LRE/PDF) and isolates (LRI/PDI), so the weak, neutral,
  bracket, and explicit rules all run.
- **no-strong**: spaces, punctuation, digits, and brackets only — no strong
  characters, so P3 gives the base level and every character is neutral
  (the ROADMAP's 10 MB no-strong pathological case).

## Results

Measured on the development machine (Apple silicon, macOS), release mode,
best of three runs:

| Input | Scalars | UTF-8 bytes | Time | Throughput |
|---|---|---|---|---|
| mixed 5 MB  | 5,000,000 | 7.9 MB | 0.95 s | 8.3 MB/s |
| mixed 10 MB | 10,000,000 | 15.7 MB | 1.86 s | 8.4 MB/s |
| no-strong 5 MB  | 5,000,000 | 5.0 MB | 0.84 s | 5.9 MB/s |
| no-strong 10 MB | 10,000,000 | 10.0 MB | 1.69 s | 5.9 MB/s |

Growth from 5 MB to 10 MB: **mixed 1.96x, no-strong 2.01x** (limit 2.2x).
The time is linear in the input size for both content kinds: doubling the
input doubles the time, so the algorithm is O(n).

## Pathological inputs

The algorithm's limits are tested, not just documented (`PathologicalInputTests`):

- 100,000 nested isolate initiators with no PDIs: the stack caps at the depth
  limit (125) and the overflow counters track the rest; finishes in linear
  time with no stack overflow.
- 100,000 unmatched closing brackets: the bracket-pair stack caps at 63 (BD16);
  finishes in linear time with no stack overflow.
- A large paragraph with no strong characters: P3 gives the base level, every
  character is neutral; resolves in linear time (the 10 MB case is measured
  by the benchmark above).

These run as unit tests; the benchmark above is the throughput gate.