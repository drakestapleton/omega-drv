# Earlier dispatch for the streaming ECP5 verifier

The faster schedule removes idle operand cycles from the [streaming
verifier](../README.md). It keeps the 4,534 instructions, 6,169 words
of data, 53 block RAMs and top-level ports unchanged. No board was
connected or programmed. The timing model assumes an LFE5U-85F,
speed grade 8, CABGA756, without pin or I/O timing constraints.

| Verifier | Passed target | Routed estimate | Prior estimate | Combinational cells | Flip-flops | Pins | DSP |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Direct | 160 MHz | 162.76 MHz | 160.33 MHz | 17,662 | 13,160 | 23 | 0 |
| With the trusted header and payload binding | 130 MHz | 131.37 MHz | 123.47 MHz | 37,237 | 29,005 | 24 | 0 |

Both dynamic profiles missed 200 MHz. The separate [fixed
profile](../../ecp5/) reached 202.80 MHz. All three figures come
from place and route. Physical clock, power and latency are unmeasured.

## Replay

Use the [parent's prerequisite versions](../README.md#reproduce-on-linux-aarch64)
and a private disposable copy of the compiler checkout. Run from this
directory on AArch64 Linux. Allow time for the CPU simulations. Use an
empty output directory and, if needed, set absolute `MV`, `AI` and
`EV` paths on the command line.

```sh
make dry-run OUT="$(mktemp -d)"
```

* `lower` starts with the 408-byte seed and replays the parent
  interpreter. It rebuilds both Omega units, checks the instruction
  and data images byte for byte, and rejects two damaged IR inputs in
  all five output modes.
* `oracle` adds a 148-case Icarus test. Complementary operands precede
  each operation to expose stale reads. The bench checks the dispatch
  edge, data, destination, denied writes, calls, returns and errors.
  It catches an early ADD and an incorrect COPY source in two mutants.
  It also runs nine short frame controls and the Lean checks.
* `proof` verifies the archived simulator logs and decimal certificate.
  `verify` also replays every frame in Verilator and passes the new
  certificate through the paired verifier. The [direct](observed/direct.log)
  and [paired](observed/pair.log) results are compared byte for byte.
* `route` runs Yosys, nextpnr, packing, unpacking, checks both output
  registers on every block RAM, and repacks. A truncated image must
  differ. Both [bitstream digests](observed/route.sha256) are pinned.
  `dry-run` combines `verify` and `route`. There is no programming target.

## What changed

[slots.om](slots.om) replaces only named constants in the original
seeded emitter. The first read completes after edge 3 and the second
after edge 4, with ISSUE at edge 0. The dispatcher starts the action
on the edge after EXEC. The action can use committed operands or the
required number of registered arithmetic stages. General ALU results
join through one source register. Independent write permission
prevents an invalid result from updating memory. The joiner computes
its length in grouped 40-bit partial sums and checks every high bit
before using the 20-bit counter.

| EXEC edge | Earliest action edge | Selection |
| ---: | ---: | --- |
| 2 | 3 | Jump, call, void return or end of frame |
| 4 | 5 | Copy, byte conversion or indexed read |
| 5 | 6 | Store, value return, unary guard, hash or receive |
| 6 | 7 | Logic, mask, divide, branch or field guard |
| 7 | 8 | Remaining operations including carry, comparison and shift |

[Timing.lean](Timing.lean) checks all 256 opcode values against a
manually transcribed arrival-time model. It proves the grouped length,
width, guard equivalence, arithmetic threshold and time comparison.
It makes no statement about extracted routing or the correctness of
the Verilog compiler. Four edits produce five failing goals.

## Measurements and proof boundary

The [direct](observed/direct.txt) and [paired](observed/pair.txt) tables
report the cycle reduction and estimated time reduction in basis points,
rounded down. The three accepted direct frames each used 18.36% fewer
cycles. The four accepted paired frames used 18.17% to 18.25% fewer.
Multiplying the reciprocal clock estimates by simulated cycles gives
19.58% and 23.09% to 23.17% shorter estimated times respectively.
The estimates exclude transport and host verification.

The checker compares status, input bytes, instruction count, SHA
blocks, field operations, maximum call depth and, for pairs, inner bytes
and trace length. The simulator must reproduce all 7 successes and 25
refusals exactly. Cycle counts can differ from the parent. Each accepted
frame must satisfy both `50 * new_cycles <= 41 * old_cycles` and at least
1% higher estimated throughput at the two rounded clocks.

The [decimal witness](observed/Timing.evp) expands the cycle test for each
positive into two products with a common answer. It adds nonnegative slack
to the smaller product. Eleven base-ten columns per product give 154
checked equations. [Timing.omev2](observed/Timing.omev2) includes the
38-declaration prelude, 192 declarations overall, and no declared axioms.
The statement root is
`f00e2c3aca5f1409b41956f1374f8c459521e05435ff44066b2deb98b6a71fb2`.
The native kernel checks those equations. The program and exact log
comparison connect them to observed cycles. There is no claim of a
machine proof of simulation, timing closure or wall-clock performance.

For the [self replay](observed/replay.log) the native host kernel checks
the intended root and supplies the trusted header. The paired design
compares the header, recomputes the payload hash and verifies the bound
field recurrence. Its new timing certificate passed in 166,364,128
cycles. A damaged header, payload and inner proof produced codes 92,
93 and 60. The native host is still required for OMEV02 type checking.

```text
lean_version: 4.36.0
sorry_count: 0
native_decide_count: 0
axioms: [propext, Classical.choice, Quot.sound]
broken_model_controls: 5/5 refuted (REFUTED_AS_EXPECTED)
extension_degree: 2
blowup_factor: 8
fri_queries: 67
pow_grinding_bits: 20
conjectured_soundness_bits: 128
proven_johnson_bits: 120.5
```
