# Preregistered Turing Measurement Profile `P` — GB10 SM121 Schedule Discovery (`OMDRV01`)

**Profile ID:** `OMDRV01-GB10-TURING-P1`  
**Preregistration Timestamp:** `2026-12-10T01:43:00Z` (committed BEFORE any candidate auto-tuning or sealed evaluation)  
**Author:** M. Drake Stapleton (`architect` lane, `omega-drv`)  
**Protocol Reference:** `omega-turing-swarm` (`turing_score.om`, integer micro-bits `1 bit = 1,000,000 ub`, Q16 Krichevsky–Trofimov add-1/2 smoothing; Stapleton, *"Computing Machinery and Understanding: From the Imitation Game to the Turing"*, DOI `10.5281/zenodo.23437498`).  
**Live GPU Execution Scope:** `verdict=NOT_RUN` (preregistration specification document only; live GB10 runs recorded in `receipts/gb10_campaigns_*.txt`).

---

## 1. Measurement Task & Outcome Definition

Each observation $x_t \in \{0, 1\}$ evaluates an SM121 Blackwell GB10 kernel schedule tuple
$$s_t = (\text{sms}, \text{warps\_per\_sm}, \text{regs\_per\_thread}, \text{smem\_kb}, \text{k\_tile}, \text{stages}, \text{sparse\_24})$$
executed under `OMDRV01` Aegis verification (`XID_DELTA=0`):
- $x_t = 1$: **High-Efficiency Roofline Regime** — passes all 8 Aegis invariants (`INV-1..8`, zero register spill, `regs * 32 * warps_per_sm <= 65536`, `smem <= 101376 B`) AND achieves $\ge 70\%$ of SM121 compute/L2 roofline efficiency on live GB10 silicon (or verified SM121 occupancy/pipe model).
- $x_t = 0$: **Spill / Stall / Underutilized Regime** — fails Aegis occupancy/register/SMEM bounds or achieves $< 70\%$ roofline efficiency.

---

## 2. Preregistered Baseline `B` & `baseline_sensitivity`

- **Primary Baseline `B`:** Empirical discovery-rate Bernoulli predictor $p_B(x=1)$ quantized to Q16 with Krichevsky–Trofimov add-1/2 smoothing fit strictly on the $B_q$ discovery queries, with complexity charge $L(B \mid G) = 0$ bits relative to $G$.
- **Alternative Baselines (`baseline_sensitivity`):**
  1. `B_uniform`: Uniform fair-coin predictor $p = 1/2$ (`q = 32768`, $L(B_{\text{uniform}} \mid G) = 0$ bits, reported automatically by `turing_score score` as `T_vs_uniform`).
  2. `B_naive_max_sm`: Trivial heuristic predicting $x=1$ iff `sms == 48` ($L = 4$ bits).
  3. `B_memorizer` (Lemma 2 Negative Control): Stores discovery outcomes explicitly ($L(M_{\text{mem}} \mid G) > L(B \mid G)$) and defaults to $B$ on unseen $D$; MUST yield $\mathcal{T}_{\text{ideal}} \le 0$.

---

## 3. Declared Shared Background `G`

Every fixed artifact available to both baseline and candidate decoders:
1. Pinned seeded OM-2 compiler `omc` (`28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072` on Spark; MacBook Mach-O `~/.local/bin/omc`).
2. Pure OM-2 Turing scorer `omega-harness/skills/omega-turing-swarm/turing_score.om` (`7/7 self-test` verified).
3. Hardware tables `tables/chips.tsv` (GB10 `sm121`: 48 SMs, 384 max warps, 65,536 32-bit regs/SM, 101,376 B SMEM/SM, 24,576 KiB L2) and `tables/devices.tsv` (`gb20b-vfio`).
4. `OMDRV01` contract schema (`src/omdrv_schema.om`, `src/omdrv_aegis_check.om`).
5. **Anti-gaming rule (Sec. 5.7):** Any undeclared lookup table, external oracle, or post-hoc threshold tuning invalidates the score.

---

## 4. Prefix-Free Rule Description-Length Grammar `L(M | G)`

Every candidate rule $M$ is encoded as a prefix-free conjunction of $k \ge 1$ atomic predicates over the 7 schedule features:
- **Header (predicate count $k$, Elias-gamma / fixed 3-bit code for $k \in 1..8$):** `3 bits`
- **Each atomic predicate `(feature_id, cmp_op, threshold_idx)`:**
  - `feature_id` (3 bits, selects 1 of 7 features: `sms, warps_per_sm, regs_per_thread, smem_kb, k_tile, stages, sparse_24`, or derived `reg_file_words = regs*32*warps`)
  - `cmp_op` (2 bits: `<=`, `>=`, `==`, `!=`)
  - `threshold_idx` (4 bits, indexes a fixed 16-entry power-of-2 / hardware-aligned threshold dictionary `{0, 1, 2, 3, 4, 6, 8, 16, 24, 32, 48, 64, 80, 96, 128, 65536}`)
  - **Total per predicate:** `9 bits`
- **Total description length:** $L(M \mid G) = 3 + 9k$ bits (e.g., $k=1 \Rightarrow 12$ bits; $k=2 \Rightarrow 21$ bits; $k=3 \Rightarrow 30$ bits; $k=4 \Rightarrow 39$ bits).
- **Op budget:** Each `.om` rule evaluation executes $\le 64$ integer operations per schedule (zero hidden search loops).

---

## 5. Discovery Query Budget `B_q` & Matched Arms (EXP-003)

- **Query Budget:** $B_q = 8$ live/verified schedule queries per arm from a shared 32-schedule discovery menu (disjoint from sealed $D$).
- **Arm A (Omega Active Experiment Selector):** At each step $t = 1 \dots 8$, computes exact binary-split expected information gain via `turing_score split <k_pos> <m_total> <cost>` and selects the schedule maximizing $H_2(k_{\text{pos}} / |H|) / \text{cost}(e)$.
- **Arm B (Random Experiment Chooser):** Selects $B_q = 8$ schedules uniformly without replacement from the same 32-schedule menu using fixed replayable PRNG seed `seed = 0x20261210`.
- **Freeze Rule:** Both `frozen_active_rule_v1` and `frozen_random_rule_v1` (plus Q16 KT probabilities fit strictly on their 8 discovery queries and `selection_count`) MUST be frozen and committed BEFORE touching sealed set $D$.

---

## 6. Sealed Unseen GB10 Schedule Set `D` Commitment & Blinding

- **Number of sealed observations:** $n = |D| = 16$ unseen SM121 schedules (`D01..D16`).
- **Sequence ordering:** Fixed canonical order `D01` through `D16`.
- **Cryptographic commitment (`SHA-256` of `OMDRV01_SEALED_GB10_SCHED_D_V1`):**
  ```text
  e4968827a13c1d78197515d7b7e066f7775710c1de077864d2889d7f5c896c79
  ```
- **Blinding record:** `test_query_history = NONE`
- **Reporting standard:** All scores reported as `T_ideal` (micro-bits and bits), specific gain `T_ideal / n` (`n = 16`), `T_vs_uniform`, Lemma 2 memorizer control ($\le 0$), and shuffled-label null-world control ($\le 0$). Never report `T_real` without lossless bitstream verification or Turing yield (`T/J`) without H4 energy conservation closure.
