---
name: grill-me
description: Grill the user relentlessly about a plan, decision, or idea to sharpen it. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
disable-model-invocation: true
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

<!-- Adapted from mattpocock/skills (productivity/grilling). Local additions below. -->

## Obsidian notes

The user keeps an Obsidian knowledge base at `/home/jemag/obsidian`. A grilling session often produces material worth keeping there: decisions and their reasons, rejected alternatives, gotchas, open questions.

When the user confirms you have reached a shared understanding, judge whether such a note would help the user pick this topic back up later. If it would:

1. Read `/home/jemag/obsidian/AGENTS.md` and follow its conventions (where the note goes, naming, frontmatter, templates, linking). Check for an existing note on the topic; prefer extending it over creating a duplicate.
2. Propose the note to the user: the target path, whether it is new or an edit, and the full content (or the exact diff for an edit).
3. Write nothing until the user explicitly approves. Apply any changes they ask for and re-confirm if the result differs materially.

If nothing from the session is worth keeping, say so briefly and skip it. Never create notes mid-session; the decisions are not settled yet.
