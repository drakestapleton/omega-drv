# Rung 4 Verification Receipt — Post-Synthesis Gate-Level Netlist Equivalence & Open-Toolchain Lattice ECP5-85F FPGA Bitstream

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv`
- **Reproducible Gate Script:** `scripts/gate_rung4_fpga_gatesim.sh` (invoked automatically by `gate_rung4_codesign_seed.sh`)
- **RTL Generator (Pure Seeded OM-2):** `src/omdrv_emit_rtl.om` (`omega-inspector scan --strict`: `CLEAN`, `rc=0`, `0` C/gcc, `0` Python)
- **Hardware Scope:**
  - `POST_SYNTH_GATE_EQUIV_VERIFIED` (Yosys formal SAT `equiv_status -assert` + Icarus Verilog 13.0 + Verilator 5.054 gate-level sim + broken-model negative control on both `sm121` and `future-chip-2035`)
  - `FPGA_PNR_BITSTREAM_VERIFIED` (Open-toolchain `yosys 0.33` + `nextpnr-ecp5 0.6-3build5` + `Project Trellis ecppack/ecpunpack 1.4-2build4` targeting Lattice `LFE5U-85F-6CABGA756`, Device ID `0x41113043`, all `317/365` I/O pins routed directly with `0` pins dropped, deterministic across repeated `--seed 1` runs)
  - `physical_fpga_usb_flash=NOT_RUN` (no physical ECP5 FPGA board attached)
  - `gpu_silicon=NOT_RUN` (0% GB10 GPU touched; Spark CPU-only userspace run under `nice -n 19` in `~/.local/opt/fpga` + `bwrap`, zero `/etc` or root modifications)

## 1. Post-Synthesis Gate-Level Netlist Export & Formal/Sim Equivalence

Synthesized with Yosys `0.71+post` (`read_verilog ...; hierarchy -check -top omdrv_cmdproc_rv64; proc; opt; techmap; opt; stat; write_verilog -noattr ...`) and verified against `tb_omdrv_cmdproc_rv64.v` + `$(yosys-config --datdir)/simcells.v`:

| Target | Behavioral RTL SHA-256 | Gate-Level Netlist Artifact | Gate-Level Netlist SHA-256 | Exact Cell Breakdown (`stat`) | Yosys Formal SAT (`equiv_status -assert`) | Icarus Verilog 13.0 Gate Sim | Verilator 5.054 Gate Sim |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `sm121` (`MAX_REGS=64`, `MAX_SMEM=101376`) | `10bebc4d5745078826303770c8de2b2694abb75a9838b73c98afb004cd818f2a` | `build/omdrv_cmdproc_rv64_gates.v` | `41213b2c46368136c469ce42aeb87ffe7c4d782800b9f7214a37ebf1eed51492` | **`2,026` cells** (`982 $_AND_`, `469 $_OR_`, `298 $_NOT_`, `190 $_XOR_`, `41 $_MUX_`, `37 $_DFFE_PN0P_`, `9 $_DFF_PN0_`; `15` ports / `317` port bits) | `PASS` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` |
| `future-chip-2035` (`MAX_REGS=128`, `MAX_SMEM=524288`) | `f22e87c6a4b5aa046c9ccd845d2cdb74f127c4ae16d295fe93c3d88542e81976` | `build/future2035/omdrv_cmdproc_rv64_gates.v` | `a1d4851b5aa5990668dd01f85c38770e5ec10469789844c2919412b4441e6d84` | **`2,027` cells** (`981 $_AND_`, `470 $_OR_`, `299 $_NOT_`, `190 $_XOR_`, `41 $_MUX_`, `37 $_DFFE_PN0P_`, `9 $_DFF_PN0_`; `15` ports / `317` port bits) | `PASS` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` |

### Broken-Model Negative Control on Synthesized Gate-Level Netlist

In a temporary copy of `build/omdrv_cmdproc_rv64_gates.v`, `assign inv9_smem0_ok = _0097_ | _0096_;` was forced to `assign inv9_smem0_ok = 1'b1;` (disabling the `INV-9` QMD `SMEM=0 -> fault 29` hardware interlock after synthesis):

| Simulator | Outcome | Observed Evidence |
| :--- | :--- | :--- |
| Icarus Verilog 13.0 (`vvp`) | `DETECTED` (`rc=1`) | `RTL_FAIL exp_grant=0 got=1 exp_fault=29 got=0`, `RTL_FAIL unsafe safe_cmd=7`, `OMDRV_RTL_SIM_FAIL fails=2 blocked=6` |
| Verilator 5.054 (`--binary --timing`) | `DETECTED` (`rc=1`) | `RTL_FAIL exp_grant=0 got=1 exp_fault=29 got=0`, `RTL_FAIL unsafe safe_cmd=7`, `OMDRV_RTL_SIM_FAIL fails=2 blocked=6` |

## 2. Open-Toolchain Lattice ECP5-85F (`LFE5U-85F-6CABGA756`) Place-and-Route & Deterministic Bitstream

Built natively on DGX Spark AArch64 Linux (`nice -n 19`, userspace `~/.local/opt/fpga` via `apt-get download` + `dpkg-deb -x` + `bwrap`, zero `/etc` edits, 0% GPU) directly from unmodified `omdrv_cmdproc_rv64` (all `317` port bits routed to physical `TRELLIS_IO` pads; zero wrapper, zero dropped pins):

| Target | ECP5 Synthesis (`synth_ecp5`) | `nextpnr-ecp5` Utilization (`LFE5U-85F-6CABGA756`, `--seed 1`) | Post-Route Timing (`Fmax` & I/O Paths) | Compressed Bitstream Artifact | Bytes | SHA-256 (`ecppack --compress`) | Determinism & `ecpunpack` Round-Trip |
| :--- | :--- | :--- | :--- | :--- | ---: | :--- | :--- |
| `sm121` | `822` cells (`328 LUT4`, `336 CCU2C`, `78 PFUMX`, `34 L6MUX21`, `46 TRELLIS_FF`; `0` check problems) | `TRELLIS_COMB: 1,058 / 83,640 (1%)`, `TRELLIS_FF: 46 / 83,640 (0%)`, `TRELLIS_IO: 317 / 365 (86%)`, `DCCA: 1 / 56 (1%)` | **`233.86 MHz`** reg-to-reg (`PASS` at `12.00 MHz`); `<async>->clk`: `24.79 ns`; `clk-><async>`: `8.05 ns` | `build/omdrv_cmdproc_rv64_ecp5_85k.bit` | `302,665` (`2,421,320` bits; raw `1,927,725 B`) | `e92d84d20a29f9c40b08a5f675b0ebe180252f05793d4510ac26d30eff98094a` | `PASS` (Run 1 == Run 2 bit-exact; `ecpunpack` -> `.device LFE5U-85F`, ID `0x41113043`, `13,294` frames, `DONE`) |
| `future-chip-2035` | `826` cells (`329 LUT4`, `336 CCU2C`, `80 PFUMX`, `35 L6MUX21`, `46 TRELLIS_FF`; `0` check problems) | `TRELLIS_COMB: 1,059 / 83,640 (1%)`, `TRELLIS_FF: 46 / 83,640 (0%)`, `TRELLIS_IO: 317 / 365 (86%)`, `DCCA: 1 / 56 (1%)` | **`235.90 MHz`** reg-to-reg (`PASS` at `12.00 MHz`); `<async>->clk`: `23.87 ns`; `clk-><async>`: `7.11 ns` | `build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit` | `301,776` (raw `1,927,725 B`) | `bd618d570d45c1da4b1667a67f33e4fe3386c5724deb671cdda0fcbbc9dd5a52` | `PASS` (`ecpunpack` verified) |

## 3. Honest Boundaries (`NOT_RUN`)

- **Physical USB FPGA Flash / Hardware-in-the-Loop Board Test:** `NOT_RUN` (no physical Lattice ECP5 development board attached to Spark or MacBook).
- **Physical ASIC Tape-Out / GDSII Signoff:** `NOT_RUN`.
