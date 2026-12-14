# Eight receipts in one ECP5 dry build

The verifier accepts a single untrusted byte stream. It needs no trusted
header over a second interface. During the build the native Evidentia
kernel and Bazinga check [eight roots](roots.txt) with declared axioms
forbidden. The image commits to those exact slabs. Adding a new slab
requires rebuilding the image. General OMEV02 type checking stays on
the host.

| Slot | Pinned OMEV02 slab | Bytes | Accepted frame cycles in simulation |
| ---: | --- | ---: | ---: |
| 0 | GPU budget arithmetic | 96,176 | 163,863,026 |
| 1 | Fixed ECP5 profile | 78,792 | 163,794,368 |
| 2 | Rank-one weight experiment | 143,740 | 164,189,559 |
| 3 | Streaming verifier | 155,424 | 164,244,596 |
| 4 | Dispatch schedule | 238,124 | 164,763,331 |
| 5 | Constant-weight code search | 352,072 | 165,457,198 |
| 6 | H200 qualification settlement | 204,372 | 164,525,030 |
| 7 | H200 download timeout settlement | 204,380 | 164,510,731 |

A passing frame for slot 2 records a rejected edit. Slot 7 records a
timeout, with exit status 124. A proof of a settlement does not establish
a successful job or a provider charge. The tests replay two archived
settlements without any provider calls.

## Build and check

Use a disposable copy of each input and the
[Linux AArch64 tools](../README.md#reproduce-on-linux-aarch64).
Use the following versions, including the newer compiler repository
for the settlement code. The compiler digest stays the same.

| Make variable | Sibling repository | Commit |
| --- | --- | --- |
| `MV` | omega-mv | `619f2b1481dd5931717672326db9e995eec6d55b` |
| `AI` | omega-proof-ai | `75a601d4dc9dd016a51fc7e751ca41c122c86c08` |
| `DN` | omega-droid-net | `090d7d378064712df3bb9401cca4fc32fe2d75fc` |
| `EV` | omega-evidentia | `61ed15d6327b2b7d549f6ea6c8b55175175ea467` |

Use a new, private output directory each time. The full command from
this directory runs the long Verilator simulations and route.

```sh
make dry-run OUT="$(mktemp -d)"
```

* `make native` reconstructs the compiler from its 408-byte seed, lowers
  the parent OSC1IR verifier, replays the GPU archives, checks all eight
  original proofs and rebuilds both new Omega units. [render.om](render.om)
  checks the SHA-256 of all 1,473,080 bytes in order before printing any
  RTL. It computes six expected words per slot using tagged SHA-256 and
  the Goldilocks recurrence. Truncation, extension, a changed byte, a
  permutation, the wrong root and swapped settlement proofs must fail.
* `make proof` adds SAT, Icarus, Lean and native proof checks.
  `make audit` adds a comparison of the [archived simulation](observed/bank.log)
  with the [independent machine](observed/machine.log) and 11 negative
  checks of the log reader. `make simulate` also regenerates all 18
  Verilator rows and compares them exactly.
* `make route` runs the proof checks, Yosys, nextpnr, packing, unpacking,
  both output-register checks on every block RAM, and repacking. A
  truncated copy must differ. There is no programming target.

## Interface

Pulse synchronous reset before every frame. Drive an unsigned slot byte
from 0 through 7, followed by the entire corresponding OMEV02 file and
exactly one 191,416-byte OMZK01 proof. Use a ready/valid transfer for
each byte and assert last only with the last proof byte. Hold data and
last stable across backpressure. A stopped sender needs an external
timeout and reset. Once done rises, the result and slot stay fixed
until reset. Use the slot output to check that the requested job was
actually the one accepted. A sender may choose any of the eight slots.

The wrapper compares the entire tagged digest of the received slab with
four pinned words. After that check, it supplies the six little-endian
words directly to the [streaming core](../timing/README.md). It moves
the wide register updates to the cycle where the inner receiver checks
its transfer. The proof still runs through the full core. Success
requires the last transfer, a drained byte counter and a successful
inner halt. No other slot or external statement can override those
words. Hash binding assumes resistance to second preimages.

## Checks and limits

Icarus rejected 504 bad selector and last-marker combinations, two
malformed frames and checked reset during hashing. Verilator accepted
eight frames and rejected ten. Controls include the first and last
bytes of a slab, a changed body, a swapped inner proof, its first and
last bytes, missing and early last, and using the wrong slot. The
positive timeout case also resets partway through a proof. Every
accepted prefix matched an independent native computation. Opcode,
hash, field operation, stack depth and input counts matched the
independent interpreter.

The [39 SAT assertions](oracle.vh) use [unconstrained peripheral
responses](abstract.v) and three time steps starting from arbitrary
controller state. They check individual transitions of the emitted
wrapper. Six mutations produced counterexamples. This leaves the hash
and proof engines outside the SAT model. [Bank.lean](Bank.lean) checks
the marker sequences, counts, widths, slot selection, stalls, reset and
acceptance under explicit assumptions on the chosen digest and verifier.
Its model is independent of Verilog synthesis.

[facts.om](facts.om) emits 196 decimal carry identities for framing,
capacity and offsets. [Gate.evp](Gate.evp) adds five Boolean theorems and
their definition. The [native slab](observed/Bank.omev2) has 240
declarations including the 38-declaration base, zero declared axioms and
root `a4221084809ecc21dcee56f84a9b1756521eb7b351c37ab9f82a71f660accf98`.
Three false statements were rejected. The kernel checks the equations.
The reader and simulations connect them to the files and traces.

The dry route for LFE5U-85F-8 CABGA756 estimated **140.51 MHz**, passing
140 MHz and missing 200 MHz. The packed images for both requests matched
[the same digest](observed/route.sha256). Yosys and nextpnr reported
20,905 combinational cells, 15,868 flip-flops, 53 block RAMs, 26 I/O
and zero DSP blocks. Pins and I/O timing are unconstrained. No board was
flashed. Neither delivered frequency nor power was measured.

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
