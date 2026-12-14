# A 209.38 MHz direct verifier and an 8 MiB streaming input

The direct verifier cleared the 200 MHz target in placement and routing.
It consumes a 48-byte statement and the OMZK01 proof. The two larger
circuits also check the OMEV02 file binding. **Both larger circuits
missed 200 MHz.** All results are dry runs on the LFE5U-85F timing
model, speed grade 8, CABGA756, with unconstrained pins and I/O. No
board was programmed. Frequency, latency and power on a board remain
unmeasured.

| Input | Routed MHz | 200 MHz | Prior MHz | Combinational cells | Flip-flops | Pins |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Direct | 209.38 | PASS | 162.76 | 17,389 | 13,263 | 23 |
| File with tag below 1 MiB | 157.58 | FAIL | 131.37 | 36,177 | 29,112 | 24 |
| File with tag below 8 MiB | 158.18 | FAIL | No prior run | 36,191 | 29,121 | 24 |

All three use 55 DP16KD memories and zero multipliers. The earlier
[dispatch schedule](../timing/) has identical instruction and data
images, and the same direct and ordinary paired cycle counts. At
fixed cycle count, the new rounded clocks imply 22.26% less time for
the direct frames and 16.63% less for ordinary pairs. These figures
are rounded down to basis points. They are specific to this placement.

## What passed through the wider input

The example is a rejection decision from EXP-RSI-004. The two proposed
model edits passed development and lost correct predictions on new
windows. The native host kernel checked the 8,391 declarations of
`All.omev2` without axioms against the expected root
`ed841533db8ceba8c3d1239d3e15715ed9a20edb84f1ff12370cd6e204658de7`.
The host supplies the first 128 bytes as trusted input only after that
check. The circuit compares the incoming header, checks profile and
size, recomputes the payload digest and hashes the tagged file. It
verifies a field recurrence bound to that digest. The host is still
responsible for checking the types and the intended theorem.

| Stage | Bytes |
| --- | ---: |
| Trusted header | 128 |
| Complete untrusted file including its header | 7,380,812 |
| [Field proof](observed/all.omzk) | 191,416 |
| Paired frame | 7,572,356 |

The [simulator log](observed/wide.log) records one acceptance in
252,750,560 cycles. At 158.18 MHz that corresponds to a model estimate
of 1,597,867 microseconds, rounded up. Altering the input header,
the payload or the proof produced codes 92, 93 and 60. The inner
instruction model recorded 22,759,683 steps, 6,652 hash blocks,
119,126 field operations and maximum call depth eight. See the
[frame digests](observed/packet.sha256).

The two file limits apply to the header and payload plus the 28-byte
domain tag. The ordinary payload must be nonempty and shorter than
1,048,420 bytes. In the wide profile it must be shorter than 8,388,452
bytes. The size calculation retains 40 bits through the final sum.
Only then may the result be narrowed. The paired input follows the
[parent handshake](../README.md). Hold each byte and its flags while
stalled. Assert the end marker on the final proof byte.

## How the timing changed

[The seeded renderer](early.om) turns the pinned controller into 47
one-hot phases. Its 24 two-bit code columns each address all 8,192
instructions. The constant top pair disappears in synthesis, leaving
23 code banks and 32 data banks. The earlier indexed read starts at
dispatch. A holding register carries the result to the original
consumer. Registered hash controls preserve the block and digest
boundaries.

The paired path uses the mandatory bubble after a byte transfer to
move the length update. Likewise, the prefix shift occurs during the
inner receiver's check phase. The last prefix handshake still changes
the state to verification. The hash comparison reduces registered
groups before the decision. The [differential](tb_relay.v),
[join](tb_join.v) and [limit](tb_limits.v) tests exercise the exact
sampling edges, including backpressure and damaged inputs.

## Reproduce

Use the [parent build tools](../README.md#reproduce-on-linux-aarch64)
and a disposable AArch64 Linux compiler checkout. Supply absolute
paths. The build uses the 408-byte seed, checks the compiler fixed
point and lowers the same pinned OSC1IR program. This renderer targets
that program. A new IR graph requires a new review.

* `MV` is `omega-mv` at `1f2e53f0ed53379918f509e2ff72f16c0753dc48`.
* `EV` is `omega-evidentia` at `61ed15d6327b2b7d549f6ea6c8b55175175ea467`.
* `AI` is the `omega-proof-ai` tree containing
  `rung1/exp_rsi_004/queue/results/All.omev2` with SHA-256
  `c5b21ad86b388f720c7a1b95834fd63763f51b94973138da3830f30d1ce8b36c`.
* `ALT` is the independent harness build of the seeded compiler,
  SHA-256 `34d611ca0415eab1728d3234911d90e74af17ba9ab0c581d559f48274d7ca6d3`.
  The main compiler is
  `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`.

```sh
d=$(mktemp -d)
make dry-run OUT="$d" MV="$MV" AI="$AI" EV="$EV" ALT="$ALT"
```

* `lower` checks the two compiler outputs, the pinned renderer and
  [RTL and memory images](observed/rtl.sha256). `packet` adds both
  native proof checks and byte controls. `oracle` adds Lean and Icarus.
  It includes all 148 earlier dispatch cases, 43 differential runs,
  8,192 ROM reads, nine paired runs and 20 size cases. Seven controller,
  six join and three boundary mutants must fail. An exchanged ROM
  column must fail at address 4,144.
* `simulate` adds the full 15 direct, 17 paired and four wide frames
  in Verilator. The first two logs must match the prior schedules
  byte for byte. `proof` regenerates a report from the pinned logs,
  exercises twelve bad inputs and checks the arithmetic with the
  native kernel and Bazinga. `verify` combines these two paths.
* `route` uses seed 2, timing weight 30 and a 200 MHz target for every
  top. It compares final post-route frequency, exit status and
  [placement verdict](observed/placement), including both failures.
  The [direct](observed/direct.sha256), [paired](observed/pair.sha256)
  and [wide](observed/wide.sha256) results pin the netlists, routed
  configurations, packed files and memory readbacks. The image checker
  decodes all words from the unpacked configuration, compares them with
  the original input files and rejects nine corruptions. Repacking must
  reproduce every byte.
* `dry-run` requires verification and reproduction of the measured
  placement results. `require-200` instead requires every top to meet
  the target and is expected to fail. There is no programming target.

For the Apple Silicon cross-check, copy the six assembled
[units](observed/assembled.sha256), `timing/parent/stream.oir` and
`direct/unpacked.txt` from the verified Linux output into an empty
Mac directory. Use the corresponding file basenames there. Run
`gmake mac OUT="$mac_dir" AI="$AI"` with GNU timeout available. The
target checks the Apple Silicon compiler
`31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72`,
builds for `a64macos` and applies ad-hoc signatures. It checks the
[Mac digests](observed/macos.sha256), all generated images, the wide
packet, timing report and negative controls. The Linux dry run remains
the routing reference.

## Scope of the arithmetic proofs

[Relay.omev2](observed/Relay.omev2) contains a 38-declaration base
and 528 [decimal equations](observed/Relay.evp) with no declared
axioms. Its root is
`52a74cca4c7eab9dc6fc80abbac74b4e109df12e86a1cdf786c6d2b3360ad300`.
The first 121 equations cover the bytes, memory and profile limits.
The next 407 check differences from the target and prior rates,
quotients and remainder bounds, and the wide duration rounding.
The arithmetic checks use the [recorded rates](observed/rates) in
hundredths of MHz and the [replay](observed/wide.log). No arithmetic
proof authenticates a timing report. The independent route and exact
log comparisons check those inputs.

[Relay.lean](Relay.lean) checks the discrete models of bank placement,
one-hot encoding, registered controls, counter widths and prefix flow.
It does not prove RTL equivalence. The [axiom report](observed/axioms.txt)
lists 28 checks. All 14 [broken examples](False.lean.in) must be
refuted. The field proof parameters below describe the recurrence
only. The bit counts are estimates for that profile.

```text
lean_version: 4.36.0
sorry_count: 0
native_decide_count: 0
axioms: [propext, Classical.choice, Quot.sound]
broken_model_controls: 14/14 refuted (REFUTED_AS_EXPECTED)
extension_degree: 2
blowup_factor: 8
fri_queries: 67
pow_grinding_bits: 20
conjectured_soundness_bits: 128
proven_johnson_bits: 120.5
```
