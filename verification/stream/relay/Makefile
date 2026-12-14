# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Seed, generate, check and route to files only. No device access.
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.NOTPARALLEL:
.DELETE_ON_ERROR:
.DEFAULT_GOAL := lower
export LC_ALL := C
ROOT := $(abspath ../../..)
MV ?= $(ROOT)/../omega-mv
EV ?= $(ROOT)/../omega-evidentia
AI ?= $(ROOT)/../omega-proof-ai
OUT ?= $(ROOT)/build/relay
D := $(abspath $(OUT))
P := $(D)/timing
G := $(P)/parent
OBS := $(CURDIR)/observed
OMC := $(MV)/seed/out/omc
ALT ?= $(HOME)/.local/bin/omc-6c562dd1
INSPECTOR ?= $(HOME)/.local/bin/omega-inspector
LEAN ?= $(HOME)/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean
KERNEL ?= $(HOME)/.local/bin/evidentia_kernel_v2
STORE ?= $(HOME)/.local/bin/evidentia_store
ZINGA ?= $(HOME)/workspace/bazinga/bin/zinga
AI_ROOT := ed841533db8ceba8c3d1239d3e15715ed9a20edb84f1ff12370cd6e204658de7
ALL := $(AI)/rung1/exp_rsi_004/queue/results/All.omev2
UNITS := relay brimage rwbound rwrate rwframe rwreceipt
T := timeout -k 10 180
IV := $(T) iverilog -g2012
RUN := $(T) vvp
pin = printf '%s  %s\n' '$(1)' '$(2)' | sha256sum --quiet -c -
.PHONY: parent assemble build lower packet theory oracle simulate verify route dry-run

parent:
	sha256sum -c observed/parent.sha256
	$(MAKE) -C ../timing lower MV="$(MV)" EV="$(EV)" AI="$(AI)" OUT="$(P)"

assemble: parent
	mkdir -p "$(D)"
	{ sed '/^fn /,$$d' "$(P)/emit.om"; cat wide-cap.om; sed '/^fn /,$$d' early.om; \
	  sed -n '/^fn /,$$p' "$(P)/emit.om" | sed '/^fn render to void/,$$d'; \
	  sed -n '/^fn /,$$p' early.om; \
	  sed -n '/^fn render to void/,$$p' "$(P)/emit.om" | sed -f assemble.sed; } > "$(D)/relay.om"
	cp image.om "$(D)/brimage.om"
	{ sed '/^fn /,$$d' ../counts.om; sed '/^fn /,$$d' ../timing/compare.om; \
	  cat wide-cap.om; sed '/^fn /,$$d' bounds.om; \
	  sed -n '/^fn ct_speak /,$$p' ../counts.om | sed '/^fn main /,$$d;s/for k ulong 7/for k ulong 11/'; \
	  sed -n '/^fn cl_load /,/^fn cl_row /p;/^fn cl_uint /,/^fn cl_limits /p' ../timing/compare.om | \
	    sed '/^fn cl_row /d;/^fn cl_limits /d'; sed -n '/^fn /,$$p' bounds.om; } > "$(D)/rwbound.om"
	{ sed '/^fn /,$$d' ../counts.om; sed '/^fn /,$$d' ../timing/compare.om; \
	  cat wide-cap.om; sed '/^fn /,$$d' clock.om; \
	  sed -n '/^fn ct_speak /,$$p' ../counts.om | sed '/^fn main /,$$d;s/for k ulong 7/for k ulong 11/'; \
	  sed -n '/^fn cl_load /,/^fn cl_row /p;/^fn cl_uint /,/^fn cl_limits /p' ../timing/compare.om | \
	    sed '/^fn cl_row /d;/^fn cl_limits /d'; sed -n '/^fn /,$$p' clock.om; } > "$(D)/rwrate.om"
	$(call pin,1c5740360c623853d6436cc5df16329038c1de40941bd0d668bf76245c70a232,$(G)/broker/receipt.om)
	$(call pin,aa0ca7e8651821e8ac4205c95b2fc73c39231224aa58aa41330088ef5e80ab07,$(G)/stframe.om)
	sed -e '/^om2$$/r wide-cap.om' -e '/^fn br_digest /,/^fn br_bind /s/1048576/RELAY_CAP/g' \
	  "$(G)/broker/receipt.om" > "$(D)/rwreceipt.om"
	sed -e '/^om2$$/r wide-cap.om' -e 's/^global sh_dat uchar 1048576$$/global sh_dat uchar 8388608/' \
	  -e '/^fn readDigest /,/^fn expandStatement /s/1048576/RELAY_CAP/g' "$(G)/stframe.om" > "$(D)/rwframe.om"
	cd "$(D)"; sha256sum --quiet -c "$(OBS)/assembled.sha256"

build: assemble
	$(call pin,6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173,$(OMC))
	$(call pin,34d611ca0415eab1728d3234911d90e74af17ba9ab0c581d559f48274d7ca6d3,$(ALT))
	cd "$(D)"; for unit in $(UNITS); do \
	  $(T) "$(INSPECTOR)" scan --strict "$$unit.om"; \
	  $(T) "$(OMC)" < "$$unit.om" > "$$unit"; $(T) "$(ALT)" < "$$unit.om" > "$$unit.old"; \
	  chmod 700 "$$unit" "$$unit.old"; done; sha256sum --quiet -c "$(OBS)/linux.sha256"

lower: build
	cd "$(D)"; for emit in ./relay ./relay.old; do \
	  "$$emit" S < "$(G)/stream.oir" | grep -Fx 'OSC1IR_STREAM 4534 6169 69'; \
	  "$$emit" C < "$(G)/stream.oir" > C.mem; "$$emit" D < "$(G)/stream.oir" > D.mem; \
	  cmp C.mem "$(P)/C.mem"; cmp D.mem "$(P)/D.mem"; \
	  "$$emit" V < "$(G)/stream.oir" > top.v; "$$emit" J < "$(G)/stream.oir" > join.v; \
	  "$$emit" W < "$(G)/stream.oir" > wide.v; \
	  for col in a00 b01 c02 d03 e04 f05 g06 h07 i08 j09 k10 l11 m12 n13 o14 p15 q16 r17 s18 t19 u20 v21 w22 x23; do \
	    "$$emit" "$${col%??}" < "$(G)/stream.oir" > "Q$${col#?}.mem"; done; \
	  sha256sum --quiet -c "$(OBS)/rtl.sha256"; \
	  for file in short changed; do for mode in S C D V J W a x; do \
	    rc=0; "$$emit" "$$mode" < "$(G)/$$file.oir" > refuse || rc=$$?; test "$$rc" = 65; test ! -s refuse; \
	  done; done; rc=0; "$$emit" y < "$(G)/stream.oir" > refuse || rc=$$?; test "$$rc" = 64; test ! -s refuse; \
	done
	@echo RELAY_LOWER_PASS

theory:
	mkdir -p "$(D)"
	"$(LEAN)" --version | grep 'version 4.36.0'
	$(T) "$(LEAN)" -j1 -DwarningAsError=true Relay.lean > "$(D)/axioms.txt"
	cmp "$(D)/axioms.txt" observed/axioms.txt
	cat Relay.lean False.lean.in > "$(D)/Broken.lean"
	rc=0; $(T) "$(LEAN)" -j1 "$(D)/Broken.lean" > "$(D)/false.txt" || rc=$$?; test "$$rc" = 1; \
	  test "$$(grep -c 'error:' "$(D)/false.txt")" = 14; \
	  test "$$(grep -c 'proved that the proposition' "$(D)/false.txt")" = 14
	@echo RELAY_THEORY_PASS

# Strict nonempty input shorter than 8 MiB including the 28-byte tag.
# The kernel supplies the trusted header. A hash match does not type-check
# arbitrary declarations or confer trust on an unsigned host input.
packet: lower
	$(call pin,c5b21ad86b388f720c7a1b95834fd63763f51b94973138da3830f30d1ce8b36c,$(ALL))
	cp "$(ALL)" "$(D)/All.omev2"
	cd "$(D)"; $(T) "$(KERNEL)" --verify-v2 All.omev2 --no-axioms --require-root $(AI_ROOT); \
	  $(T) "$(ZINGA)" verify-proofs "$(KERNEL)" All.omev2 $(AI_ROOT)
	cd "$(D)"; head -c 8388580 /dev/zero > too_big; head -c 8388579 too_big > largest; \
	  head -c -1 All.omev2 > short.raw; head -c -1 "$(OBS)/all.omzk" > short.omzk; \
	  for tag in '' .old; do \
	    frame="./rwframe$$tag"; proof="./rwreceipt$$tag"; \
	    for input in /dev/null too_big; do \
	      rc=0; $(T) "$$frame" < "$$input" > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	      rc=0; $(T) "$$proof" prove --out invalid.omzk < "$$input" > reject || rc=$$?; \
	      test "$$rc" = 65; test ! -e invalid.omzk; \
	    done; \
	    $(T) "$$frame" < largest > "last$$tag"; test "$$(wc -c <"last$$tag")" = 48; cmp last "last$$tag"; \
	    $(T) "$$frame" < All.omev2 > statement; \
	    $(T) "$$proof" prove --out all.omzk < All.omev2; cmp all.omzk "$(OBS)/all.omzk"; \
	    $(T) "$$proof" verify --in all.omzk < All.omev2; \
	    rc=0; $(T) "$$proof" verify --in all.omzk < short.raw > reject || rc=$$?; test "$$rc" = 62; \
	    rc=0; $(T) "$$proof" verify --in short.omzk < All.omev2 > reject || rc=$$?; test "$$rc" = 60; \
	    { head -c 128 All.omev2; cat All.omev2 all.omzk; } > replay.pair; \
	    cat statement all.omzk > direct.frame; sha256sum --quiet -c "$(OBS)/packet.sha256"; \
	    slab=$$(wc -c < All.omev2); total=$$(wc -c < replay.pair); \
	    for mode in D P; do \
	      echo "$$mode $$slab $$total" | $(T) "./rwbound$$tag" > "cap.$$mode"; cmp "cap.$$mode" "$(OBS)/cap.$$mode"; \
	      rc=0; echo "$$mode $$slab $$slab" | $(T) "./rwbound$$tag" > reject || rc=$$?; test "$$rc" = 76; test ! -s reject; \
	      rc=0; echo "$$mode $$slab $$total " | $(T) "./rwbound$$tag" > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	    done; \
	  done
	cd "$(D)"; rc=0; $(T) "$(G)/stframe" < All.omev2 > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	  $(T) "$(G)/stream" < direct.frame; cat C.mem D.mem direct.frame | $(T) "$(G)/stmachine" > machine; \
	  tail -1 machine | grep -Fx '0 22759683 191464 6652 119126 8'
	@echo RELAY_PACKET_PASS

# Differential tests against the pinned parent. The short ROM override
# tests use its direct word interface. Separate checks cover every column
# and the complete simulation uses the column memories.
oracle: packet theory
	cp tb_*.v ../tb_{stream,pair,replay}.v ../timing/tb_slots.v "$(D)"
	cd "$(D)"; cp "$(G)"/*.{frame,direct,pair} .; sha256sum --quiet -c "$(OBS)/packet.sha256"; \
	  sed -n '/^module om_stream(/,$$p' "$(P)/top.v" | sed 's/^module om_stream(/module original(/' > reference.v; \
	  sed 's/om_digest/base_digest/g;s/om_pair/base_pair/g' "$(P)/join.v" > baseline.v; \
	  sed 's/om_digest/narrow_digest/g;s/om_pair/narrow_pair/g' join.v > narrow.v; \
	  $(IV) -s tb_slots -o slots.iv top.v tb_slots.v; $(RUN) slots.iv | grep -Fx 'SLOT_ORACLE_PASS cases=148'; \
	  $(IV) -s tb_relay -o differential.iv top.v reference.v tb_relay.v; \
	  $(RUN) differential.iv | grep -Fx 'RELAY_PASS runs=43 reads=5 blocks=102 digest_bytes=1730 field_issues=24'
	cd "$(D)"; $(IV) -DRELAY_ROM -s tb_columns -o columns.iv top.v tb_columns.v; \
	  $(RUN) columns.iv | grep -Fx 'COLUMN_PASS reads=8192'; \
	  mkdir -p broken; cp *.mem broken/; (cd broken; cp Q01.mem Q00.mem; \
	    rc=0; $(RUN) ../columns.iv > error 2>&1 || rc=$$?; test "$$rc" = 1; grep -F 'column mismatch at 4144' error)
	cd "$(D)"; $(IV) -DRELAY_ROM -s tb_limits -o limits.iv top.v wide.v narrow.v tb_limits.v; \
	  $(RUN) limits.iv | grep -Fx 'LIMITS_PASS inputs=20 standard=3 wide=11'; \
	  $(IV) -DRELAY_ROM -s tb_join -o joint.iv top.v join.v baseline.v tb_join.v; \
	  $(RUN) joint.iv | grep -E '^JOIN_PASS runs=9 .* prefix=48$$'; \
	  $(IV) -DRELAY_ROM -s tb_stream -o stream.iv top.v tb_stream.v; \
	  $(RUN) stream.iv +quick | grep -F STREAM_SHORT_PASS; \
	  $(IV) -DRELAY_ROM -s tb_pair -o pair.iv top.v join.v tb_pair.v; \
	  $(RUN) pair.iv +short | grep -F PAIR_SHORT_PASS
	$(MAKE) --no-print-directory mutants OUT="$(D)"
	@echo RELAY_ORACLE_PASS

.PHONY: mutants
mutants:
	cd "$(D)"; sed 's/issue_gl = (phase\[EXEC\])/issue_gl = (phase[CALC1])/' top.v > edge.v; \
	  sed 's/gl_op,a,b,gl_done/gl_op,a,a,gl_done/' top.v > operand.v; \
	  sed "s/phase <= 47'd1 << (FETCH2);/phase <= (47'd1 << FETCH2) | 1;/" top.v > phase.v; \
	  sed 's/loaded<=rdata;/loaded<=wdata;/' top.v > stale.v; \
	  sed 's/absorb<=phase\[H_GAP\];/absorb<=phase[H_READ];/' top.v > drift.v; \
	  sed 's/select_digest<=phase\[H_TAKE\]/select_digest<=phase[H_LOAD]/' top.v > skip.v; \
	  sed "s/start_block<=phase\[H_BYTE\] \&\& hpos\[5:0\]==63;/start_block<=phase[H_START];/" top.v > late.v; \
	  for f in edge operand phase stale drift skip late; do \
	    $(IV) -s tb_relay -o "$$f.iv" "$$f.v" reference.v tb_relay.v; \
	    rc=0; $(RUN) "$$f.iv" > "$$f.err" 2>&1 || rc=$$?; test "$$rc" = 1; grep '^FATAL: tb_relay.v:' "$$f.err"; done
	cd "$(D)"; sed 's/pos!=63/pos!=62/' join.v > boundary.v; \
	  sed 's/resume_state==READ/resume_state==GO/' join.v > wait.v; \
	  sed 's/else if (pay_issue) bytes_left/else if (body_take) bytes_left/' join.v > issue.v; \
	  sed 's/bytes_left==1/bytes_left==2/g' join.v > left.v; \
	  sed 's/hash_equal<=\&match_hash/hash_equal<=~\&match_hash/' join.v > reduction.v; \
	  sed 's/statement\[383:8\]/statement[383:7]/' join.v > shift.v; \
	  for f in boundary wait issue left reduction shift; do \
	    $(IV) -DRELAY_ROM -s tb_join -o "$$f.iv" top.v "$$f.v" baseline.v tb_join.v; \
	    rc=0; $(RUN) "$$f.iv" > "$$f.err" 2>&1 || rc=$$?; test "$$rc" = 1; grep '^FATAL: tb_join.v:' "$$f.err"; done
	cd "$(D)"; sed 's/bytes_left<=size\[22:0\]/bytes_left<=size[19:0]/' wide.v > clip.v; \
	  sed 's/size\[39:23\]==0/1/' wide.v > wrap.v; \
	  sed 's/size\[22:0\]</size[22:0]<=/' wide.v > equal.v; \
	  for f in clip wrap equal; do \
	    $(IV) -DRELAY_ROM -s tb_limits -o "$$f.iv" top.v "$$f.v" narrow.v tb_limits.v; \
	    rc=0; $(RUN) "$$f.iv" > "$$f.err" 2>&1 || rc=$$?; test "$$rc" = 1; grep -E 'FATAL:.*wide (admission|rejection)' "$$f.err"; done
	@echo RELAY_MUTANTS_PASS

# The short Icarus cases above are not substitutes for these full frames.
simulate: oracle
	cd "$(D)"; sed 's/2097151/9437183/;s/1048420/8388452/' tb_replay.v > tb_wide.v; \
	  for kind in direct pair wide; do \
	    case "$$kind" in \
	      direct) top=tb_stream; files='top.v tb_stream.v'; marks='^(CASE |STREAM_)'; log="$(CURDIR)/../timing/observed/direct.log" ;; \
	      pair) top=tb_pair; files='top.v join.v tb_pair.v'; marks='^(PAIR |PAIR_)'; log="$(CURDIR)/../timing/observed/pair.log" ;; \
	      wide) top=tb_replay; files='top.v wide.v tb_wide.v'; marks='^(MODEL |REPLAY |STREAM_REPLAY_)'; log="$(OBS)/wide.log" ;; \
	    esac; \
	    timeout -k 10 420 verilator -DRELAY_ROM --binary --timing -O3 -j 1 -MAKEFLAGS OPT_FAST=-O3 \
	      --Mdir "obj_$$kind" --top-module "$$top" $$files > "$$kind.build" 2>&1; \
	    timeout -k 10 6800 stdbuf -oL "obj_$$kind/V$$top" > "$$kind.full"; \
	    grep -E "$$marks" "$$kind.full" > "$$kind.log"; cmp "$$kind.log" "$$log"; \
	  done; grep '^MODEL ' wide.log | cut -d' ' -f2- | cmp - <(tail -1 machine)
	@echo RELAY_SIM_PASS direct=15 pair=17 wide=4

# Compare the tool's final post-route line, exit status AND exact artifacts.
# A reproduced timing miss remains a miss. 'require-200' is the strict test.
.PHONY: require-200 images
route: lower
	cd "$(D)"; while read -r -u 3 mode seed weight mhz verdict status; do \
	  case "$$mode" in \
	    direct) top=om_stream; src=top.v ;; \
	    pair) top=om_pair; src='top.v join.v' ;; \
	    wide) top=om_pair; src='top.v wide.v' ;; \
	    *) exit 65 ;; \
	  esac; \
	  mkdir -p "$$mode"; cp top.v join.v wide.v *.mem "$$mode/"; \
	  (cd "$$mode"; sha256sum --quiet -c "$(OBS)/rtl.sha256"; \
	   timeout -k 10 360 yosys -ql synth.log -p "read_verilog -DECP5_OUTREG -DRELAY_ROM $$src; hierarchy -check -top $$top; proc -norom; synth_ecp5 -top $$top -noflatten; flatten; clean; select -assert-count 55 t:DP16KD; setparam -set REGMODE_A \"OUTREG\" -set REGMODE_B \"OUTREG\" t:DP16KD; check -assert; stat; write_json receipt.json"; \
	   rc=0; timeout -k 10 1510 nextpnr-ecp5 --85k --speed 8 --package CABGA756 --seed "$$seed" \
	     --placer-heap-timingweight "$$weight" --freq 200 --json receipt.json --textcfg routed.config --report timing.json \
	     --lpf-allow-unconstrained > route.log 2>&1 || rc=$$?; \
	   test "$$rc" = "$$status"; test -s timing.json; grep -Fq 'Program finished normally.' route.log; \
	   grep 'frequency for clock' route.log | tail -1 | grep -F " $$mhz MHz ($$verdict at 200.00 MHz)"; \
	   if test "$$verdict" = FAIL; then \
	     test "$$rc" = 1; test "$$(grep -c '^ERROR:' route.log)" = 1; grep -q '^ERROR: Max frequency for clock' route.log; \
	   else test "$$verdict" = PASS; test "$$rc" = 0; fi; \
	   grep 'frequency for clock' route.log | tail -1 | sed -E 's/^.*: ([0-9]+)\.([0-9]{2}) MHz .*/\1\2/' > rate; \
	   $(T) ecppack --compress routed.config dry.bit; \
	   $(T) ecpunpack dry.bit unpacked.config > unpack.log 2>&1; \
	   grep -Fx '.device LFE5U-85F' unpacked.config; grep -Fx '.comment Part: LFE5U-85F-8CABGA756' unpacked.config; \
	   for f in routed unpacked; do \
	     for p in A B; do test "$$(grep -c "REGMODE_$$p OUTREG" "$$f.config")" = 55; done; \
	     sed -n '/^\.bram_init /,/^$$/p' "$$f.config" > "$$f.txt"; \
	     test "$$(grep -c '^\.bram_init ' "$$f.txt")" = 55; \
	   done; cmp routed.txt unpacked.txt; \
	   $(T) ecppack --compress unpacked.config repack.bit; cmp dry.bit repack.bit; \
	   head -c -1 dry.bit > truncated; rc=0; cmp -s truncated repack.bit || rc=$$?; test "$$rc" = 1; \
	   cat C.mem D.mem unpacked.txt > image; \
	   for exe in ../brimage ../brimage.old; do $(T) "$$exe" < image > image.log; cmp image.log "$(OBS)/image.log"; done; \
	   sha256sum --quiet -c "$(OBS)/$$mode.sha256"); \
	done 3< "$(OBS)/placement"; \
	paste -d ' ' direct/rate pair/rate wide/rate > rates; cmp rates "$(OBS)/rates"
	$(MAKE) --no-print-directory images OUT="$(D)"
	@echo RELAY_ROUTE_REPRODUCED

images:
	cd "$(D)/direct"; sed '1s/^1/2/' image > code_bit; sed '8193s/^0/1/' image > data_bit; \
	  sed '1s/^1/5/' image > padding; sed '16385s/ 3$$/ 4/' image > id; \
	  sed '16386s/^000/001/' image > cell; sed '16386s/^000/100/' image > high; \
	  sed '/^\.bram_init 35$$/{n;s/^019/018/;}' image > opcode; \
	  sed '$$d' image > short; { cat image; printf X; } > long; \
	  for exe in ../brimage ../brimage.old; do \
	    for f in code_bit data_bit cell opcode padding id high short long; do \
	      want=65; case "$$f" in code_bit|data_bit|cell|opcode) want=76 ;; esac; \
	      rc=0; $(T) "$$exe" < "$$f" > reject || rc=$$?; test ! -s reject; test "$$rc" = "$$want"; \
	    done; \
	  done
	@echo RELAY_IMAGES_PASS

require-200: route
	cd "$(D)"; for k in direct pair wide; do grep 'frequency for clock' "$$k/route.log" | tail -1 | grep -F '(PASS at 200.00 MHz)'; done

# Regenerate the integer timing report from the exact reference logs.
# 'verify' also runs all real frames. 'route' binds the rates independently.
.PHONY: report proof
report: packet
	cd "$(D)"; cat "$(OBS)/rates" "$(OBS)/wide.log" > body; \
	  for exe in ./rwrate ./rwrate.old; do \
	    for mode in T P; do \
	      { printf '%s ' "$$mode"; cat body; } | $(T) "$$exe" > "clock.$$mode"; \
	      cmp "clock.$$mode" "$(OBS)/clock.$$mode"; \
	    done; \
	    { printf 'T '; cat body; } > original; \
	    sed '1s/T /X /' original > unknown; \
	    sed '1s/20938/020938/' original > extra; \
	    sed '1s/20938/19999/' original > slow; \
	    sed '1s/15758/13136/' original > slower; \
	    sed '1s/15818/9999/' original > invalid; \
	    sed 's/rc=93/rc=0/' original > bypass; \
	    sed 's/tx=7572356/tx=7572355/' original > short; \
	    sed 's/cycles=716 /cycles=715 /' original > altered; \
	    sed -E 's/rc=0 cycles=[0-9]+/rc=0 cycles=89278027/' original > earlier; \
	    sed -E 's/rc=0 cycles=[0-9]+/rc=0 cycles=400000000/' original > budget; \
	    sed '$$d' original > truncated; { cat original; printf X; } > trailing; \
	    for f in unknown extra slow slower invalid bypass short altered earlier budget truncated trailing; do \
	      want=76; case "$$f" in unknown) want=64 ;; extra|invalid|truncated|trailing) want=65 ;; esac; \
	      rc=0; $(T) "$$exe" < "$$f" > rejected || rc=$$?; test "$$rc" = "$$want"; test ! -s rejected; \
	    done; \
	  done; cat cap.P clock.P > Relay.evp; cmp Relay.evp "$(OBS)/Relay.evp"
	@echo RELAY_REPORT_PASS

PROOF := 52a74cca4c7eab9dc6fc80abbac74b4e109df12e86a1cdf786c6d2b3360ad300
proof: report
	cd "$(D)"; $(T) "$(STORE)" author Relay.evp Relay.omev2 "$(G)/base"; \
	  cmp Relay.omev2 "$(OBS)/Relay.omev2"; \
	  $(T) "$(KERNEL)" --verify-v2 Relay.omev2 --no-axioms --require-root $(PROOF); \
	  $(T) "$(ZINGA)" verify-proofs "$(KERNEL)" Relay.omev2 $(PROOF); \
	  for f in stand0 directGoal0 wStrict0; do \
	    sed "/^theorem Stream.$$f /s/Count.plus 0 (Count.plus /Count.plus 1 (Count.plus /" Relay.evp > "$$f.evp"; \
	    $(T) "$(STORE)" author "$$f.evp" "$$f.bad" "$(G)/base"; \
	    rc=0; $(T) "$(KERNEL)" --verify-v2 "$$f.bad" --no-axioms || rc=$$?; test "$$rc" = 76; \
	  done
	@echo RELAY_PROOF_PASS

verify: simulate proof
	@echo RELAY_VERIFY_PASS

dry-run: verify route
	@echo RELAY_DRY_RUN_REPRODUCED

# Copy the assembled sources and one extracted bank image from a verified
# Linux output directory. No FPGA tools or administrator access on the Mac.
MAC ?= $(HOME)/.local/bin/omc
.PHONY: mac
mac:
	printf '%s  %s\n' 31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72 "$(MAC)" | shasum -a 256 --quiet -c -
	cd "$(D)"; shasum -a 256 --quiet -c "$(OBS)/assembled.sha256"; \
	  for unit in $(UNITS); do \
	    $(T) "$(INSPECTOR)" scan --strict "$$unit.om"; \
	    { printf 'target a64macos\n'; cat "$$unit.om"; } | $(T) "$(MAC)" > "$$unit.mac"; \
	    chmod 700 "$$unit.mac"; codesign --force --sign - "$$unit.mac"; codesign --verify --strict "$$unit.mac"; \
	  done; shasum -a 256 --quiet -c "$(OBS)/macos.sha256"
	cd "$(D)"; ./relay.mac S < stream.oir | grep -Fx 'OSC1IR_STREAM 4534 6169 69'; \
	  ./relay.mac V < stream.oir > top.v; ./relay.mac J < stream.oir > join.v; ./relay.mac W < stream.oir > wide.v; \
	  ./relay.mac C < stream.oir > C.mem; ./relay.mac D < stream.oir > D.mem; \
	  for col in a00 b01 c02 d03 e04 f05 g06 h07 i08 j09 k10 l11 m12 n13 o14 p15 q16 r17 s18 t19 u20 v21 w22 x23; do \
	    ./relay.mac "$${col%??}" < stream.oir > "Q$${col#?}.mem"; done; \
	  shasum -a256 --quiet -c "$(OBS)/rtl.sha256"; \
	  rc=0; head -c 384 stream.oir | ./relay.mac W > refuse || rc=$$?; test "$$rc" = 65; test ! -s refuse; \
	  cat C.mem D.mem unpacked.txt > input; $(T) ./brimage.mac < input | cmp - "$(OBS)/image.log"; \
	  sed '1s/^1/2/' input > mutant; rc=0; ./brimage.mac < mutant > refuse || rc=$$?; test "$$rc" = 76; test ! -s refuse
	cp "$(ALL)" "$(D)/All.omev2"
	cd "$(D)"; $(T) ./rwframe.mac < All.omev2 > statement; \
	  rc=0; ./rwframe.mac < /dev/null > reject || rc=$$?; test "$$rc" = 65; test ! -s reject; \
	  $(T) ./rwreceipt.mac prove --out all.omzk < All.omev2; $(T) ./rwreceipt.mac verify --in all.omzk < All.omev2; \
	  cat statement all.omzk > direct.frame; { head -c 128 All.omev2; cat All.omev2 all.omzk; } > replay.pair; \
	  shasum -a256 --quiet -c "$(OBS)/packet.sha256"; \
	  rc=0; head -c 7380811 All.omev2 | $(T) ./rwreceipt.mac verify --in all.omzk > reject || rc=$$?; test "$$rc" = 62; \
	  slab=$$(wc -c < All.omev2 | tr -d ' '); total=$$(wc -c < replay.pair | tr -d ' '); \
	  for m in D P; do \
	    echo "$$m $$slab $$total" | ./rwbound.mac | cmp - "$(OBS)/cap.$$m"; \
	    rc=0; echo "$$m $$slab $$slab" | ./rwbound.mac > reject || rc=$$?; test "$$rc" = 76; test ! -s reject; \
	  done
	cd "$(D)"; for m in T P; do \
	  { printf '%s ' "$$m"; cat "$(OBS)/rates" "$(OBS)/wide.log"; } | ./rwrate.mac | cmp - "$(OBS)/clock.$$m"; \
	  rc=0; { printf '%s ' "$$m"; cat "$(OBS)/rates"; sed '$$d' "$(OBS)/wide.log"; } | ./rwrate.mac > reject || rc=$$?; \
	  test "$$rc" = 65; test ! -s reject; \
	done
	@echo RELAY_MAC_PASS
