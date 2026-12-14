# A fixed receipt on the ECP5-85F

The integrated byte-stream checker routed at **202.80 MHz** for a 200 MHz
target on 14 December 2026. This is nextpnr's internal register-to-register
estimate for LFE5U-85F-8CABGA756. The 17 I/O signals have no board pin or
external timing constraints. The 504,107-byte compressed dry-run image
survived an unpack and a byte-identical repack. The build has no programming
step. There was no physical clock measurement or silicon submission.

## What acceptance means

The host checks the full native OMEV02 budget proof and the corresponding
OMZK01 receipt from the H200 kernel run. It checks a separate native proof
of the counters and decision rule. Only then does the build emit Verilog.
The hardware checks the identity and the public arithmetic of that exact
pair. A different valid proof needs a new host check and a new profile.
The device has no general OMEV02 typechecker or FRI verifier.

* Send exactly 96,176 bytes of `budget.omev2` followed by 191,416 bytes of
  `receipt.omzk`. Bytes transfer on a rising edge with `valid && ready`.
  Assert `last` only with byte 287,592. Assert reset between frames.
* The first lane streams SHA-256 over both complete files and compares
  the digest with the value embedded at build time. No padding comes
  from the caller.
* The second lane decodes six little-endian words at receipt offsets
  88 through 135. Each must be below the Goldilocks prime. From the
  initial row it applies `(x,y,c) -> (y,y^3+x+c,c+delta)` modulo the prime
  31 times, using five operations per transition through the pipelined
  Block C. It checks both final coordinates.
* The verdict requires the exact frame, digest and relation. A consumer
  must sample `accepted` only with `done`. A stalled input can be aborted
  with reset. The verdict stays latched until reset.

The existing static template method is retained. The original four field
functions are reused byte for byte. The earlier self-test expected p−6
for 3−10 and returns 2 under `ngrun`. Its pinned source and IR stay intact.
The new test checks p−7. The new six-function OSC1IR has 67 blocks and
249 operations. `emit.om` checks the SHA-256 of all 5,761 IR bytes and
replays the public relation before writing any RTL. The generator handles
this one profile, with the original field RTL literals and new control,
hash and field replay logic. It does not lower arbitrary IR.

## Reproduce

Use a clean Linux AArch64 checkout with sibling repositories
`omega-mv` at `051c1858ede26aca15279f957c552bc45d08f59f` and
`omega-evidentia` at `61ed15d6327b2b7d549f6ea6c8b55175175ea467`.
The host needs the native inspector, Evidentia store and v2 kernel, Lean,
Icarus 12.0, Verilator 5.020, Yosys 0.33 (2584903a060), nextpnr-ecp5
0.6-3build5 and Trellis 1.4-2build4. Run from this directory.

```sh
make dry-run OUT="$(mktemp -d)"
```

`make verify` stops after simulation. The cold check starts at the 408-byte
seed and reaches omc SHA-256
`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`.
The assembled field and emitter also compiled through the Omega MCP at
`34d611ca0415eab1728d3234911d90e74af17ba9ab0c581d559f48274d7ca6d3`.
Apple Silicon omc
`31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72`
produced identical RTL. The negative field and IR controls returned 2 and
64 respectively on the Mac.

### Driver regression check

Run `make score-compat OUT="$(mktemp -d)"` from a disposable checkout. This
separate target uses a full sibling `omega-harness` clone with the scorer
history. The unchanged master script expects exactly seven self-tests.
The December 12 scorer added a long-line test and prints eight, so its
bare invocation stops at stage four. This target retrieves and verifies
the original scorer for the historical gate. It then requires all eight
current self-tests and compares the [four complete score outputs](observed/vectors.txt)
byte for byte with the seven-test version.

`make master` also invokes the unmodified seven-stage driver gate. At the
driver parent `cece5546`, the contemporary Harness checkout was
`fba3c35bbdef7a709c40de109fc4c4903b23b48a`. Its linter passed 36 files.
The newer linter at `84f14edf` rejects the same three historical documents
on the unmodified parent and here. It reports one mixed scope and four
missing per-entry Xid fields across the root README, the Rung 3 B2
planetary wire receipt and the research log. The 36 inputs and the
diagnostic transcripts compared byte for byte. No prior claim is being
reissued. The current linter checks this companion separately.

## Checks and limits

* Original simulation suite passed 395/395. In the integrated Verilator
  test the genuine frame passed twice in 1,754,260 cycles per frame with
  deliberate source gaps. Six controls failed as expected. They end at
  byte 1 or the proof boundary, flip a proof byte, flip the last field
  coordinate, change the final receipt byte, or omit the final marker.
  [Simulation transcript](observed/simulation.log).
* The original flattened mapping missed 200 MHz in eight placements.
  Its best rerun passed 190 MHz at 195.47 MHz. Preserving each local
  multiplier through mapping, then flattening for placement, with seed 1
  and timing weight 20 gave the [routed result](observed/route.txt).
  The final result uses 14,930 combinational cells, 12,067 flip-flops,
  no DSP multipliers and no block RAM. An identical cold rebuild matched
  the [build](observed/build.sha256) and [routing](observed/route.sha256)
  hashes. Timing estimates depend on tools and placement.
* [Native profile](observed/profile.omev2) verified with 46 declarations
  and no axioms. Its off-by-one mutant returned 76. The eight independent
  [Lean results](observed/axioms.txt) cover field representatives,
  subtraction, transition composition, the concrete output, counters
  and Boolean acceptance. Hardware equivalence, SHA-256 collision
  resistance and the proof system's soundness are outside those theorems.
* The host proof concerns a manifest-bound trace. Device identity and
  physical execution remain observations of the original runner.

```text
lean_version: 4.36.0
sorry_count: 0
native_decide_count: 0
axioms: [propext, Classical.choice, Quot.sound]
broken_model_controls: 2/2 refuted (REFUTED_AS_EXPECTED)
extension_degree: 2
blowup_factor: 8
fri_queries: 67
pow_grinding_bits: 20
conjectured_soundness_bits: 128
proven_johnson_bits: 120.5
```
