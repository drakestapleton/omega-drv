# Preregistered Turing Measurement Profile `P2` — `EXP-004` Out-of-Size Campaigns A–H (`n = 128`)

**Profile ID:** `OMDRV01-GB10-TURING-EXP004-P2`  
**Preregistration Timestamp:** `2026-12-10T02:01:00Z` (committed BEFORE any `EXP-004` discovery or sealed evaluation)  
**Author:** M. Drake Stapleton (`architect` lane, `omega-drv`)  
**Protocol Reference:** `omega-turing-swarm` (`turing_score.om`, integer micro-bits `1 bit = 1,000,000 ub`, Q16 Krichevsky–Trofimov add-1/2 smoothing; Stapleton, DOI `10.5281/zenodo.23437498`).  
**Live GPU Execution Scope:** `verdict=NOT_RUN` (preregistration specification document only; live GB10 runs recorded in `receipts/gb10_campaigns_*.txt`).

---

## 1. Purpose & Relation to `EXP-003` (`D` vs. `D2`)

In `EXP-003` (`docs/TURING_PROFILE.md`, $n = |D| = 16$), Active Experiment Selection achieved `16/16` (`100%`, `+18.718 bits` data compression) vs Random `14/16` (`87.5%`, `+10.624 bits`), honestly reporting negative net Turings because the rule description length $L(M \mid G) = 39$ bits exceeded the 16-observation information ceiling. Under the `omega-turing-swarm` protocol, `EXP-004` tests **out-of-size transfer** on a **brand-new sealed set $D_2$ of $n = 128$ unseen Campaigns A–H schedules** (incorporating the real-silicon `INV-9` QMD `SMEM=0` `STS`/`LDS` hazard feature), where a genuine low-complexity law can amortize $L(M \mid G)$ and achieve **strictly positive net and specific Turing gain ($\mathcal{T}_{\text{ideal}} > 0$, $\mathcal{T}_{\text{ideal}} / 128 > 0$)**.

---

## 2. Observation Definition (Campaigns A–H)

Each observation $x_t \in \{0, 1\}$ evaluates a 9-feature SM121 schedule tuple across Campaigns A–H:
$$s_t = (\text{camp}, \text{sms}, \text{warps}, \text{regs}, \text{smem\_kb}, \text{k\_tile}, \text{stages}, \text{sparse24}, \text{qmd\_smem}, \text{uses\_smem})$$
- $x_t = 1$: **Safe High-Efficiency Roofline Regime** — passes all 9 Aegis invariants (`INV-1..9`, including `INV-8` register/SMEM ceilings AND `INV-9` `uses_smem == 1 ==> qmd_smem > 0`) AND achieves $\ge 70\%$ of SM121 roofline efficiency with `XID_DELTA=0`.
- $x_t = 0$: **Hazard / Spill / Underutilized Regime** — violates `INV-8` or `INV-9` (e.g., `STS`/`LDS` under `qmd_smem == 0`) or achieves $< 70\%$ efficiency.

---

## 3. Preregistered Baseline `B` & `baseline_sensitivity`

- **Primary Baseline `B`:** Empirical discovery-rate Bernoulli predictor quantized to Q16 with KT add-1/2 smoothing fit strictly on the $B_q = 12$ discovery queries ($L(B \mid G) = 0$ bits).
- **Alternative Baselines (`baseline_sensitivity`):**
  1. `B_uniform`: Uniform fair-coin predictor $p = 1/2$ (`T_vs_uniform`, $L = 0$ bits).
  2. `B_memorizer` (Lemma 2 Negative Control): Explicitly stores discovery outcomes ($L(M_{\text{mem}} \mid G) > L(B \mid G)$) and defaults to $B$ on $D_2$; MUST yield $\mathcal{T}_{\text{ideal}} \le 0$.
  3. `Null_Shuffled` (Shuffled-Label Negative Control): Evaluates frozen rule on deterministically label-shuffled $D_2$; MUST yield $\mathcal{T}_{\text{ideal}} \le 0$.

---

## 4. Declared Shared Background `G` & Prefix-Free Grammar `L(M | G)`

- **Shared Background `G`:** Pinned `omc` (`28fca13d...`), `turing_score.om` (`7/7`), `tables/chips.tsv` (`sm121` `l2_kb=24576`, `smem=101376`), `tables/devices.tsv`, `src/omdrv_aegis_check.om` (`INV-1..9`).
- **Prefix-free encoding `L(M | G)`:**
  - Header (predicate count $k \in 1..8$): `3 bits`
  - Each atomic predicate `(feature_id: 4 bits, cmp_op: 2 bits, threshold_idx: 4 bits)` = `10 bits`
  - **Total description length:** $L(M \mid G) = 3 + 10k$ bits (e.g., $k=2 \Rightarrow 23$ bits; $k=3 \Rightarrow 33$ bits; $k=4 \Rightarrow 43$ bits).
- **Op budget:** $\le 64$ integer operations per schedule (audited in pure OM-2).

---

## 5. Matched Discovery Arms (`B_q = 12`) & Sealed `D2` (`n = 128`) Commitment

- **Query Budget:** $B_q = 12$ discovery queries from a 48-schedule discovery menu (strictly disjoint from $D_2$).
- **Arm A (Omega Active Experiment Selector):** Maximizes exact binary-split expected information gain $H_2(k_{\text{pos}}/|H|) / \text{cost}(e)$ via `turing_score split`.
- **Arm B (Random Experiment Chooser):** Selects $B_q = 12$ queries uniformly without replacement with fixed replayable seed `0x20261214`.
- **Sealed Set $D_2$ (`OMDRV01_SEALED_GB10_SCHED_D2_N128_V1`, $n = 128$, fixed order `D2_001..D2_128`):**
  ```text
  90127b7e002285ecc0d37bcf9832d1debeb876a547612957374dd74ccdba558b
  ```
- **Blinding record:** `test_query_history = NONE`
- **Freeze rule:** Freeze both `frozen_active_rule_exp004` and `frozen_random_rule_exp004` (including Q16 KT probabilities & `selection_count`) BEFORE evaluating once on sealed $D_2$. Report `T_ideal`, specific gain `T_ideal / 128`, `T_vs_uniform`, Lemma 2 memorizer control ($\le 0$), and shuffled-label null control ($\le 0$).
