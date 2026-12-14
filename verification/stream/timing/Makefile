# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Standalone experiment. The frozen parent simulator and pinned files stay intact.
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.NOTPARALLEL:
.DELETE_ON_ERROR:
ROOT := $(abspath ../../..)
MV ?= $(ROOT)/../omega-mv
EV ?= $(ROOT)/../omega-evidentia
AI ?= $(ROOT)/../omega-proof-ai
OUT ?= $(ROOT)/build/timing
D := $(abspath $(OUT))
P := $(D)/parent
OBS := $(CURDIR)/observed
OMC := $(MV)/seed/out/omc
INSPECTOR ?= $(HOME)/.local/bin/omega-inspector
LEAN ?= $(HOME)/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean
KERNEL ?= $(HOME)/.local/bin/evidentia_kernel_v2
STORE ?= $(HOME)/.local/bin/evidentia_store
ZINGA ?= $(HOME)/workspace/bazinga/bin/zinga
PROOF := f00e2c3aca5f1409b41956f1374f8c459521e05435ff44066b2deb98b6a71fb2
T := timeout -k 10 150
.PHONY: dry-run parent lower oracle route simulate compare proof verify

dry-run: verify route
	@echo SLOT_DRY_RUN_PASS device=LFE5U-85F-8 package=CABGA756 location_constraints=0 programmed=0

parent:
	sha256sum -c observed/parent.sha256
	$(MAKE) -C .. word MV="$(MV)" EV="$(EV)" AI="$(AI)" OUT="$(P)"

lower: parent
	sed -E -e '/^om2$$/r slots.om' -e '/^text (stage(0|5|[789]|1[0-4])|joinPart(6|8|18|20|22)) /d' "$(P)/stgen.om" > "$(D)/emit.om"
	{ sed '/^fn /,$$d' ../counts.om; sed '/^fn /,$$d' compare.om; \
	  sed -n '/^fn ct_speak /,$$p' ../counts.om | sed '/^fn main /,$$d;s/for k ulong 7/for k ulong 11/'; \
	  sed -n '/^fn cl_load /,$$p' compare.om; } > "$(D)/check.om"
	cd "$(D)"; for unit in emit check; do \
	  $(T) "$(INSPECTOR)" scan --strict "$$unit.om"; \
	  $(T) "$(OMC)" < "$$unit.om" > "$$unit"; chmod +x "$$unit"; done; \
	  sha256sum -c "$(OBS)/assembled.sha256"
	cd "$(D)"; ./emit S < parent/stream.oir | grep -Fx 'OSC1IR_STREAM 4534 6169 69'; \
	  ./emit C < parent/stream.oir > C.mem; ./emit D < parent/stream.oir > D.mem; \
	  cmp C.mem parent/C.mem; cmp D.mem parent/D.mem; \
	  ./emit V < parent/stream.oir > top.v; ./emit J < parent/stream.oir > join.v; \
	  sha256sum -c "$(OBS)/rtl.sha256"; \
	  for f in short changed; do for op in S C D V J; do \
	    rc=0; ./emit "$$op" < "parent/$$f.oir" > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	  done; done
	@echo SLOT_LOWER_PASS

oracle: lower
	cp tb_slots.v ../tb_stream.v ../tb_pair.v "$(D)/"
	cd "$(D)"; cp parent/*.{frame,direct,pair} .; \
	  $(T) iverilog -g2012 -s tb_slots -o slots.iv top.v tb_slots.v; \
	  $(T) vvp slots.iv | grep -Fx 'SLOT_ORACLE_PASS cases=148'; \
	  sed 's/one_read<=op==2/one_read<=op==10 || op==2/' top.v > early.v; \
	  sed 's/sel\[0\]}} \& a/sel[0]}} \& b/' top.v > stale.v; \
	  for f in early stale; do \
	    $(T) iverilog -g2012 -s tb_slots -o "$$f.iv" "$$f.v" tb_slots.v; \
	    rc=0; $(T) vvp "$$f.iv" > "$$f.err" 2>&1 || rc=$$?; test "$$rc" = 1; \
	  done; grep 'FATAL:.*dispatch op' early.err; grep 'FATAL:.*incorrect commit' stale.err
	cd "$(D)"; $(T) iverilog -g2012 -s tb_stream -o stream.iv top.v tb_stream.v; \
	  $(T) vvp stream.iv +quick | grep -F STREAM_SHORT_PASS; \
	  $(T) iverilog -g2012 -s tb_pair -o pair.iv top.v join.v tb_pair.v; \
	  $(T) vvp pair.iv +short | grep -F PAIR_SHORT_PASS
	$(T) "$(LEAN)" -j1 -DwarningAsError=true Timing.lean > "$(D)/axioms.txt"
	cmp "$(D)/axioms.txt" observed/axioms.txt
	sed 's/2 | 36 | 42 => 4$$/2 | 10 | 36 | 42 => 4/;s/0 < s ∧ s < 1048420/0 < s ∧ s < 1048421/;s/grouped n l s e b d i < 2\^40/grouped n l s e b d i < 2^39/;s/oldCycles \* 18/oldCycles * 19/' Timing.lean > "$(D)/Broken.lean"; \
	  rc=0; $(T) "$(LEAN)" -j1 "$(D)/Broken.lean" > "$(D)/broken.txt" || rc=$$?; test "$$rc" = 1; \
	  test "$$(grep -c 'error:' "$(D)/broken.txt")" = 5; \
	  test "$$(grep -c 'possible counterexample' "$(D)/broken.txt")" = 3; \
	  test "$$(grep -c 'proved that the proposition' "$(D)/broken.txt")" = 2
	@echo SLOT_ORACLE_VERIFIED

simulate: oracle
	cd "$(D)"; for k in direct pair; do \
	  v=stream; src=top.v; marks='^(CASE |STREAM_)'; \
	  if test "$$k" = pair; then v=pair; src="top.v join.v"; marks='^(PAIR |PAIR_)'; fi; \
	  timeout -k 10 240 verilator --binary --timing -O3 -j 1 -MAKEFLAGS OPT_FAST=-O3 \
	    --Mdir "obj_$$v" --top-module "tb_$$v" $$src "tb_$$v.v" > "$$v.build" 2>&1; \
	  timeout -k 10 3600 stdbuf -oL "obj_$$v/Vtb_$$v" > "$$v.full"; \
	  grep -E "$$marks" "$$v.full" > "$$k.log"; cmp "$$k.log" "$(OBS)/$$k.log"; \
	  tail -1 "$$k.log"; \
	done
	@echo SLOT_SIM_PASS

# The parent emits byte-identical ROMs. Preserve both ports' registered
# read latency in the device and check the unpacked mode on *every* EBR.
route: lower
	cd "$(D)"; for name in direct pair; do \
	  mkdir -p "$$name"; cp top.v join.v C.mem D.mem "$$name/"; \
	  (cd "$$name"; top=om_stream; src=top.v; mhz=160; actual=162.76; \
	   if test "$$name" = pair; then top=om_pair; src="top.v join.v"; mhz=130; actual=131.37; fi; \
	   timeout -k 10 280 yosys -ql synth.log -p "read_verilog -DECP5_OUTREG $$src; hierarchy -check -top $$top; synth_ecp5 -top $$top -noflatten; flatten; clean; select -assert-count 53 t:DP16KD; setparam -set REGMODE_A \"OUTREG\" -set REGMODE_B \"OUTREG\" t:DP16KD; check -assert; stat; write_json receipt.json"; \
	   timeout -k 10 1510 nextpnr-ecp5 --85k --speed 8 --package CABGA756 --seed 1 --placer-heap-timingweight 20 --freq "$$mhz" --json receipt.json --textcfg routed.config --report timing.json --lpf-allow-unconstrained >route.log 2>&1; \
	   grep 'frequency for clock' route.log | tail -1 | grep -F " $$actual MHz (PASS at $$mhz.00 MHz)"; \
	   $(T) ecppack --compress routed.config dry.bit; \
	   $(T) ecpunpack dry.bit unpacked.config >unpack.log 2>&1; \
	   grep -Fx '.device LFE5U-85F' unpacked.config; grep -Fx '.comment Part: LFE5U-85F-8CABGA756' unpacked.config; \
	   test "$$(grep -c '^\.bram_init ' unpacked.config)" = 53; \
	   for port in A B; do test "$$(grep -c "REGMODE_$$port OUTREG" unpacked.config)" = 53; done; \
	   $(T) ecppack --compress unpacked.config repack.bit; cmp dry.bit repack.bit; \
	   head -c -1 dry.bit >truncated; rc=0; cmp -s truncated repack.bit || rc=$$?; test "$$rc" = 1); \
	done; sha256sum -c "$(OBS)/route.sha256"
	@echo SLOT_ROUTE_PASS

# compare and proof consume the committed simulator logs. The full verify
# and dry-run targets force both Verilator replays first, including rejects.
compare: lower
	cd "$(D)"; for mode in D P; do \
	  if test "$$mode" = D; then k=direct; rates="16033 16276"; tag=d; else k=pair; rates="12347 13137"; tag=p; fi; \
	  { echo "$$mode $$rates"; cat "$(CURDIR)/../observed/$$k.log" "$(OBS)/$$k.log"; } > "$$k.in"; \
	  $(T) ./check < "$$k.in" > "$$k.txt"; cmp "$$k.txt" "$(OBS)/$$k.txt"; \
	  sed "1s/^$$mode/$$tag/" "$$k.in" | $(T) ./check > "$$k.evp"; \
	done; cat direct.evp pair.evp > Timing.evp; cmp Timing.evp "$(OBS)/Timing.evp"
	cd "$(D)"; sed 's/163299802/200034721/' direct.in > no_gain; \
	  sed '1,17b;s/steps=22758673/steps=22758672/' direct.in > stale_count; \
	  sed '1,19b;s/inner=191464/inner=191463/' pair.in > stale_frame; \
	  sed '1,19b;s/rc=93/rc=0/' pair.in > changed_failure; \
	  sed '1,19b;s/depth=8/depth=7/' pair.in > changed_depth; \
	  sed '1s/13137/10000/' pair.in > slow_clock; \
	  sed '1s/16276/100001/' direct.in > rate_over; \
	  sed '1s/16033/016033/' direct.in > leading_zero; \
	  head -c -1 direct.in > short; { cat pair.in; printf X; } > long; \
	  for f in no_gain stale_count stale_frame changed_failure changed_depth slow_clock; do \
	    rc=0; $(T) ./check < "$$f" > rejected || rc=$$?; test "$$rc" = 76; test ! -s rejected; \
	  done; \
	  for f in rate_over leading_zero short long; do \
	    rc=0; $(T) ./check < "$$f" > rejected || rc=$$?; test "$$rc" = 65; test ! -s rejected; \
	  done
	@echo SLOT_COMPARE_PASS accepted=7 rejected=25 controls=10

# Gate the two 11-place equations for each passing row on a pinned base.
proof: compare
	cd "$(D)"; $(T) "$(STORE)" author Timing.evp slots.raw parent/base; \
	  cmp slots.raw "$(OBS)/Timing.omev2"; $(T) "$(KERNEL)" --verify-v2 slots.raw --no-axioms --require-root $(PROOF); \
	  $(T) "$(ZINGA)" verify-proofs "$(KERNEL)" slots.raw $(PROOF)
	cd "$(D)"; sed '1s/Count.times 9 1/Count.times 8 1/' Timing.evp > digit.evp; \
	  sed '/Stream.pdSlot0 /s/Count.plus 0 (Count.plus /Count.plus 1 (Count.plus /' Timing.evp > carry.evp; \
	  for f in digit carry; do \
	    $(T) "$(STORE)" author "$$f.evp" "$$f.bad" parent/base; \
	    rc=0; $(T) "$(KERNEL)" --verify-v2 "$$f.bad" --no-axioms || rc=$$?; test "$$rc" = 76; \
	  done
	@echo SLOT_PROOF_PASS

# Replay the timing slab through the very design it measures. The host
# supplies the trusted header only after checking its independent root.
.PHONY: self
self: proof
	cp ../tb_replay.v "$(D)"
	cd "$(D)"; $(T) parent/broker/receipt prove --out slots.omzk < slots.raw; \
	  $(T) parent/broker/receipt verify --in slots.omzk < slots.raw; \
	  sha256sum -c "$(OBS)/pair.sha256"; \
	  $(T) parent/stframe < slots.raw > statement; cat statement slots.omzk > direct.frame; \
	  $(T) parent/stream < direct.frame; cat C.mem D.mem direct.frame | $(T) parent/stmachine > machine; \
	  { head -c 128 slots.raw; cat slots.raw slots.omzk; } > replay.pair
	cd "$(D)"; timeout -k 10 240 verilator --binary --timing -O3 -j 1 -MAKEFLAGS OPT_FAST=-O3 \
	  --Mdir obj_replay --top-module tb_replay top.v join.v tb_replay.v >replay.build 2>&1; \
	  timeout -k 10 1800 stdbuf -oL obj_replay/Vtb_replay > replay.full; \
	  grep '^MODEL ' replay.full | cut -d' ' -f2- | cmp - <(tail -1 machine); \
	  grep -E '^(MODEL |REPLAY |STREAM_REPLAY_)' replay.full > replay.log; \
	  cmp replay.log "$(OBS)/replay.log"; grep -Fx 'STREAM_REPLAY_PASS accepted=1 rejected=3' replay.log
	@echo SLOT_SELF_PASS

verify: simulate self
	@echo SLOT_VERIFY_PASS
