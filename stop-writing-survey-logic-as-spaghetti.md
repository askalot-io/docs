# Stop Writing Survey Logic as Spaghetti

*A declarative way to design complex questionnaires*

**Peter Saghelyi** · 2026-06-20 · [Read on Medium](https://medium.com/@psaghelyi/stop-writing-survey-logic-as-spaghetti-fac7e3465949)

Tags: surveys, software-engineering, market-research, data-quality, artificial-intelligence

---

A questionnaire looks simple until it becomes real.

At the beginning it is only a list of questions. *What is your age? Are you employed? Do you have children? How satisfied are you with the service?*

Then reality enters. If the respondent is under 18, don’t ask about employment history. If they’re unemployed, skip the salary section. If they have children, ask how many — and if more than one, ask about the oldest and youngest. If they gave a low satisfaction score, ask for the reason; if high, ask whether they’d recommend the service. Suddenly the questionnaire is no longer a list. It is a small program. And like many small programs that grow over time, it becomes hard to understand. Survey researchers have known for a long time that questionnaire design is not just about writing nice questions. The questionnaire scripts the conversation between researcher and respondent: its wording, ordering, answer categories, routing rules, and validation checks all shape the data that will later be analyzed. A badly designed questionnaire doesn’t merely produce an ugly form. It produces bad evidence. In traditional survey tools, the usual way to handle this complexity is **skip logic**:

> *If Q3 is* Yes*, go to Q4.*  
> *If Q3 is* No*, go to Q8.*  
> *If income is below a threshold, skip to the assistance section.*  
> *If the respondent refuses, jump to the next block.*

This works well enough for small surveys. It is intuitive, and it mirrors what an interviewer does on paper: follow the instruction, turn the page, ask the next relevant question. But for large computer-assisted questionnaires, skip logic has an unfortunate tendency to become spaghetti — not because survey designers are careless, but because they’re trying to encode a complex, adaptive conversation using a control-flow mechanism that asks them to manually direct every path. The designer has to think not only about the meaning of each question but about the exact route through the questionnaire. Every branch becomes an arrow. Every exception becomes another arrow. Every later change can break an earlier assumption.

At some point the question is no longer *“What does this item mean?”* It becomes *“Where do I jump from here?”*

That is the wrong level of abstraction.

## A questionnaire is a conversation

A good questionnaire should feel like a conversation — not a free one, of course. Survey research depends on structure: the wording must be controlled, the response options comparable, the order deliberate. Sensitive questions may need to appear later, eligibility questions early. Some topics should be grouped; some questions shouldn’t be asked unless they apply. But the respondent should still experience the survey as a meaningful sequence. They shouldn’t see questions that don’t apply to them, be asked for impossible information, be allowed to contradict what they already said, or be trapped in a branch that leads nowhere. This is where the “jump to question X” model starts to show its limits. A jump instruction describes *movement*. But most questionnaire logic isn’t about movement — it’s about **relevance**.

> The important rule is not: *After Q3, go to Q8.*  
> The important rule is: *Ask Q8 only if the respondent has children.*

The first statement tells the engine *where to go*. The second tells the engine *when the question is meaningful*. That difference is the heart of the declarative approach.

## From jumps to conditions

In an imperative questionnaire, the designer controls the route:

```
Ask Q1
If Q1 = 1, go to Q2
If Q1 = 2, go to Q5
After Q5, go to Q9
If Q9 > 10, go to Q12
```

The questionnaire is defined as a path with branches. In a declarative questionnaire, each item declares the conditions under which it is relevant. (The examples below use a YAML-based declarative questionnaire language; the exact syntax is illustrative.)

```yaml
- id: q_has_children
  kind: Question
  title: "Do you have children?"
  input:
    control: Switch
    off: "No"
    on: "Yes"
- id: q_number_of_children
  kind: Question
  title: "How many children do you have?"
  precondition:
    - predicate: q_has_children.outcome == 1
  input:
    control: Editbox
    min: 1
    max: 20
```

There is no “go to” instruction here. The second question simply says: *I exist only when the respondent has children.* The engine derives the flow from that. It is a small change in syntax but a large change in mindset. The designer no longer draws every route; they describe the logical meaning of every item, and the flow becomes a *consequence* of the rules.

## Lazy evaluation: the engine derives the flow

The execution model can be surprisingly simple. When the engine needs the next item, it scans from the top of the questionnaire for the first item that:

- has not been answered yet,
- is not an informational comment already passed, and
- has a precondition that is currently true.

That item is shown. After the respondent answers, the engine checks whether the answer is acceptable, then scans again from the top for the next suitable item. This is **lazy evaluation** applied to questionnaire flow. The engine doesn’t need to know in advance which full path the respondent will take — only which item is currently the first relevant unanswered one. That matters, because complex surveys are full of partial information: at the start, many future questions can’t be evaluated yet because the answers they depend on don’t exist. As the respondent answers, more of the questionnaire becomes meaningful. A declarative engine embraces this instead of forcing the designer to enumerate every journey.

## Three levels: static, reactive, algorithmic

It’s worth being fair to existing tools. Most electronic survey systems support a great deal of logic. You can hide a question, show one only when another answer has a certain value, skip to a later page, pipe a previous answer into later question text. More advanced systems let you calculate values, define variables, or fire triggers. These features are useful — they’re the reason modern online surveys are possible at all.

But it helps to separate three levels of questionnaire behavior:

```
Level 1 - Static forms
Every respondent sees the same fields.
```

```
Level 2 — Reactive forms
Questions can be shown, hidden, skipped, piped, or mutated based on previous answers.
```

```
Level 3 — Algorithmic questionnaires
The instrument has explicit state, computed variables, preconditions, postconditions,
block-level logic, repeated structures, and analyzable execution behavior.
```

Most tools live firmly at Level 2. They let the questionnaire *react*. They don’t necessarily let it *behave algorithmically*. Skip logic is usually framed as forward routing tied to a single closed-ended answer; some tools even warn that a checkbox answer with multiple logic paths can only follow the first selected answer’s path, or that you should attach logic to just one question per page because the survey can’t skip to two places at once. The power is real, but the logic ends up scattered across display rules, calculations, hidden variables, triggers, and survey-flow elements rather than living in one analyzable model. The gap between Level 2 and Level 3 is where complex survey design actually needs to go. The clearest way to see it is with state.

## The missing thing is state

Consider a simple rule:

> *After the third negative answer, skip the rest of this question block.*

This is a natural research rule — it reduces respondent burden. If someone has already rejected three product concepts, disliked three service experiences, or failed three eligibility conditions, the remaining questions in the block may no longer be worth asking. But how do you express this with traditional skip logic? Do you attach the skip to the first negative question? That fails — one negative isn’t enough. To the third question? That fails too, because the third negative answer might land on the fifth, seventh, or tenth question. Do you attach a condition to every question in the block? Then where does the count live — a hidden question, a calculated field, a custom variable, a page-level branch, a survey-flow rule, a trigger, a snippet of JavaScript? And who is responsible for understanding it later: the designer, the programmer, the analyst, the reviewer, the translator, the person debugging the collected data?

This is where skip logic reaches its conceptual limit. The problem isn’t that the system *can’t* be forced to do it — a clever designer can usually build a workaround. The problem is that the workaround doesn’t live naturally in the questionnaire model.

The rule isn’t really a jump. It’s an accumulated state:

```
negative_count = number of negative answers in this block
```

…and the remaining questions share a common condition:

```
ask this item only while negative_count < 3
```

That is algorithmic questionnaire behavior. In a declarative language the design can say it directly:

```yaml
questionnaire:
  title: "Concept Test"
codeInit: |
    negative_count = 0
  blocks:
    - id: concept_block
      kind: Group
      title: "Product concepts"
      precondition:
        - predicate: negative_count < 3
      items:
        - id: q_concept_1
          kind: Question
          title: "Would you consider buying Concept 1?"
          input:
            control: Radio
            labels: { 0: "No", 1: "Maybe", 2: "Yes" }
          codeBlock: |
            if q_concept_1.outcome == 0:
                negative_count = negative_count + 1
        - id: q_concept_2
          kind: Question
          title: "Would you consider buying Concept 2?"
          input:
            control: Radio
            labels: { 0: "No", 1: "Maybe", 2: "Yes" }
          codeBlock: |
            if q_concept_2.outcome == 0:
                negative_count = negative_count + 1
        - id: q_concept_3
          kind: Question
          title: "Would you consider buying Concept 3?"
          input:
            control: Radio
            labels: { 0: "No", 1: "Maybe", 2: "Yes" }
          codeBlock: |
            if q_concept_3.outcome == 0:
                negative_count = negative_count + 1
```

This is not merely shorter. It is a different abstraction. The questionnaire has state; the state is updated by answers; the state controls later relevance; the flow is computed from the state. The instruction “skip the rest of the block after the third negative answer” is no longer scattered across many jumps — it’s a rule of the block itself. That is easier to read, and easier to test, document, analyze, and eventually verify.

## Mutating text is not enough

Some tools support dynamic question text — *“Why did you dislike [selected product]?”* or *“You said your household has [number] people; please answer about each of them.”* This is valuable: it makes the questionnaire more personal and less repetitive. But mutating text is not the same as algorithmic behavior. A questionnaire with dynamic text can still have entirely static routing.

The harder cases appear when the questionnaire must *compute* something, *remember* it, and use that state to decide what remains relevant:

- After the third negative answer, skip the rest of the block.
- Ask follow-up questions only for the two highest-rated products.
- Stop asking satisfaction details once there’s enough evidence of churn risk.
- Ask a clarification question only if two previous answers contradict each other.
- Prevent a total from being lower than the sum of its parts.

These are not exotic cases. They are ordinary research requirements — and they’re awkward to express with page jumps and per-question skip rules, because they need a model that treats outcomes, state, conditions, and constraints as first-class concepts.

## The building blocks

In this model a questionnaire is built from a few basic elements. There are **comments**, which display information but collect no answer. There are **questions**, which collect one answer. There are **question groups**, which collect several related answers under one item. There are **matrix questions**, which collect a table of answers — several rating dimensions across several products, household members, or time periods. And there are **repeated sections** (rosters), which apply the same block to each member of a list.

### Preconditions solve relevance

A precondition protects the respondent from irrelevant questions.

```yaml
- id: q_household_size
  kind: Question
  title: "How many people live in your household?"
  input:
    control: Editbox
    min: 1
    max: 20
- id: q_children_count
  kind: Question
  title: "How many of them are children?"
  precondition:
    - predicate: q_household_size.outcome > 1
  input:
    control: Editbox
    min: 0
    max: 19
```

The follow-up appears only if it can make sense. A one-person household needs no composition question. Trivial in a small example — but in a real questionnaire this pattern is everywhere: employment questions depend on labor-force status, medical-history questions on diagnosis, education questions on age, product-usage questions on ownership. In an imperative model all these relationships become routes. In a declarative model they become *local truths* attached to the items themselves, so the question and its reason for appearing live together.

### Postconditions solve coherence

They must be true after the respondent answers:

```yaml
postcondition:
  - predicate: q_driving_years.outcome <= q_age.outcome - 16
    hint: "Driving experience cannot exceed the number of years since turning 16."
```

A postcondition means the answer isn’t merely checked against a fixed range — it’s checked against the respondent’s previous answers. A 50-year-old can report 30 years of driving experience; a 20-year-old cannot. The survey is no longer asking only *“Is this number between 0 and 100?”* It’s asking *“Does this answer make sense in the context of the conversation?”*

## When logic gets real: three problems the platform must solve

Once a questionnaire genuinely behaves like a small program, three deeper questions appear. They are not edge cases — they are ordinary requirements in serious instruments. The useful reframing is this: **existing survey systems can react to answers; a declarative engine can reason about them.**

### Problem 1 — Validating an answer against earlier answers

Most form validation starts with the field itself: Is this number between 0 and 100? Is the option allowed? Is the field empty? Useful, but not enough. In a questionnaire, the *meaning* of an answer often depends on previous answers.

```yaml
- id: q_age
  kind: Question
  title: "How old are you?"
  input: { control: Editbox, min: 0, max: 120 }
- id: q_driving_years
  kind: Question
  title: "How many years have you been driving?"
  precondition:
    - predicate: q_age.outcome >= 16
  input: { control: Editbox, min: 0, max: 100 }
  postcondition:
    - predicate: q_driving_years.outcome <= q_age.outcome - 16
      hint: "Driving experience cannot exceed the years since turning 16."
```

The input range (0–100) is still too wide. For a 60-year-old, 40 years of driving is possible; for a 20-year-old it’s impossible. The validation rule is not *local* to the question — it is *relational*. It says: this answer is valid only in relation to an earlier one.

The same idea runs through many domains. A child can’t be older than the parent. Household income can’t be lower than the sum of reported personal incomes. The number of employed people can’t exceed household size. A respondent can’t report *using* a product before reporting they *know* it exists. A total allocation can’t exceed 100%.

```yaml
- id: q_personal_income
  kind: Question
  title: "What is your annual personal income?"
  input: { control: Editbox, min: 0, max: 1000000 }
- id: q_spouse_income
  kind: Question
  title: "What is your spouse's annual income?"
  precondition:
    - predicate: q_married.outcome == 1
  input: { control: Editbox, min: 0, max: 1000000 }
- id: q_household_income
  kind: Question
  title: "What is your total annual household income?"
  input: { control: Editbox, min: 0, max: 2000000 }
  postcondition:
    - predicate: q_household_income.outcome >= q_personal_income.outcome + q_spouse_income.outcome
      hint: "Household income cannot be lower than the personal incomes already reported."
```

Traditional systems handle these through input validation, calculated fields, data cleaning, or custom scripts. A declarative questionnaire treats them as part of the item definition: the question states not only *what can be entered* but *what must remain true after this answer is given*. That shifts part of data quality from post-collection correction to point-of-collection prevention. It doesn’t replace statistical cleaning, and it doesn’t know whether the respondent is honest or the wording biased — but it stops a large class of mechanical and logical errors from entering the dataset at all.

### Problem 2 — Computing the right order

Suppose an item has the condition *ask q_child_age only if q_has_children == Yes.* Then q_has_children must be answered first. Obvious. But real questionnaires aren't always obvious: a later question may depend on a calculated score; the score may depend on three earlier answers; one of those may live inside a matrix question; another inside a repeated household-member section; a block may depend on a counter updated by several items.

The question is no longer *“What should come next?”* but *“What must already be known before this condition can be evaluated?”* That is a dependency problem. A declarative engine can analyze every precondition, postcondition, and computation and build a **dependency graph**: if B uses A’s answer, B depends on A; if C uses a variable computed from A and B, C depends on both. From that graph it derives a safe evaluation order — so the questionnaire doesn’t rely on the author’s intuition that the items happen to be in the right sequence; the platform can *prove* every condition is evaluated only after the values it references exist. In a declarative model, dependencies are first-class, so the system can detect the cycle and name the items that participate in it.

### Problem 3 — Static validation before fieldwork

This is the most important one. How do you validate a questionnaire full of conditional logic? Manual testing helps — a tester tries many paths, a reviewer inspects the flow, a designer previews the instrument — but testing shows the paths you *tried*. It can’t guarantee that *all possible* respondent paths are sound. And adaptive questionnaires have an enormous number of routes: every conditional question multiplies the possible states, every computed variable adds a layer, every block-level rule changes what can happen later.

Static validation asks different questions:

Not *“Did this preview session work?”,* but *“Can any respondent reach an impossible state?”*

Not *“Did I see every important branch?”,* but *“Is this question reachable by at least one valid respondent?”*

A serious validator checks at least:

- **Can each item be reached?** If not, it’s *dead code.* For example, a precondition like q_years_employed.outcome >= 20 and q_years_employed.outcome < 10 can never be true — yet the question still has text, options, translations, maybe interviewer notes, and everyone assumes it's part of the instrument. No respondent will ever see it.
- **Can each postcondition be satisfied?** If a question can appear but no valid answer exists, the questionnaire traps the respondent. Picture a budget survey where the parts already reported sum to at least 30,000, but the “total budget” field is capped at 25,000. No one can answer correctly — and that’s a design error, not a respondent error.
- **Are there circular references?** If A depends on B and B on A, the engine can’t know which to evaluate first.
- **Are the accumulated rules consistent?** A question can look reachable in isolation yet be impossible once earlier answers and constraints pile up.
- **Can the questionnaire terminate cleanly?** There should be no state where the respondent can’t continue, can’t correct an answer, and can’t finish.
- **Is each rule attached to the right conceptual level?** A rule about “three negative answers in this block” belongs to the block’s state, not to some arbitrary individual question.

## Why this matters more with AI-generated questionnaires

AI can now draft questionnaires quickly. That’s useful — it helps move from an objective to a first version, suggest dimensions, formulate items, propose scales, generate demographic sections. But generation is not design, and generation is definitely not validation. A language model can produce a questionnaire that *looks* plausible while containing unreachable questions, contradictory rules, missing constraints, inappropriate ordering, or inconsistent answer domains. This isn’t a knock on AI — humans make the same mistakes. The difference is scale. If AI helps generate hundreds of interconnected questions, the need for a precise, analyzable representation of questionnaire logic gets *stronger*, not weaker. The future of questionnaire design shouldn’t be “let AI generate a long form and hope for the best.” It should be a clearer division of labor: AI proposes the instrument; the designer reviews concepts and wording; the language captures the logic declaratively; the platform checks reachability, consistency, and execution behavior before deployment; the engine asks only the next relevant item.

AI helps with content. The declarative model protects structure. The researcher remains responsible for meaning.

## What changes for the designer

The designer stops asking *“Where should the respondent go next?”* and starts asking *“When is this question meaningful?”* It sounds small; it changes the whole workflow. For every item you can now ask: Who should see this? What previous answers does it depend on? What values are allowed? What would make an answer inconsistent? What should the respondent see if the answer doesn’t make sense? Does this item belong to one respondent, one household member, one selected product, or a whole matrix of repeated dimensions? The result is a questionnaire that’s easier to inspect — not necessarily shorter or simpler, but more explicit. And explicit logic is the first step toward reliable logic.

## What this does not solve

A declarative questionnaire language is not magic. It won’t write unbiased questions, choose the right sampling frame, eliminate nonresponse, or solve social-desirability bias. It won’t decide whether an open- or closed-ended question is methodologically better, and it won’t replace cognitive testing, pilot studies, expert review, translation review, or fieldwork experience. Those remain essential parts of survey methodology. What it addresses is a different layer: the *logical structure* of the questionnaire — whether the adaptive instrument behaves as intended. That layer deserves its own tools.

## From survey scripting to questionnaire engineering

The survey world already knows that questionnaire design is a serious methodological discipline. The software world already knows that complex logic needs better abstractions than tangled control flow. Declarative questionnaire design brings the two together. It treats the questionnaire as both a research instrument and an executable object — respecting that wording, order, response options, and respondent burden matter, while recognizing that adaptive logic can fail. The three levels make the destination concrete. A *static form* asks the same fields of everyone. A *reactive form* can hide, show, skip, pipe, mutate, or calculate based on previous answers. An *algorithmic questionnaire* has explicit state, dependency-aware ordering, semantic validation, block-level rules, and static analysis. The difference between the second and third is not cosmetic — it changes what the platform can *understand*. In a reactive form the author says *“if this answer is selected, jump there.”* In an algorithmic questionnaire the author says:

> *This item is relevant under these conditions. This answer is valid only if these relationships hold. This block continues while this state remains true. This computed value summarizes these previous outcomes. This questionnaire is valid only if no reachable respondent state contradicts these rules.*

That is a richer model — and closer to how researchers actually think. A researcher doesn’t start with arrows. They start with meaning: Who’s eligible? Which follow-up is relevant? What would make an answer inconsistent? When do we already know enough? When should we stop asking? What must be true for the resulting data to be defensible? A declarative language lets those ideas appear directly in the questionnaire — and once they’re explicit, the platform can reason about them.

## Conclusion

For decades, complex questionnaires have been treated as forms with routing instructions. But a modern adaptive questionnaire is more than that. It is a structured, stateful, respondent-specific conversation with logic, dependencies, constraints, and failure modes. If we keep encoding that logic as a maze of jumps, we shouldn’t be surprised when the maze becomes hard to reason about. A declarative approach offers a cleaner alternative. Each item declares when it is relevant. Each answer declares what values are valid. Each consistency rule declares what must remain true. The engine derives the flow.

That is the shift questionnaire design needs:

**From paths to predicates. From jumps to meaning. From survey scripting to questionnaire engineering.**

## Notes and further reading

The framing here draws on a long tradition in survey methodology and questionnaire theory. Useful starting points:

- **Spencer**, *The Case Against the Skip Statement* — argues that handling skips one at a time obscures questionnaire complexity, and that questionnaires can be understood algorithmically. Closest in spirit to the argument above.
- **Bethlehem & Hundepool**, *TADEQ* — documents how computer-assisted interviewing made very large, complex electronic questionnaires possible while making their content and structure harder for teams to keep under control.
- **Feeney & Feeney** — on questionnaires as questions, responses, and skip instructions, and the need for shared vocabulary between questionnaire designers and programmers.
- **Willenborg** — formalized routing and edit structures, and proved that checking their combined consistency is NP-complete (the reason exhaustive path testing doesn’t scale).
- **Krosnick & Presser**; **Tourangeau, Rips & Rasinski**; **Dillman, Smyth & Christian** — the broader methodological backdrop: the questionnaire as the heart of a survey, the respondent’s cognitive process, and modern survey-design practice.

*If you publish this elsewhere as well, set a canonical link to the original so search engines know the source.*
