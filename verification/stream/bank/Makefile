# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Isolated dry run only. Requires a fresh OUT and private MV checkout.
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.NOTPARALLEL:
.DELETE_ON_ERROR:
ROOT := $(abspath ../../..)
MV ?= $(ROOT)/../omega-mv
EV ?= $(ROOT)/../omega-evidentia
AI ?= $(ROOT)/../omega-proof-ai
DN ?= $(ROOT)/../omega-droid-net
OUT ?= $(ROOT)/build/bank
D := $(abspath $(OUT))
O := $(CURDIR)/observed
P := $(D)/timed/parent
OMC := $(MV)/seed/out/omc
INSPECTOR ?= $(HOME)/.local/bin/omega-inspector
LEAN ?= $(HOME)/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean
KERNEL ?= $(HOME)/.local/bin/evidentia_kernel_v2
STORE ?= $(HOME)/.local/bin/evidentia_store
ZINGA ?= $(HOME)/workspace/bazinga/bin/zinga
SC := $(MV)/tools/do-gpu/certified
ROOT_HASH := a4221084809ecc21dcee56f84a9b1756521eb7b351c37ab9f82a71f660accf98
IDS := budget profile rank stream timing cover a b
T := timeout -k 10 150
pin = printf '%s  %s\n' '$(1)' '$(2)' | shasum -a 256 --quiet -c -
.PHONY: dry-run parent assemble inputs native formal oracle proof audit simulate route
dry-run: simulate route
	@echo BANK_DRY_RUN_PASS target=LFE5U-85F-8 package=CABGA756 location_constraints=0 programmed=0

parent:
	mkdir -p "$(D)"
	sha256sum -c observed/parent.sha256
	$(call pin,10d78752eb75424d3438ea5fce67d4fdb8c439dbcd1414ac4fd7808e33ee1ae4,$(SC)/settlement.mk)
	$(call pin,52a9570af3fbfaf9da0d6a82e52308f45fc01b0613420798e7630712e2f0b0f7,$(SC)/Makefile)
	$(MAKE) -C ../timing lower MV="$(MV)" AI="$(AI)" EV="$(EV)" OUT="$(D)/timed"
	$(MAKE) -C "$(SC)" sc-archives EV="$(EV)" OUT="$(D)/paid-replay"
	cp "$(D)"/timed/{C.mem,D.mem,top.v} "$(D)/"
	sed -n '1,/^endmodule/p' "$(D)/timed/join.v" > "$(D)/digest.v"

assemble: parent
	GL=../../../src/goldilocks_alu_core.om; S="$(MV)/seed/ng/sha256.om"; \
	  { sed '/^fn /,$$d' "$$GL"; sed '/^fn /,$$d;s/sh_dat uchar 16777216/sh_dat uchar 1473081/' "$$S"; \
	    sed '/^fn /,$$d' ../frame.om; sed -n '/^global fmt /p' ../reader.om; sed '/^fn /,$$d' render.om; \
	    sed -n '/^fn /,$$p' "$$GL" | sed '/^fn main /,$$d'; sed -n '/^fn /,$$p' "$$S"; \
	    sed -n '/^fn say /,/^fn item /p' ../reader.om | sed '$$d'; \
	    sed -n '/^fn expandStatement /,/^fn main /p' ../frame.om | sed '/^  readDigest$$/d;$$d'; \
	    sed -n '/^fn /,$$p' render.om; } > "$(D)/bankrom.om"
	{ sed '/^fn /,$$d;s/theorem Stream\./theorem Bank./' ../counts.om; \
	  sed -n '/^global cl_buf /p;/^global cl_cursor /p;/^text cl_rc /,/^text cl_depth /p;/^text cl_lf /p' ../timing/compare.om; \
	  sed '/^fn /,$$d' facts.om; sed -n '/^fn ct_speak /,/^fn main /p' ../counts.om | sed '$$d'; \
	  sed -n '/^fn cl_load /,/^fn cl_row /p' ../timing/compare.om | sed '$$d'; \
	  echo 'fn bk_init to void'; sed -n '/^  put bank_sizes /s/bank_sizes/bk_sizes/p' render.om; echo end; \
	  sed -n '/^fn /,$$p' facts.om; } > "$(D)/bankfacts.om"
	cd "$(D)"; sha256sum -c "$(O)/units.sha256"; for n in bankrom bankfacts; do \
	  $(T) "$(INSPECTOR)" scan --strict "$$n.om"; $(T) "$(OMC)" < "$$n.om" > "$$n"; \
	  chmod +x "$$n"; done; sha256sum -c "$(O)/linux.sha256"
	@echo BANK_COLD_PASS

inputs: assemble
	cp "$(P)"/{budget,profile,rank,stream}.{raw,omzk} "$(D)/"
	cp ../timing/observed/Timing.omev2 "$(D)/timing.raw"
	cp "$(DN)/hunt/coverage/observed/Cover.omev2" "$(D)/cover.raw"
	cd "$(D)"; for id in a b; do \
	  cp paid-replay/$$id.permit/Settlement.omev2 "$$id.raw"; \
	  cp paid-replay/$$id.permit/Settlement.omzk "$$id.omzk"; done; sha256sum -c "$(O)/slabs.sha256"
	cd "$(D)"; for id in timing cover; do $(T) "$(P)/broker/receipt" prove --out "$$id.omzk" < "$$id.raw"; done; \
	  sha256sum -c "$(O)/proof.sha256"
	cd "$(D)"; while read -r id root; do \
	  $(T) "$(KERNEL)" --verify-v2 "$$id.raw" --no-axioms --require-root "$$root" </dev/null; \
	  $(T) "$(ZINGA)" verify-proofs "$(KERNEL)" "$$id.raw" "$$root" </dev/null; \
	  $(T) "$(P)/broker/receipt" verify --in "$$id.omzk" < "$$id.raw"; \
	  $(T) "$(P)/stframe" < "$$id.raw" > "$$id.header"; \
	  cat "$$id.raw" "$$id.omzk" > "$$id.record"; done < "$(CURDIR)/roots.txt"; \
	  cat a.raw b.omzk > swap.record; \
	  rc=0; $(T) "$(P)/broker/receipt" verify --in b.omzk < a.raw || rc=$$?; test "$$rc" = 62; \
	  rc=0; $(T) "$(KERNEL)" --verify-v2 b.raw --no-axioms --require-root "$$(sed -n 's/^a //p' "$(CURDIR)/roots.txt")" || rc=$$?; test "$$rc" = 74
	cd "$(D)"; cat $(addsuffix .raw,$(IDS)) > pinned; \
	  $(T) ./bankrom < pinned > bank.v; sha256sum -c "$(O)/rtl.sha256"; \
	  head -c -1 pinned > short; { cat pinned; echo; } > long; \
	  cat b.raw a.raw $(addsuffix .raw,budget profile rank stream timing cover) > reordered; \
	  { printf 'X'; tail -c +2 pinned; } > changed; \
	  for f in short long reordered changed /dev/null; do \
	    rc=0; $(T) ./bankrom < "$$f" > rejected || rc=$$?; test "$$rc" = 65; test ! -s rejected; done
	@echo BANK_INPUTS_PASS

native: inputs
	cd "$(D)"; for id in $(IDS); do \
	  cat "$$id.header" "$$id.omzk" | $(T) "$(P)/stream"; \
	  cat C.mem D.mem "$$id.header" "$$id.omzk" | $(T) "$(P)/stmachine"; \
	done > machine.log; cmp "$(O)/machine.log" machine.log; \
	  { printf M; cat machine.log; } > native.in; sed 's/191464/191465/' native.in > bad.in; \
	  rc=0; $(T) ./bankfacts < bad.in > rejected || rc=$$?; test "$$rc" = 76; test ! -s rejected; \
	  { $(T) ./bankfacts < native.in; cat "$(CURDIR)/Gate.evp"; } > Bank.evp; cmp "$(O)/Bank.evp" Bank.evp
	@echo BANK_NATIVE_PASS

# The SAT inputs are the emitted wrapper plus independent nondeterministic
# responders. Never include the responders in synthesis or simulation.
formal: inputs
	cp abstract.v oracle.vh "$(D)/"
	cd "$(D)"; { cat abstract.v; sed '/^endmodule/,$$d' bank.v; cat oracle.vh; echo endmodule; } > oracle.v; \
	  $(T) yosys -ql sat.log -p 'read_verilog -formal -sv oracle.v; prep -top om_bank -flatten; memory_map; opt; sat -verify -prove-asserts -seq 3 -timeout 60'; \
	  grep -F 'SAT proof finished - no model found: SUCCESS!' sat.log
	cd "$(D)"; sed 's/last || data>7/last || data>8/' oracle.v > selector.v; \
	  sed 's/if (\&equal_parts) begin index/if (equal_parts[0]) begin index/' oracle.v > weak.v; \
	  sed 's/if (index==47) begin remaining/if (index==46) begin remaining/' oracle.v > prefix.v; \
	  sed 's/if (last!=final_byte) fail(71);/if (last \&\& !final_byte) fail(71);/' oracle.v > unsealed.v; \
	  sed 's/if (core_ok \&\& core_rc==0/if (core_rc==0/' oracle.v > early.v; \
	  sed 's/if (reset) begin/if (reset \&\& !accepted) begin/' oracle.v > stale.v; \
	  for kind in selector weak prefix unsealed early stale; do \
	    if cmp -s oracle.v "$$kind.v"; then exit 2; fi; rc=0; \
	    $(T) yosys -ql "$$kind.sat" -p "read_verilog -formal -sv $$kind.v; prep -top om_bank -flatten; memory_map; opt; sat -verify -prove-asserts -seq 3 -timeout 60" > "$$kind.stdout" 2>&1 || rc=$$?; \
	    test "$$rc" = 1; grep -F 'model found: FAIL!' "$$kind.sat"; done
	@echo BANK_FORMAL_PASS mutants=6

oracle: formal
	cp tb_bank.v "$(D)/"
	cd "$(D)"; $(T) iverilog -g2012 -s tb_bank -o short.iv top.v digest.v bank.v tb_bank.v; \
	  $(T) vvp short.iv +short > short.log; \
	  grep -Fx 'BANK_SHORT_PASS invalid_selectors=504 malformed_slabs=2 resets=1' short.log
	if grep -wE 'sorry|admit|native_decide' Bank.lean; then exit 1; fi
	$(T) "$(LEAN)" -j1 -DwarningAsError=true Bank.lean > "$(D)/axioms.txt"
	cmp "$(D)/axioms.txt" observed/axioms.txt
	sed 's/b > 7/b > 8/;s/if n == 0 then terminal else false/if n == 1 then terminal else false/;s/if e.reset then \[\]/if e.reset then rev/;s/left == 0/left == 1/;s/191416 < 2\^19/191416 < 2^17/' Bank.lean > "$(D)/Broken.lean"
	rc=0; $(T) "$(LEAN)" -j1 "$(D)/Broken.lean" > "$(D)/bad-lean" 2>&1 || rc=$$?; \
	  test "$$rc" = 1; test "$$(grep -c 'error:' "$(D)/bad-lean")" = 5
	@echo BANK_ORACLE_PASS

proof: native oracle
	cd "$(D)"; $(T) "$(STORE)" author Bank.evp bank.raw "$(P)/base"; \
	  cmp bank.raw "$(O)/Bank.omev2"; \
	  $(T) "$(KERNEL)" --verify-v2 bank.raw --no-axioms --require-root $(ROOT_HASH); \
	  $(T) "$(ZINGA)" verify-proofs "$(KERNEL)" bank.raw $(ROOT_HASH)
	cd "$(D)"; sed '1s/Count.times 6 8/Count.times 6 7/' Bank.evp > byte.evp; \
	  sed '/^theorem Bank.noInner/,+1s/Switch.on Switch.off) Switch.off/Switch.on Switch.off) Switch.on/' Bank.evp > inner.evp; \
	  sed '/^theorem Bank.Ch0 /s/Count.plus 0 (Count.plus /Count.plus 1 (Count.plus /' Bank.evp > length.evp; \
	  for f in byte inner length; do \
	    if cmp -s Bank.evp "$$f.evp"; then exit 2; fi; \
	    $(T) "$(STORE)" author "$$f.evp" "$$f.bad" "$(P)/base"; \
	    rc=0; $(T) "$(KERNEL)" --verify-v2 "$$f.bad" --no-axioms || rc=$$?; test "$$rc" = 76; done
	@echo BANK_PROOF_PASS

# Fast check of the published evidence. The simulate target also requires
# every live run to match the archived row, including its exact cycle count.
audit: proof
	cd "$(D)"; { printf R; cat machine.log "$(O)/bank.log"; } > records; \
	  { $(T) ./bankfacts < records; cat "$(CURDIR)/Gate.evp"; } | cmp - Bank.evp; \
	  sed '/^BANK 12 /s/rc=62/rc=0/' records > swap; \
	  sed '/^BANK 7 /s/slot=7/slot=6/' records > slot; \
	  sed '/^BANK 6 /s/tx=395789/tx=395788/' records > under; \
	  sed '/^BANK 2 /s/inner=191464/inner=191463/' records > inner; \
	  sed '/^BANK 3 /s/steps=22757860/steps=22757861/' records > step; \
	  sed '/^BANK 4 /s/sha=6652/sha=6653/' records > sha; \
	  sed '/^BANK 5 /s/gl=119106/gl=119105/' records > field; \
	  sed '/^BANK 1 /s/depth=8/depth=7/' records > depth; \
	  sed '/^BANK 15 /s/inner=191463/inner=191464/' records > extra; \
	  for f in swap slot under inner step sha field depth extra; do \
	    rc=0; $(T) ./bankfacts < "$$f" > rejected || rc=$$?; test "$$rc" = 76; test ! -s rejected; done; \
	  head -c -1 records > partial; { cat records; echo; } > suffix; \
	  for f in partial suffix; do rc=0; $(T) ./bankfacts < "$$f" > rejected || rc=$$?; test "$$rc" = 65; test ! -s rejected; done
	@echo BANK_AUDIT_PASS

simulate: audit
	cd "$(D)"; timeout -k 10 280 verilator --binary --timing -O3 -j 1 -MAKEFLAGS OPT_FAST=-O3 \
	  --Mdir obj_bank --top-module tb_bank top.v digest.v bank.v tb_bank.v > build.log 2>&1; \
	  for k in {0..17}; do \
	    timeout -k 10 620 stdbuf -oL obj_bank/Vtb_bank "+test=$$k" > "run$$k.txt"; \
	    grep -Fx "BANK_CASE_PASS $$k" "run$$k.txt"; \
	    grep "^BANK $$k " "run$$k.txt" | cmp - <(grep "^BANK $$k " "$(O)/bank.log"); done; \
	  grep -Fx 'RESET tx=205430 inner=1097' run7.txt
	@echo BANK_SIM_PASS accepted=8 rejected=10

# Unconstrained pins. No pin file, programmer or device access.
route: proof
	cd "$(D)"; timeout -k 10 280 yosys -ql synth.log -p 'read_verilog -DECP5_OUTREG top.v digest.v bank.v; hierarchy -check -top om_bank; synth_ecp5 -top om_bank -noflatten; flatten; clean; select -assert-count 53 t:DP16KD; setparam -set REGMODE_A "OUTREG" -set REGMODE_B "OUTREG" t:DP16KD; check -assert; stat; write_json receipt.json'; \
	  timeout -k 10 1510 nextpnr-ecp5 --85k --speed 8 --package CABGA756 --seed 1 --placer-heap-timingweight 20 --freq 140 --json receipt.json --textcfg routed.config --report timing.json --lpf-allow-unconstrained >route.log 2>&1; \
	  grep 'frequency for clock' route.log | tail -1 | grep -F ' 140.51 MHz (PASS at 140.00 MHz)'; \
	  $(T) ecppack --compress routed.config dry.bit; sha256sum -c "$(O)/route.sha256"; \
	  $(T) ecpunpack dry.bit unpacked.config >unpack.log 2>&1; \
	  grep -Fx '.device LFE5U-85F' unpacked.config; grep -Fx '.comment Part: LFE5U-85F-8CABGA756' unpacked.config; \
	  test "$$(grep -c '^\.bram_init ' unpacked.config)" = 53; \
	  for port in A B; do test "$$(grep -c "REGMODE_$$port OUTREG" unpacked.config)" = 53; done; \
	  $(T) ecppack --compress unpacked.config repack.bit; cmp dry.bit repack.bit; \
	  head -c -1 dry.bit > truncated; rc=0; cmp -s truncated repack.bit || rc=$$?; test "$$rc" = 1
	@echo BANK_ROUTE_PASS
