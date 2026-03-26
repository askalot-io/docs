# Formal Verification of Questionnaire Logic

#### [Designing and Checking Surveys with SMT-Based Analysis](https://presentation.askalot.io)

**Péter Sághelyi**, Péter Bereczky

_The 13th International Conference on Applied Informatics<br>February 19-21, 2026 · Eger, Hungary_
<!-- .element: style="position: absolute; bottom: -80px; left: 0; right: 0; text-align: left; font-size: 0.7em;" -->

---

## The Complexity of Questionnaire Design

Real World Questionnaire Example from the Thesis cited work [Schiopu 2015](assets/schiopu2015survey.pdf)

_Labor Force Survey (LFS)_ in Canada:

**Access and Support to Education and Training Survey 2008 [ASETS](assets/asets2008_Questionaire.pdf)**

_"Most Recent Employment" (EM) module_

---

## Real Example: Labor Force Survey (excerpt)

```text
┌──────────────────────────────────────────────────────┐ ┌──────────────────────────────────────────────────────┐
│ Q2. What was your main activity during the R.P.?     │ │ Q11. What kind of business or industry was this?     │
│     [ ] Working at a job or business (J/B)  → Q4     │ │      [_______________] → Q12                         │
│     [ ] Other → Q3                                   │ ├──────────────────────────────────────────────────────┤
├──────────────────────────────────────────────────────┤ │ Q12. What kind of work were you doing?               │
│ Q3. Did you work at J/B at any time during R.P.?     │ │      [_______________] → Q13                         │
│     [ ] Yes → Q4                                     │ ├──────────────────────────────────────────────────────┤
│     [ ] No → EXIT SURVEY                             │ │ Q13. What were your most important duties?           │
├──────────────────────────────────────────────────────┤ │      [_______________] → Q14                         │
│ Q4. During the R.P., were you self-employed?         │ ├──────────────────────────────────────────────────────┤
│     [ ] Yes  [ ] No      → Q5                        │ │ Q14. When did you start working for {EmpName}?       │
├──────────────────────────────────────────────────────┤ │      [_______________] → C18                         │
│ Q5. Did you work at more than one J/B during R.P.?   │ ├──────────────────────────────────────────────────────┤
│     [ ] Yes → Q6   [ ] No → C7                       │ │ C18. IF Q7=s.e. OR Q7=f.b. → Q25                     │
├──────────────────────────────────────────────────────┤ │      IF Q7=e. → Q18                                  │
│ Q6. How many J/Bs did you have during R.P.? [___]    │ ├──────────────────────────────────────────────────────┤
│                                             → C7     │ │ Q18. In this job, were you a member of a union?      │
├──────────────────────────────────────────────────────┤ │      [ ] Yes → Q20   [ ] No → Q19                    │
│ C7. IF Q4=Yes AND Q5=No → Q8                         │ ├──────────────────────────────────────────────────────┤
│     ELSE → Q7                                        │ │ Q19. Were you covered by a union contract?           │
├──────────────────────────────────────────────────────┤ │      [ ] Yes  [ ] No     → Q20                       │
│ R7. "The next questions are about your MRJ/B"        │ ├──────────────────────────────────────────────────────┤
├──────────────────────────────────────────────────────┤ │ Q20. Was this job permanent?                         │
│ Q7. In your most recent J/B, were you:               │ │      [ ] Yes → Q22   [ ] No → Q21                    │
│     [ ] Employee (e.)          → Q10B                │ ├──────────────────────────────────────────────────────┤
│     [ ] Self-employed (s.e.)   → Q8                  │ │ Q21. In what way was this job not permanent?         │
│     [ ] Family business (f.b.) → Q10B                │ │      [ ] Seasonal  [ ] Temporary/Contract            │
├──────────────────────────────────────────────────────┤ │      [ ] Casual    [ ] Other             → Q22       │
│ Q8. Did you have any employees?                      │ ├──────────────────────────────────────────────────────┤
│     [ ] Yes → Q9   [ ] No → Q10A                     │ │ Q22. How many persons were employed at your location?│
├──────────────────────────────────────────────────────┤ │      [___] (categories read to respondent) → Q23     │
│ Q9. On average, how many employees did you have?     │ ├──────────────────────────────────────────────────────┤
│     [___]                                  → Q10A    │ │ Q23. Did {MRE} operate at more than one location?    │
├──────────────────────────────────────────────────────┤ │      [ ] No → Q25   [ ] Yes → C24                    │
│ Q10A. What was the name of YOUR BUSINESS?            │ ├──────────────────────────────────────────────────────┤
│       [_______________] → D14                        │ │ C24. IF Q23=yes AND Q22≥500 → Q25                    │
├──────────────────────────────────────────────────────┤ │      IF Q23=yes AND Q22<500 → Q24                    │
│ Q10B. What was the name of YOUR EMPLOYER?            │ ├──────────────────────────────────────────────────────┤
│       [_______________] → D14                        │ │ Q24. In total, how many persons at all locations?    │
├──────────────────────────────────────────────────────┤ │      [___] (categories read to respondent) → Q25     │
│ D14. Create {EmpName} from Q10A or Q10B       → Q11  │ ├──────────────────────────────────────────────────────┤
└──────────────────────────────────────────────────────┘ │ Q25. How many paid hours did you usually work/week?  │
                                                         │      [___] (asked of ALL: e., s.e., f.b.)            │
                                                         └──────────────────────────────────────────────────────┘
```
<!-- .element: style="font-size: 0.45em; line-height: 1.05em;" -->

---

## schiopu2015's Representation

<div style="display: flex; justify-content: center; gap: 20px; align-items: flex-start;">
<img src="assets/schiopu.fig1.png" alt="Fig 5: Flow count-down" style="max-height: 50vh;">
<img src="assets/schiopu.fig2.png" alt="Fig 10: Colour representation" style="max-height: 50vh;">
</div>

---

## Potencial Problems in Questionnaires

- **Hidden contradictions**: Conditions that can never be satisfied
- **Circular dependencies**: Question A needs B, B needs A
- **Dead ends**: Paths that lead nowhere valid (unreachable questions)
- **Unreachable questions**: Questions that no respondent can ever see

---

## Limitations of Prior Approaches

- **Documentation-focused** (manual validation)
- **Simulation-based** (path enumeration)
- **Scalability constraints** (exponential path proliferation)
- **No formal guarantees**

> “Testing can find bugs, but cannot prove their absence”
>
> <font style="font-size: 0.8em;">— Dijkstra, *Notes on Structured Programming* (1972)</font>

---

## Questionnaire Specification

#### Imperative (Traditional):
- Sequential execution with mutable state
- Skip logic via if-then-else statements
- Validation requires test execution

<br>
<br>
<hr>
<br>

#### Declarative (Our Approach):
- Preconditions & postconditions as logical formulas
- Immutable answer semantics
- Static analysis via constraint satisfaction

---

## QML Language: Structure

```yaml
qmlVersion: "1.0"

questionnaire:
  title: "ASETS - Most Recent Employment"
  codeInit: |                          # Global initialization
    worked_jb = False
    is_employee = False
    is_self_employed = False

  blocks:
    - id: b_activity
      title: "Main Activity"
      items:
        - id: q2_main_activity
          kind: Question               # Question | Comment | QuestionGroup
          title: "During the reference period, what was your main activity?"
          input:
            control: Radio             # Radio | Switch | Editbox | Dropdown
            labels:
              1: "Working at a job or business"
              2: "Doing volunteer work"
              # ...
```
<!-- .element: style="font-size: 0.8em; line-height: 1.15em;" -->

---

## QML Language: Conditions & Code Blocks

```yaml
- id: q7_employment_type
  kind: Question
  title: "In your most recent job or business, were you:"
  precondition:                        # Boolean formulas (P_i)
    - predicate: worked_jb == True
    - predicate: q4_self_employed.outcome == 0 or q5_multiple_jobs.outcome == 1
  input:
    control: Radio
    labels:
      1: "An employee"
      2: "Self-employed"
      3: "Working in a family business without pay"
  codeBlock: |                         # Imperative Python → SSA → Z3
    employment_score = q7_employment_type.outcome * 10 + q6_job_count.outcome
    log(f"Computed employment score: {employment_score}") # For "debugging"

- id: q14_start_year
  # ...
  postcondition:                       # Validity constraints (Q_i)
    - predicate: q14_start_year.outcome <= 2025
      hint: "Start year cannot be in the future"
```
<!-- .element: style="font-size: 0.8em; line-height: 1.15em;" -->

---

## Formal Definitions

A **questionnaire** is a tuple:

$$\mathcal{G} = (\mathcal{I}, \mathbf{S}, \mathcal{D}, \mathcal{P}, \mathcal{Q}, I_{start})$$

| Component | Definition |
|-----------|------------|
| $\mathcal{I} = \{I_1, \dots, I_n\}$ | Finite set of **items** (a.k.a. questions) |
| $\mathbf{S} = (S_1, \dots, S_n)$ | Vector of **outcome variables** |
| $\mathcal{D} = (D_1, \dots, D_n)$ | **Domain constraints** for each $S_i$ |
| $\mathcal{P} = (P_1, \dots, P_n)$ | **Preconditions** - Boolean formulas over $\mathbf{S}$ |
| $\mathcal{Q} = (Q_1, \dots, Q_n)$ | **Postconditions** - Boolean formulas over $\mathbf{S}$ |
| $I_{start} \in \mathcal{I}$ | Designated **starting item** |

**Domain constraint**: $D_i(S_i) : \begin{cases} \ell_i \leq S_i \leq u_i & \text{(range)} \\\\ S_i \in \{v_{i,1}, \dots, v_{i,k}\} & \text{(enumeration)} \end{cases}$ $\ell, u, v \in \mathbb{Z}$

**Base constraint**: $B := \bigwedge_{i=1}^n D_i(S_i)$

---

## Assignments and Satisfiability

An **assignment** is a vector $\mathbf{a} := (a_1, \dots, a_n)$ of responses over the resp. domains.

<br>

**Domain-respecting assignments**: $\mathrm{Dom} := \lbrace \mathbf{a} \mid \bigwedge_{i=1}^{n} D_i(a_i) \text{ holds} \rbrace$

<br>

**Satisfaction**: $\mathbf{a} \models \phi$ denotes that formula $\phi$ evaluates to **true** under assignment $\mathbf{a}$

<br>
<hr>
<br>

**Satisfiability notation**:

| Notation | Meaning |
|----------|---------|
| $\mathrm{SAT}(\phi)$ | $\phi$ has a model (some assignment makes $\phi$ true) |
| $\mathrm{UNSAT}(\phi)$ | No model exists (no assignment makes $\phi$ true) |

---

## Preconditions and Postconditions

**Precondition** $P_i$: Boolean formula over $\mathbf{S}$ that determines item visibility

- If $\mathbf{a} \models P_i$ then item $I_i$ is **presented** to respondent
- If $\mathbf{a} \not\models P_i$ then item $I_i$ is **skipped**

<br>
<hr>
<br>

**Postcondition** $Q_i$: Boolean formula over $\mathbf{S}$ that constrains valid responses

- Only evaluated when item is accessible
- Valid responses must satisfy: $\mathbf{a} \models P_i \Rightarrow Q_i$

---

## Precondition Analysis: Reachability

For item $I_i$ with precondition $P_i$: **When is the item presented?**

| Reachability | Condition | Meaning |
|--------|-----------|---------|
| **ALWAYS** | $\text{UNSAT}(B \land \neg P_i)$ | Item is always reachable |
| **NEVER** | $\text{UNSAT}(B \land P_i)$ | Item is never reachable (dead code) |
| **CONDITIONAL** | $\text{SAT}(B \land P_i)$ and $\text{SAT}(B \land \neg P_i)$ | Item is conditionally reachable |

<br>
<hr>

**Example**: $P_i = (S_1 \geq 18)$ where $S_1 \in [0, 120]$

- $B \land P_i = (0 \leq S_1 \leq 120) \land (S_1 \geq 18)$ → SAT (e.g., $S_1 = 25$)
- $B \land \neg P_i = (0 \leq S_1 \leq 120) \land (S_1 < 18)$ → SAT (e.g., $S_1 = 10$)
- Result: **CONDITIONAL** — item shown only to adults

---

## Postcondition Analysis: Invariants

For item $I_i$ with postcondition $Q_i$: **What constraints apply to valid responses?**

| Invariant | Condition | Meaning |
|--------|-----------|--------- |
| **VACUOUS** | $\text{UNSAT}(B \land P_i)$ | Item never reachable |
| **TAUTOLOGICAL** | $\text{UNSAT}(B \land P_i \land \neg Q_i)$ | Always satisfied when reached |
| **CONSTRAINING** | $\text{SAT}(B \land P_i \land Q_i)$ and $\text{SAT}(B \land P_i \land \neg Q_i)$ | Meaningfully restricts answers |
| **INFEASIBLE** | $\text{UNSAT}(B \land P_i \land Q_i)$ | Cannot be satisfied (design error) |

<br>
<hr>

**Example**: $Q_i = (S_2 \leq S_1 - 16)$ — driving experience ≤ years since age 16

- Some assignments satisfy $Q_i$ (e.g., age 30, experience 10)
- Some violate $Q_i$ (e.g., age 20, experience 10)
- Result: **CONSTRAINING** — postcondition filters invalid responses

---

## Soundness Theorem

**Global Satisfiability Formula**: Does the questionnaire have any valid completion?

$$\mathcal{F} := B \wedge \bigwedge_{i=1}^n (P_i \Rightarrow Q_i)$$

$\text{SAT}(\mathcal{F})$ means at least one valid answer combination exists.

<hr>

**Witness Formula**: Can item $I_i$ fail validation?

$$W_i := B \wedge P_i \wedge \neg Q_i$$

| Result | Meaning |
|--------|---------|
| $\text{UNSAT}(W_i)$ | Item is **locally valid** — postcondition always holds when reached |
| $\text{SAT}(W_i)$ | Witness exists — some respondent could violate $Q_i$ |

**Key insight**: $\text{SAT}(W_i)$ does NOT imply $\text{UNSAT}(\mathcal{F})$ — different assignments!

---

## Flow Definition and Circular Dependencies

**Dependency Graph** $G = (V, E)$ where $V = \{I_1, \dots, I_n\}$

- Edge $(I_j \to I_i) \in E$ iff $P_i$ or $Q_i$ references $S_j$
- Captures data flow between items through variables

**Construction**: 3 stages
1. Build data flow graph (items + variables as vertices)
2. Compute item-to-item dependencies (transitive closure)
3. Topological sort via **Kahn's algorithm**

**Cycle Detection**: If $G$ contains cycles → questionnaire **cannot be evaluated**

---

## Accumulated Constraints

### Per-item checks examine each item **independently**<br>but items are evaluated in **dependency order**.

<br>

- **Accumulated Constraint Formula** for item $I\_i$:<br>$$\mathcal{A}\_i := B \wedge \bigwedge\_{j \in \text{Pred}(i)} (P\_j \Rightarrow Q\_j)$$
- **Accumulated Reachability**: Item $I\_i$ is reachable under accumulated constraints if<br>$$\text{SAT}(\mathcal{A}\_i \wedge P\_i)$$

---

## Accumulated Constraints: Example

<br>

| Item | Domain | Precondition | Postcondition |
|------|--------|--------------|---------------|
| $I\_1$: Annual income | $S\_1 \in [0, 1M]$ | $P\_1 = \text{true}$ | $Q\_1 = \text{true}$ |
| $I\_2$: Tax bracket | $S\_2 \in \{1,2,3\}$ | $P\_2 = \text{true}$ | $Q\_2 = (S\_1 \geq S\_2 \cdot 10000)$ |
| $I\_3$: Low-income aid | $S\_3 \in \{0,1\}$ | $P\_3 = (S\_1 < 10000)$ | $Q\_3 = \text{true}$ |

<hr>

**Example**: $Q\_2$ ties income to bracket — even the lowest bracket ($S\_2 = 1$) forces $S\_1 \geq 10000$, contradicting $P\_3$
<!-- .element: style="font-size: 0.8em; text-align: left;" -->

- **Per-item analysis**: $P\_3$ is **CONDITIONAL** — $\text{SAT}(B \wedge S\_1 < 10000)$ ✓
- **Accumulated analysis** for $I\_3$ (where $\text{Pred}(3) = \{1, 2\}$):

$$\mathcal{A}\_3 \wedge P\_3 = B \wedge \underbrace{(S\_1 \geq S\_2 \cdot 10000)}\_{Q\_2} \wedge \underbrace{(S\_1 < 10000)}\_{P\_3} \rightarrow \text{UNSAT} \; (S\_2 \geq 1)$$

- Result: $I\_3$ is **dead code** — $Q\_2$ sneaks a lower bound on $S\_1$ through $I\_2$!

---

## Validation Hierarchy

<br>

| Level | Check | Detects |
|-------|-------|---------|
| **1. Per-item** | Each $W_i = B \land P_i \land \neg Q_i$ independently | NEVER, INFEASIBLE items |
| **2. Global** | $\text{SAT}(\mathcal{F})$ where $\mathcal{F} = B \land \bigwedge(P_i \Rightarrow Q_i)$ | Conflicting postconditions |
| **3. Cycle** | Dependency graph $G$ is acyclic (Kahn's algorithm) | Circular dependencies |
| **4. Path-based** | $\text{SAT}(\mathcal{A}_i \land P_i)$ for accumulated constraints | Dead code (unreachable items) |

<!-- .element: style="font-size: 0.85em;" -->

<br>
<hr>
<br>

**Relationships**:
- If all $W_i$ are UNSAT, then Global passes (Soundness theorem)
- If Global fails, then No valid path exists
- Global passes $\not\Rightarrow$ All items reachable (vacuous implications!)<br><font style="font-size: 0.8em;">need path-based check!</font>

---

## The Advantages of SMT Solvers

- **Despite NP-completeness**:<br><font style="font-size: 0.8em;">modern solvers handle real-world instances efficiently (domain constraints)</font>
- **Examples & Counterexamples**:<br><font style="font-size: 0.8em;">SAT returns a satisfying assignment (witness), UNSAT provides proof</font>
- **Mathematical Guarantees**:<br><font style="font-size: 0.8em;">Proves properties hold for ALL possible inputs</font>
- **Ease of Use**:<br><font style="font-size: 0.8em;">Python to SMT constraints is straightforward</font>

---

## Key Contributions

- **Declarative Formal Framework**<br><font style="font-size: 0.8em;">preconditions & postconditions as logical formulas</font>
- **Practical Implementation**<br><font style="font-size: 0.8em;">QML language for questionnaire specification</font>
- **SMT-Based Verification**<br><font style="font-size: 0.8em;">automated analysis using Z3</font>

---

## Preliminary Validation

- **DORA Compliance**<br><font style="font-size: 0.8em;">Generated questionnaire for [EU Regulation 2022/2554](https://www.digital-operational-resilience-act.com/) (Digital Operational Resilience Act).<br>Verification detected unreachable items and infeasible postconditions → fixed iteratively.</font>
- **Labour Force Survey**<br><font style="font-size: 0.8em;">Modeled the "Most Recent Employment" module from [Statistics Canada's LFS](https://www23.statcan.gc.ca/imdb/p2SV.pl?Function=getSurvey&SDDS=3701)<br>(via [Schiopu 2015](assets/schiopu2015survey.pdf)). Confirmed all reachability classifications match the original survey design.</font>
- **ISO/IEC 42001:2023 — AI Management Systems**<br><font style="font-size: 0.8em;">Tested on self-assessment and audit preparation questionnaires for the [world's first AI management system standard](https://www.iso.org/standard/42001).<br>Validated governance, risk assessment, and lifecycle management logic.</font>

---

## Limitations&emsp;&emsp;&emsp;&emsp;&emsp;&emsp;&emsp;&emsp;Future Directions

<div style="display: flex; gap: 40px;">
<div style="flex: 1;">

- **Python Subset**:<br><font style="font-size: 0.8em;">restricted subset limits complexity of embedded code blocks</font>
- **Bounded Analysis**:<br><font style="font-size: 0.8em;">loop unrolling limited to small, statically determinable bounds</font>
- **Scalability**:<br><font style="font-size: 0.8em;">very large questionnaires may challenge SMT solver performance</font>
- **Decidability**:<br><font style="font-size: 0.8em;">some logic patterns may lead to undecidable SMT problems</font>

</div>
<div style="flex: 1;">

- **Extended Language Support**:<br><font style="font-size: 0.8em;">functions, classes, exception handling in code blocks</font>
- **Dynamic Analysis Integration**:<br><font style="font-size: 0.8em;">combine static SMT analysis with runtime testing</font>
- **Block-Level Separation**:<br><font style="font-size: 0.8em;">partition into independent blocks of questions with no cross-block references; analyze each block separately</font>
- **Incremental Validation**:<br><font style="font-size: 0.8em;">efficient revalidation after small changes</font>

</div>
</div>

