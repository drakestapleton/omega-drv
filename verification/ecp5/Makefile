# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Linux AArch64 replay only. No programming target, USB access or submission.
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.NOTPARALLEL:
.DELETE_ON_ERROR:
ROOT := $(abspath ../..)
MV ?= $(ROOT)/../omega-mv
EV ?= $(ROOT)/../omega-evidentia
OUT ?= $(ROOT)/build/ecp5-profile
D := $(abspath $(OUT))
Z := $(MV)/evidence/DO-GPU-BURST-20261214
C := $(MV)/tools/do-gpu/tests/budget.omev2
SHA := $(MV)/seed/ng/sha256.om
OMC := $(MV)/seed/out/omc
INSPECTOR ?= $(HOME)/.local/bin/omega-inspector
LEAN ?= $(HOME)/.elan/bin/lean
KERNEL ?= $(HOME)/.local/bin/evidentia_kernel_v2
STORE ?= $(HOME)/.local/bin/evidentia_store
T := timeout -k 5 90
DECL := ^(global|const|text)[ ]
SRCS = "$(D)/base.om" "$(SHA)" "$(D)/bc.om" core.om relation.om sha.om stream.om emit.om
PROOF := d10c7754d063ec7e5c226efe067f3ad97aa88c687ebaad28f4cf9cffb9cb3338
.PHONY: dry-run verify cold proof lower simulate route
dry-run: verify route
	@echo DRY_RUN_PASS device=LFE5U-85F-8 package=CABGA756 location_constraints=0 programmed=0

verify: cold proof lower simulate
	@echo PROFILE_CHECK_PASS

$(D):
	mkdir -m 700 -p "$@"

cold: | $(D)
	cd "$(ROOT)"; sha256sum --quiet -c docs/evidence/SHA256SUMS.txt
	cd "$(MV)"; $(T) sh seed/omega-from-seed.sh --verify > "$(D)/cold.log"; grep -F 'PASS seed0 408 bytes' "$(D)/cold.log"; grep -F 'omc fixpoint 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173' "$(D)/cold.log"
	cd "$(MV)"; cat seed/ng/sha256.om seed/ng/ngbuild.om | $(T) "$(OMC)" > "$(D)/ngbuild"; chmod +x "$(D)/ngbuild"
	cd "$(MV)"; for n in ng ngcheck ngrun; do $(T) "$(D)/ngbuild" build "$(OMC)" "seed/ng/$$n.units" "$(D)/$$n"; chmod +x "$(D)/$$n"; done

proof: | $(D)
	$(MAKE) -C "$(Z)" OUT="$(D)/proof-pair" verify
	$(T) "$(STORE)" author "$(EV)/specs/native/induction.evp" "$(D)/types"
	$(T) "$(STORE)" author "$(EV)/specs/native/arithmetic.evp" "$(D)/base" "$(D)/types"
	$(T) "$(STORE)" author Profile.evp "$(D)/profile.omev2" "$(D)/base"
	cmp "$(D)/profile.omev2" observed/profile.omev2
	$(T) "$(KERNEL)" --verify-v2 "$(D)/profile.omev2" --no-axioms --require-root $(PROOF)
	sed 's/Count.plus 31 1/Count.plus 30 1/' Profile.evp > "$(D)/wrong.evp"
	$(T) "$(STORE)" author "$(D)/wrong.evp" "$(D)/wrong.omev2" "$(D)/base"
	rc=0; $(T) "$(KERNEL)" --verify-v2 "$(D)/wrong.omev2" --no-axioms || rc=$$?; test "$$rc" = 76
	$(T) "$(LEAN)" -DwarningAsError=true Profile.lean | cmp - observed/axioms.txt
	sed 's/0xfffffffefffffffa/0xfffffffefffffffb/;s/10546870277671867258/10546870277671867259/' Profile.lean > "$(D)/wrong.lean"
	rc=0; $(T) "$(LEAN)" -DwarningAsError=true "$(D)/wrong.lean" > "$(D)/fail.log" 2>&1 || rc=$$?; test "$$rc" = 1; test "$$(grep -c 'is false' "$(D)/fail.log")" = 2

lower: cold proof
	{ printf '@ng front-ir\n'; cat ../../src/goldilocks_alu_core.om; } | $(T) "$(D)/ng" > "$(D)/original.oir"
	cmp ../../artifacts/goldilocks_alu_core.oir "$(D)/original.oir"
	rc=0; $(T) "$(D)/ngrun" "$(D)/original.oir" || rc=$$?; test "$$rc" = 2
	sed '/^fn main /,$$d' ../../src/goldilocks_alu_core.om > "$(D)/base.om"
	cat "$(D)/base.om" core.om selftest.om > "$(D)/field.om"
	sed -n '/^text bc_/p' ../../src/osc1ir_to_rtl.om > "$(D)/bc.om"
	{ printf 'om2\n'; grep -hE '$(DECL)' $(SRCS); grep -hvE '^(om2$$|(global|const|text) )' $(SRCS); } > "$(D)/emit.om"
	cd "$(D)"; for f in field emit; do $(T) "$(INSPECTOR)" scan --strict "$$f.om"; $(T) "$(OMC)" < "$$f.om" > "$$f"; chmod +x "$$f"; done
	$(T) "$(D)/field"
	{ printf '@ng front-ir\n'; cat "$(D)/field.om"; } | $(T) "$(D)/ng" > "$(D)/field.oir"
	$(T) "$(D)/ngcheck" < "$(D)/field.oir" | grep -F 'ACCEPT 168903f422ad7e4c9f7919e1feaa943185c1a034757a8a3bb4b00e7df290a70d fns=6 blocks=67 ops=249'
	$(T) "$(D)/ngrun" "$(D)/field.oir"
	cat "$(C)" "$(Z)/receipt.omzk" > "$(D)/pair.bin"
	cd "$(D)"; cat field.oir pair.bin > frame.bin; $(T) ./emit < frame.bin > top.v; $(T) ./emit < frame.bin | cmp - top.v
	cd "$(D)"; { printf 'Z'; tail -c +2 frame.bin; } > bad; rc=0; $(T) ./emit < bad > rejected || rc=$$?; test "$$rc" = 64; test ! -s rejected
	cd "$(D)"; { cat field.oir; printf 'X'; tail -c +2 pair.bin; } > bad; rc=0; $(T) ./emit < bad > rejected || rc=$$?; test "$$rc" = 64; test ! -s rejected
	cd "$(D)"; { cat frame.bin; printf '!'; } > bad; rc=0; $(T) ./emit < bad > rejected || rc=$$?; test "$$rc" = 60; test ! -s rejected
	cd "$(D)"; head -c 7000 frame.bin > bad; rc=0; $(T) ./emit < bad > rejected || rc=$$?; test "$$rc" = 60; test ! -s rejected
	cd "$(D)"; sha256sum field.om field.oir field emit.om emit pair.bin top.v > build.sha256

simulate: lower
	$(T) iverilog -g2012 -s tb_wave4_loop5 -o "$(D)/alu-sim" ../../rtl/om_block_a_aegis.v ../../rtl/om_block_b_exit_pool.v "$(D)/top.v" ../../rtl/tb_wave4_loop5.v
	$(T) vvp "$(D)/alu-sim" | grep -F WAVE4_LOOP5_SIM_PASS
	cp tb_profile.v "$(D)/"
	cd "$(D)"; $(T) iverilog -g2012 -s om_receipt -o elaborated top.v
	cd "$(D)"; $(T) verilator --binary --timing -j 2 --top-module tb_profile top.v tb_profile.v > build.log
	cd "$(D)"; $(T) obj_dir/Vtb_profile | tee simulation.log
	grep -Fx 'PROFILE_SIM_PASS accepted=2 rejected=6' "$(D)/simulation.log"
	grep -E '^(CASE |PROFILE_)' "$(D)/simulation.log" | cmp - <(grep -E '^(CASE |PROFILE_)' observed/simulation.log)

# The speed grade and package are estimates for this dry run only. Keep the
# multiplier input registers local by deferring flattening until after mapping.
route: lower
	cmp "$(D)/build.sha256" observed/build.sha256
	cd "$(D)"; $(T) yosys -ql synth.log -p 'read_verilog top.v; hierarchy -check -top om_receipt; synth_ecp5 -top om_receipt -noflatten; flatten; clean; check -assert; stat; write_json receipt.json'
	cd "$(D)"; timeout -k 10 480 nextpnr-ecp5 --85k --speed 8 --package CABGA756 --seed 1 --placer-heap-timingweight 20 --freq 200 --json receipt.json --textcfg routed.config --report timing.json --lpf-allow-unconstrained > route.log 2>&1
	grep 'frequency for clock' "$(D)/route.log" | tail -1 | grep -F '(PASS at 200.00 MHz)'
	cd "$(D)"; $(T) ecppack --compress routed.config dry.bit
	cd "$(D)"; $(T) ecpunpack dry.bit unpacked.config > unpack.log 2>&1
	cd "$(D)"; grep -Fx '.device LFE5U-85F' unpacked.config; grep -Fx '.comment Part: LFE5U-85F-8CABGA756' unpacked.config
	cd "$(D)"; $(T) ecppack --compress unpacked.config repack.bit
	cd "$(D)"; cmp dry.bit repack.bit; sha256sum -c "$(CURDIR)/observed/route.sha256"
	cd "$(D)"; head -c -1 dry.bit > truncated.bit; rc=0; cmp -s truncated.bit repack.bit || rc=$$?; test "$$rc" = 1
	@echo DRY_PACK_PASS exact_repack=1 truncation_rejected=1

# Reproduce the historical self-test count, then replay the same four
# experiments with today's scorer. No edits to the pinned master gate.
HARNESS ?= $(ROOT)/../omega-harness
SCORE := skills/omega-turing-swarm/turing_score.om
.PHONY: master score-compat
master: score-compat
	cd "$(ROOT)"; TURING_OM="$(D)/seven.om" OMC="$(OMC)" timeout -k 10 480 sh scripts/gate_all.sh

score-compat: | $(D)
	git -C "$(HARNESS)" show 33ff0b63bc927663fa239f6e23c4dad2d83c8090:$(SCORE) > "$(D)/seven.om"
	test "$$(sha256sum "$(D)/seven.om" | cut -d' ' -f1)" = 3710394be2cbaa739f85e087954c781658a58bb30c225295ea187b31df733277
	$(T) "$(OMC)" < "$(D)/seven.om" > "$(D)/prior"; chmod +x "$(D)/prior"
	$(T) "$(OMC)" < "$(HARNESS)/$(SCORE)" > "$(D)/current"; chmod +x "$(D)/current"
	$(T) "$(D)/prior" self-test | grep -Fx 'SELF_TEST PASS 7/7'
	$(T) "$(D)/current" self-test | tee "$(D)/current.log"
	grep -Fx 'SELF_TEST PASS 8/8' "$(D)/current.log"
	cd "$(D)"; for exe in prior current; do { $(T) ./$$exe score 0 53 4 8 4 0 0 8 75 0 0 53; \
	             $(T) ./$$exe score 0 33 6 6 6 0 0 6 75 22 0 31; \
	             $(T) ./$$exe score 0 48 4 4 0 0 4 4 0 0 64 64; \
	             $(T) ./$$exe score 0 53 4 4 4 0 0 4 0 75 53 0; } > "$$exe.txt"; cmp "$$exe.txt" "$(CURDIR)/observed/vectors.txt"; done
	@echo SCORE_COMPAT_PASS vectors=4
