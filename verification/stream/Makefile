# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# One assembly of the seeded verifier for CPU and OSC1IR.
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.NOTPARALLEL:
MV ?= $(abspath ../../../omega-mv)
S := $(MV)/seed/ng/sha256.om
V := $(MV)/apps/omega-zk/goldilocks_stark.om
OUT ?= $(abspath ../../build/stream)
D := $(abspath $(OUT))
pin = printf '%s  %s\n' '$(1)' '$(2)' | shasum -a 256 --quiet -c -
.DEFAULT_GOAL := word
.PHONY: source
source:
	mkdir -p "$(D)"
	$(call pin,d1493267d0c2e5f574c0a5634e81e122b17322ac05f67b3b3a8034bc39097c5e,$(S))
	$(call pin,79e96e201d7583908571ea4dd80e71e822e82abdcec6572c9680982d1be9eae8,$(V))
	{ echo om2; sed '/^fn /,$$d;s/sh_dat uchar 16777216/sh_dat uchar 256/' "$(S)"; \
	  sed -n '1,/^text zk_t_mk_nd /p' "$(V)" | sed '/^global zk_bufl /,/^global zk_parsed_u64 /d; /^global zk_tr_[xy] /d; /^global zk_cx /,/^global zk_comp1 /d; /^global zk_tmp1 /,/^global zk_trees /d; s/zk_tmp ulong 256/zk_tmp ulong 32/;s/zk_buf uchar 262144/zk_buf uchar 2848/'; \
	  sed -n '/^fn sh_init /,/^fn sh_hexd /{ /^fn sh_hexd /!p; }' "$(S)"; \
	  cat input.om; \
	  sed -n '/^fn zk_get_u16 /,/^end$$/p; /^fn zk_get_u32 /,/^end$$/p; /^fn zk_get_u64 /,/^end$$/p; /^fn zk_put_u64_sh /,/^end$$/p; /^fn zk_set_fail /,/^fn poly_eval_cx_fp2 /{ /^fn poly_eval_cx_fp2 /!p; }; /^fn poly_eval_rc_fp2 /,/^end$$/p; /^fn mk_init_layout /,/^fn mk_node_hash /{ /^fn mk_node_hash /!p; }; /^fn mk_node_pair /,/^end$$/p; /^fn mk_verify_path /,/^fn pow_fast_prep /{ /^fn pow_fast_prep /!p; }; /^fn air_init_rc /,/^end$$/p; /^fn air_prep_denoms /,/^fn prv_coset_lde_which /{ /^fn prv_coset_lde_which /!p; }; /^fn ver_parse_params /,/^  put zk_ver_pos 0 ZK_HDR_BYTES$$/{ /^  put zk_ver_pos 0 ZK_HDR_BYTES$$/!p; }' "$(V)"; \
	  cat query.om; } > "$(D)/stream.om"

# Keep compilation and host proofs separate from long implementation checks.
.DELETE_ON_ERROR:
ROOT := $(abspath ../..)
AI ?= $(ROOT)/../omega-proof-ai
EV ?= $(ROOT)/../omega-evidentia
NG := $(MV)/seed/ng
I := $(NG)/src/ir.om
GL := ../../src/goldilocks_alu_core.om
BR := $(MV)/tools/do-gpu
BC := ../../src/osc1ir_to_rtl.om
UNITS := stgen stscan stframe stmachine stcounts stream
FILES := reader.om decode.om
HARDWARE := memory.om ../ecp5/sha.om hardware.om join.om lower.om
OMC := $(MV)/seed/out/omc
INSPECTOR ?= $(HOME)/.local/bin/omega-inspector
LEAN ?= $(HOME)/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean
KERNEL ?= $(HOME)/.local/bin/evidentia_kernel_v2
STORE ?= $(HOME)/.local/bin/evidentia_store
ZINGA ?= $(HOME)/workspace/bazinga/bin/zinga
PROOF := 0ce4ac36e2c86646e5418f78324f999491f1d60e1f1e8cb73556c0a7034a61de
RANK := 10b40d378cd61acc23bcfcbc96c1630a263f65f93677165c96ceec23e48dddf6
PROFILE := d10c7754d063ec7e5c226efe067f3ad97aa88c687ebaad28f4cf9cffb9cb3338
BUDGET := 7b31e62dfa34eadd79db4769632613f3113ea16bc36684706c2723b1a736c163
IR := 8f20aa7de2702895531d603753bbefb555c20613da2b3549e3739c11d252f508
T := timeout -k 10 120
OBS := $(CURDIR)/observed
.PHONY: cold assemble build proof lower inputs word verify
cold:
	$(MAKE) -C ../ecp5 cold OUT="$(D)/cold" MV="$(MV)"

assemble: source
	$(call pin,40c6c109b0317f1fc470a27b2788c8ed8dd041726bed8876967a9dfb6348cf33,$(I))
	$(call pin,2905cedf678a0da2d29dbd3d8aa99e760d4ba3d2fac42abebc00a033933a752d,$(BR)/receipt.om)
	$(call pin,7996d2a856c27964e1c9cb058b17f8c567c41cea22f26aa24ebcc60871d0ded2,$(GL))
	$(call pin,f6e42ba126d8345f9a441c63a1a29dc8653c99d76f753f5e80e61ea3e7a24e84,$(BC))
	for unit in stgen stscan; do \
	  files="$(FILES) inspect.om"; if test "$$unit" = stgen; then files="$(FILES) $(HARDWARE)"; fi; \
	  { echo om2; sed -n '/^text i_rows /p;/^global i_rok /,/^global i_n /p' "$(I)"; \
	    sed '/^fn /,$$d;s/sh_dat uchar 16777216/sh_dat uchar 131072/' "$(S)"; \
	    if test "$$unit" = stgen; then sed -n '/^text br_label /p' "$(BR)/receipt.om"; sed -n '/^text bc_/p' "$(BC)"; fi; \
	    for f in $$files; do sed '/^fn /,$$d' "$$f"; done; \
	    sed -n '/^fn ir_rskip /,/^note ---- builder /p' "$(I)"; \
	    for f in "$(S)" $$files; do sed -n '/^fn /,$$p' "$$f"; done; } > "$(D)/$$unit.om"; done
	for unit in frame machine; do \
	  size=256; if test "$$unit" = frame; then size=1048576; fi; \
	  { sed '/^fn /,$$d' "$(GL)"; sed '/^fn /,$$d;s/sh_dat uchar 16777216/sh_dat uchar '"$$size"'/' "$(S)"; \
	    sed '/^fn /,$$d' "$$unit.om"; sed -n '/^fn /,$$p' "$(GL)" | sed '/^fn main /,$$d'; \
	    for f in "$(S)" "$$unit.om"; do sed -n '/^fn /,$$p' "$$f"; done; } > "$(D)/st$$unit.om"; done
	cp counts.om "$(D)/stcounts.om"

build: assemble
	$(call pin,6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173,$(OMC))
	cd "$(D)"; for unit in $(UNITS); do \
	  $(T) "$(INSPECTOR)" scan --strict "$$unit.om"; \
	  $(T) "$(OMC)" < "$$unit.om" > "$$unit"; chmod +x "$$unit"; done
	cd "$(D)"; sha256sum -c "$(OBS)/assembled.sha256"

proof: build
	cd "$(D)"; ./stcounts > counts.evp; cat counts.evp "$(CURDIR)/Join.evp" > Stream.evp; cmp Stream.evp "$(OBS)/Stream.evp"
	$(T) "$(STORE)" author "$(EV)/specs/native/induction.evp" "$(D)/types"
	$(T) "$(STORE)" author "$(EV)/specs/native/arithmetic.evp" "$(D)/base" "$(D)/types"
	cd "$(D)"; $(T) "$(STORE)" author Stream.evp stream.raw base; cmp stream.raw "$(OBS)/Stream.omev2"
	$(T) "$(KERNEL)" --verify-v2 "$(D)/stream.raw" --no-axioms --require-root $(PROOF)
	$(T) "$(ZINGA)" verify-proofs "$(KERNEL)" "$(D)/stream.raw" $(PROOF)
	cd "$(D)"; sed '1s/Count.times 8 7/Count.times 8 6/' Stream.evp > digit.evp; \
	  sed '/^theorem Stream.noProof/,+1s/Switch.on Switch.off) Switch.off/Switch.on Switch.off) Switch.on/' Stream.evp > gate.evp; \
	  for s in gate digit; do $(T) "$(STORE)" author "$$s.evp" "$$s.bad" base; \
	    rc=0; $(T) "$(KERNEL)" --verify-v2 "$$s.bad" --no-axioms || rc=$$?; test "$$rc" = 76; done
	cd "$(D)"; sed 's/2848 67 600/2848 66 600/' stcounts.om | $(T) "$(OMC)" > bad_counts; chmod +x bad_counts; \
	  rc=0; ./bad_counts > rejected || rc=$$?; test "$$rc" = 76; test ! -s rejected
	$(T) "$(LEAN)" -j1 -DwarningAsError=true Stream.lean > "$(D)/axioms.txt"; cmp "$(D)/axioms.txt" observed/axioms.txt
	sed 's/191463 ↔/191462 ↔/;s/1048420 ↔/1048419 ↔/;s/191416 ∧/191415 ∧/;s/4534 < 2\^13/4534 < 2^12/' Stream.lean > "$(D)/Wrong.lean"; \
	  rc=0; $(T) "$(LEAN)" -j1 "$(D)/Wrong.lean" > "$(D)/broken.txt" || rc=$$?; test "$$rc" = 1; test "$$(grep -c 'error:' "$(D)/broken.txt")" = 4; \
	  grep -F 'omega' "$(D)/broken.txt"; grep -F 'proved that the proposition' "$(D)/broken.txt"

lower: cold build
	{ printf '@ng front-ir\n'; cat "$(D)/stream.om"; } | $(T) "$(D)/cold/ng" > "$(D)/stream.oir"
	cd "$(D)"; $(T) cold/ngcheck < stream.oir | grep -F 'ACCEPT $(IR) fns=81 blocks=681 ops=4624'
	cd "$(D)"; $(T) ./stscan < stream.oir > scan; $(T) ./stgen S < stream.oir | grep -Fx 'OSC1IR_STREAM 4534 6169 69'
	cd "$(D)"; ./stgen C < stream.oir > C.mem; ./stgen D < stream.oir > D.mem; \
	  ./stgen V < stream.oir > top.v; ./stgen J < stream.oir > join.v; \
	  head -c -1 stream.oir > short.oir; { printf 'X'; tail -c +2 stream.oir; } > changed.oir; \
	  for f in short changed; do for op in C D V J; do rc=0; ./stgen "$$op" < "$$f.oir" > reject || rc=$$?; \
	    test "$$rc" = 65; test ! -s reject; done; rc=0; ./stscan < "$$f.oir" > reject || rc=$$?; test "$$rc" = 65; done
	cd "$(D)"; sha256sum -c "$(OBS)/images.sha256"

inputs: proof
	$(MAKE) -C "$(BR)" receipt OUT="$(D)/broker" OMC="$(OMC)"
	cp "$(AI)/rung1/exp_rsi_004/rank/results/Rank.omev2" "$(D)/rank.raw"
	cp ../ecp5/observed/profile.omev2 "$(D)/profile.raw"
	cp "$(BR)/tests/budget.omev2" "$(D)/budget.raw"
	$(T) "$(KERNEL)" --verify-v2 "$(D)/rank.raw" --no-axioms --require-root $(RANK)
	$(T) "$(KERNEL)" --verify-v2 "$(D)/profile.raw" --no-axioms --require-root $(PROFILE)
	$(T) "$(KERNEL)" --verify-v2 "$(D)/budget.raw" --no-axioms --require-root $(BUDGET)
	cd "$(D)"; for id in budget profile rank stream; do \
	  $(T) ./broker/receipt prove --out "$$id.omzk" < "$$id.raw"; \
	  $(T) ./broker/receipt verify --in "$$id.omzk" < "$$id.raw"; \
	  { head -c 128 "$$id.raw"; cat "$$id.raw" "$$id.omzk"; } > "$$id.pair"; \
	  { ./stframe < "$$id.raw"; cat "$$id.omzk"; } > "$$id.direct"; done
	cd "$(D)"; for id in gpu m11; do \
	  name=DO-GPU-BURST; if test "$$id" = m11; then name=DO-M11-ADMISSION; fi; \
	  dir="$(MV)/evidence/$$name-20261214"; \
	  $(T) ./broker/receipt verify --in "$$dir/receipt.omzk" < "$$dir/MANIFEST.sha256"; \
	  { ./stframe < "$$dir/MANIFEST.sha256"; cat "$$dir/receipt.omzk"; } > "$$id.frame"; done
	cd "$(D)"; sha256sum -c "$(OBS)/frames.sha256"

word: lower inputs
	cd "$(D)"; for f in gpu.frame m11.frame rank.direct budget.direct profile.direct stream.direct; do \
	  $(T) ./stream < "$$f"; cat C.mem D.mem "$$f" | $(T) ./stmachine; done | tee machine.log; cmp machine.log "$(OBS)/machine.log"
	cd "$(D)"; $(T) cold/ngrun stream.oir 300000000 < gpu.frame
	cd "$(D)"; { ./stframe < budget.raw; cat profile.omzk; } > swapped; \
	  { cat gpu.frame; printf 'X'; } > extra; head -c -1 gpu.frame > short; \
	  for f in swapped short extra; do want=71; if test "$$f" = swapped; then want=62; fi; \
	    rc=0; $(T) ./stream < "$$f" || rc=$$?; test "$$rc" = "$$want"; \
	    rc=0; cat C.mem D.mem "$$f" | $(T) ./stmachine || rc=$$?; test "$$rc" = "$$want"; done
	cd "$(D)"; rc=0; ./stframe < /dev/null > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	  head -c 1048576 /dev/zero > large; rc=0; ./stframe < large > reject || rc=$$?; test "$$rc" = 65; test ! -s reject
	@echo STREAM_WORD_PASS

# Simulation has two independent executables. The first few controls also
# run on Icarus, so no Verilator optimization can hide framing failures.
.PHONY: short sim-direct sim-pair simulate verify route dry-run
short: word
	cp tb_stream.v tb_pair.v "$(D)/"
	cd "$(D)"; $(T) iverilog -g2012 -s tb_stream -o stream.iv top.v tb_stream.v; \
	  $(T) vvp stream.iv +quick | grep -F STREAM_SHORT_PASS
	cd "$(D)"; $(T) iverilog -g2012 -s tb_pair -o pair.iv top.v join.v tb_pair.v; \
	  $(T) vvp pair.iv +short | grep -F PAIR_SHORT_PASS

sim-direct: short
	cd "$(D)"; $(T) verilator --binary --timing -O3 -j 2 -MAKEFLAGS OPT_FAST=-O3 --Mdir obj_stream --top-module tb_stream top.v tb_stream.v >stream.build 2>&1
	cd "$(D)"; timeout -k 10 2500 stdbuf -oL obj_stream/Vtb_stream | tee stream.log; \
	  grep -E '^(CASE |STREAM_)' stream.log | cmp - "$(OBS)/direct.log"
sim-pair: short
	cd "$(D)"; $(T) verilator --binary --timing -O3 -j 2 -MAKEFLAGS OPT_FAST=-O3 --Mdir obj_pair --top-module tb_pair top.v join.v tb_pair.v >pair.build 2>&1
	cd "$(D)"; timeout -k 10 3200 stdbuf -oL obj_pair/Vtb_pair | tee pair.log; \
	  grep -E '^(PAIR |PAIR_)' pair.log | cmp - "$(OBS)/pair.log"

simulate: sim-direct sim-pair
verify: simulate
	@echo STREAM_VERIFY_PASS

# Simulation expresses two read clocks. The synthesis define places the
# second register in each DP16KD. Require exactly 53 EBRs and verify
# both output-register modes on the unpacked physical configuration.
route: lower
	cd "$(D)"; for name in direct pair; do \
	  mkdir -p "$$name"; cp top.v join.v C.mem D.mem "$$name/"; \
	  (cd "$$name"; top=om_stream; src=top.v; mhz=150; \
	   if test "$$name" = pair; then top=om_pair; src="top.v join.v"; mhz=120; fi; \
	   $(T) yosys -ql synth.log -p "read_verilog -DECP5_OUTREG $$src; hierarchy -check -top $$top; synth_ecp5 -top $$top -noflatten; flatten; clean; select -assert-count 53 t:DP16KD; setparam -set REGMODE_A \"OUTREG\" -set REGMODE_B \"OUTREG\" t:DP16KD; check -assert; stat; write_json receipt.json"; \
	   timeout -k 10 650 nextpnr-ecp5 --85k --speed 8 --package CABGA756 --seed 1 --placer-heap-timingweight 20 --freq "$$mhz" --json receipt.json --textcfg routed.config --report timing.json --lpf-allow-unconstrained >route.log 2>&1; \
	   grep 'frequency for clock' route.log | tail -1 | grep -F "(PASS at $$mhz.00 MHz)"; \
	   $(T) ecppack --compress routed.config dry.bit; \
	   $(T) ecpunpack dry.bit unpacked.config >unpack.log 2>&1; \
	   grep -Fx '.device LFE5U-85F' unpacked.config; grep -Fx '.comment Part: LFE5U-85F-8CABGA756' unpacked.config; \
	   test "$$(grep -c '^.bram_init ' unpacked.config)" = 53; \
	   for port in A B; do test "$$(grep -c "REGMODE_$$port OUTREG" unpacked.config)" = 53; done; \
	   $(T) ecppack --compress unpacked.config repack.bit; cmp dry.bit repack.bit; \
	   head -c -1 dry.bit >truncated; rc=0; cmp -s truncated repack.bit || rc=$$?; test "$$rc" = 1); \
	done; sha256sum -c "$(OBS)/route.sha256"
	@echo STREAM_ROUTE_PASS

dry-run: verify route
	@echo STREAM_DRY_RUN_PASS device=LFE5U-85F-8 package=CABGA756 location_constraints=0 programmed=0

# Replay another independently checked slab. Work only from private copies.
.PHONY: replay
replay: lower
	test -n "$(SLAB)" && test -n "$(STARK)" && test -n "$(EXPECTED_ROOT)"
	mkdir -m700 "$(D)/replay"
	cp "$(SLAB)" "$(D)/replay/checked.raw"
	cp "$(STARK)" "$(D)/replay/checked.omzk"
	cp tb_replay.v "$(D)/top.v" "$(D)/join.v" "$(D)"/*.mem "$(D)/replay/"
	$(MAKE) -C "$(BR)" receipt OUT="$(D)/replay/broker" OMC="$(OMC)"
	cd "$(D)/replay"; $(T) "$(KERNEL)" --verify-v2 checked.raw --no-axioms --require-root "$(EXPECTED_ROOT)"; \
	  $(T) ./broker/receipt verify --in checked.omzk < checked.raw; \
	  $(T) ../stframe < checked.raw > statement; cat statement checked.omzk > direct; \
	  $(T) ../stream < direct; cat C.mem D.mem direct | $(T) ../stmachine > machine; \
	  { head -c 128 checked.raw; cat checked.raw checked.omzk; } > replay.pair
	cd "$(D)/replay"; $(T) verilator --binary --timing -O3 -j 2 -MAKEFLAGS OPT_FAST=-O3 --Mdir obj --top-module tb_replay top.v join.v tb_replay.v > build.log 2>&1
	cd "$(D)/replay"; timeout -k 10 1600 stdbuf -oL obj/Vtb_replay | tee replay.log; \
	  grep '^MODEL ' replay.log | cut -d' ' -f2- | cmp - <(tail -1 machine); \
	  grep -Fx 'STREAM_REPLAY_PASS accepted=1 rejected=3' replay.log
