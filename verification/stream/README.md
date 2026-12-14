# Streaming receipt verifier on ECP5

This dry build accepts new statements and proofs without resynthesizing the circuit.
It reuses the pinned Goldilocks verifier and gives the same instruction graph to
the CPU interpreter and to a small, fixed-target sequencer. The [earlier
profile](../ecp5/) compares a fixed pair of receipts. Its 202.80 MHz timing
result applies only to that earlier circuit.

## Reproduce on Linux AArch64

Use an empty output directory and the sibling source revisions below. Use
absolute paths for the overrides if the checkouts are elsewhere. The make
targets use the existing build tools and run on CPU. A cold reconstruction
needs a disposable copy of the compiler checkout.

| Input | Revision |
| --- | --- |
| `MV` for seed, IR, SHA-256 and Goldilocks | `omega-mv 88383b016dbe6c4b31f1ae4913649b84f0462f3c` |
| `AI` for the rank-one experiment slab | `omega-proof-ai 75a601d4dc9dd016a51fc7e751ca41c122c86c08` |
| `EV` for the native arithmetic prelude | `omega-evidentia 61ed15d6327b2b7d549f6ea6c8b55175175ea467` |

Use Lean 4.36.0, the native Evidentia store and v2 kernel, Bazinga, the
inspector, Icarus 12.0, Verilator 5.020, Yosys 0.33 (2584903a060),
nextpnr-ecp5 0.6-3build5 and Trellis 1.4-2build4. The default target
`word` includes CPU, instruction-level replay and proof checks. `short`
adds fast Icarus controls. `dry-run` includes the long Verilator tests
and two independent routes.

```sh
make dry-run OUT="$(mktemp -d)"
```

Use `replay` for a new slab and a matching `tools/do-gpu/receipt` proof over
the exact bytes of that slab. Supply the expected root from a trusted review
of the intended statement. An arbitrary root copied from an untrusted header
would permit a different theorem.

```sh
make replay OUT="$(mktemp -d)" SLAB="$slab" STARK="$proof" EXPECTED_ROOT="$root"
```

The bench first checks the private copy with the native kernel and reference
STARK verifier. It then compares the RTL statement to the CPU statement and
the RTL counters to the independent machine. It flips a header bit, a payload
bit and the proof magic before replaying the intact bytes.

## Verification boundary

* `om_stream` takes six **independent expected** little-endian 64-bit
  words, then one OMZK01 v2 proof. All six expectations are enabled.
  The 600-byte header and 67 openings of 2,848 bytes give 191,416 proof
  bytes. Only one opening is buffered. The code checks canonical elements,
  the Fiat–Shamir transcript, out-of-domain values, the 20-bit grind,
  queries, Merkle paths and FRI over the pinned quadratic extension with
  blowup eight. Each opening must consume exactly its available bytes.
* `om_pair` first takes a **trusted** 128-byte header, then an entire
  untrusted OMEV02 slab including its own header, then one OMZK01 proof.
  The trusted source is a host that already verified the intended root
  under `--no-axioms`. The harness copies the checked header only after that
  gate. An external controller would have to keep control of the trust wire.
  RTL checks the profile, mask, counts, exact header, declared payload length
  and payload SHA-256. The payload must be nonempty and below 1,048,420 bytes.
  The theorem and its type checking remain the host kernel's responsibility.
* A second SHA-256 stream hashes the exact slab with the 28-byte domain
  tag from the broker. Four big-endian 64-bit digest limbs must be canonical
  Goldilocks elements. Starting from `x, y, c, delta`, 31 simultaneous steps
  update `(x,y,c)` to `(y, y³ + x + c, c + delta)`. The remaining two
  expectations are final `x,y`. The hardware uses 155 field operations
  before handing the six words to the inner verifier. The STARK statement
  covers this recurrence. It cannot establish what happened on a remote GPU.
* Transfer one byte on each rising edge with both `valid` and `ready`.
  Hold data, source and `last` stable under backpressure. Assert `last`
  only on the final proof byte. The terminal status latches until reset.
  A sender that stops without `last` can leave the receiver waiting.
  The simulation watchdog is external.

## From a seed to the sequencer

The 408-byte seed reconstructs the pinned compiler at
`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`.
The seeded front end emits a 96,764-byte OSC1IR unit with 81 functions,
681 blocks and 4,624 operations. The checker and both decoders require
`8f20aa7de2702895531d603753bbefb555c20613da2b3549e3739c11d252f508`.
The reader and lowering are deliberately specific to this graph. Altered
and truncated inputs must emit no images. Unsupported new programs require
a separate review of the graph, memory map and intrinsics.

`stgen` assigns fixed disjoint frames, copies simultaneous branch parameters
through scratch, and emits 4,534 instructions in a 48-bit ROM and a layout
using 6,169 data words. Both stores have 8,192 entries. Calls use a 16-slot
return stack. Peak depth was eight. SHA-256, field addition, subtraction,
multiplication, input and finish use dedicated instructions. `stmachine`
executes the two memory images separately. The CPU, independent machine
and reference runner see the same input. The [program and image
digests](observed/images.sha256) also pin both emitted Verilog sources.

The [Stream proof](observed/Stream.evp) has 114 declarations with zero
declared axioms and root `0ce4ac36e2c86646e5418f78324f999491f1d60e1f1e8cb73556c0a7034a61de`.
It checks finite counting identities and Boolean gating. [Lean](Stream.lean)
checks 18 statements about layout, ranges, padding, cursor uniqueness,
the last-byte flag, limb comparison and the abstract acceptance predicate.
These checks leave compiler correctness, cryptographic soundness, cycle
equivalence and the full RTL state machine outside the formal proof.

## Observations from 14 December 2026

The direct simulation accepted two historical GPU manifests and the rank
slab. It rejected 12 controls. The paired simulation accepted the profile,
budget, rank and Stream slabs and rejected 13 controls. Both the machine
and Verilator processed 22,758,673 instructions on the first manifest.
The paired replay of the Stream slab took 202,087,487 simulation cycles.
These counters include testbench stalls.

| Top | COMB | FF | DP16KD | DSP | I/O | Requested | Routed fmax | Packed bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| om_stream | 17,644 | 12,957 | 53 | 0 | 23 | 150 MHz | 160.33 MHz | 660,903 |
| om_pair | 37,446 | 28,633 | 53 | 0 | 24 | 120 MHz | 123.47 MHz | 957,931 |

Both routes fell short of 200 MHz. They use LFE5U-85F, speed 8, CABGA756,
seed 1 and timing weight 20. I/O placement is unconstrained. The
`ECP5_OUTREG` build puts the second read register in each physical
DP16KD. Unpacking checks the part, all 53 initialized RAM blocks and both
ports' output register settings. Repacking must reproduce each dry bitstream
byte for byte. Functional simulation uses the two-register RTL model.
Post-route gate simulation, board constraints, measured clock, performance
on silicon, programming and tape-out are outside this run.

[Direct cases](observed/direct.log) · [Paired cases](observed/pair.log) ·
[Machine counters](observed/machine.log) · [Input hashes](observed/frames.sha256) ·
[Bitstream hashes](observed/route.sha256) · [Seeded units](observed/assembled.sha256).

The [second Linux build](observed/harness.sha256) used the Harness pin
`34d611ca0415eab1728d3234911d90e74af17ba9ab0c581d559f48274d7ca6d3`. The [ad-hoc signed
Apple silicon binaries](observed/macos.sha256) used the separate compiler
`31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72` with target `a64macos`.

The following parameters come from the pinned reference verifier. The
Johnson estimate describes that protocol profile. The Lean model checks
the finite arithmetic and framing properties described above.

```text
lean_version: 4.36.0
sorry_count: 0
native_decide_count: 0
axioms: [propext, Classical.choice, Quot.sound]
broken_model_controls: 4/4 refuted (REFUTED_AS_EXPECTED)
extension_degree: 2
blowup_factor: 8
fri_queries: 67
pow_grinding_bits: 20
conjectured_soundness_bits: 128
proven_johnson_bits: 120.5
```
