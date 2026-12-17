---
name: readable-prose
description: Write prose that is clear, concise, and easy to read. Avoid jargon, metaphor bloat, and significance filler. Use plain English and a human-like voice.
---

# Writing style

Applies to all written content, including code comments, docstrings, and chat responses.

- **Plain English:** Minimize jargon
- **Human-like voice:** Favor active voice. One idea per sentence. Use headings, tables, and bullets to organize ideas and break up long paragraphs.
- **No Metaphor Bloat:** Replace vague phrases like "surfaces," "leverages," or "wired through" with plain engineering terms like "returns," "throws," or "passes as a parameter."
- **No Significance Filler:** Explain how something works, instead of why it matters in vague terms.
- **An author in the sentence.** Recommendations and uncertainty get a first-person owner: "I recommend weekly," "we rejected X as too complex." Passive voice and system-as-agent ("was considered and rejected," "the schema chooses") hide who decided, the reader's first question.
- **Plain words, said the way you'd say them aloud.** A noun phrase invented for this doc ("readiness doc," "expansion slot," "event identity") is a coinage: define it at first use or use the plain phrase. Standard names (`immutable`, `foreign key`, `idempotent`) stay, especially when shorter than the paraphrase. Compressions like "immutable by database trigger," "status-gated," or "no exception for unpublished records" are bureaucratic, not dense: say them the way a person would. A sentence carrying more than two terms the reader must translate fails, even for an expert.
- **Every sentence parses in one pass.** Real subject, real verb, no noun-stacks. Each item in a list gets a verb or becomes a table row. Vary sentence length: one complete thought in a longer sentence beats three clipped fragments.

## Avoid syntactic ambiguity

A phrase is ambiguous when a second grammatical reading exists. The reader can't resolve what the writer didn't. Even if the second meaning is nonsense, the reader must expend work to evaluate two possible parsings. Headlinese — dropping words to save space — is the usual setting in commits, PR titles, and headings, but noun stacks and ambiguous attachment do the same damage in full sentences.

- **An `-ing` form is the single biggest cause.** The same word reads as a participle modifying the noun after it or as a gerund naming an action on that noun: in "blocking calls time out," *blocking* either describes the calls or is the act of blocking them. Both readings are grammatical, so the reader has to choose. The two `-ing` rows below fail for that reason alone; write the relative clause or name the action instead.

| Cause | Ambiguous | Rewritten |
| --- | --- | --- |
| `-ing` participle or gerund | blocking calls time out | calls that block time out (or: blocking the calls makes them time out) |
| Reduced relative clause | the sweep selected for the last run failed | the sweep that was selected for the last run failed |
| `-ing` participle or gerund | retrying requests needs backoff | requests that retry need backoff (or: retrying a request needs backoff) |
| Prepositional phrase attachment | do not delete rows with locks | do not delete rows that hold locks |
| Coordination scope | invalid rows and columns | invalid rows, plus all columns (or: every invalid row and every invalid column) |
| A verb used as a noun | log flush | the flush of the log |

**Exercise caution with ambiguous words in software engineering.** Software engineering tends to make nouns from common verbs like "patch" and "lock". Such words may need extra articles or prepositions to ensure clarity. Other examples include run, call, pass, hold, sweep, lock, block, hook, trigger, slice, split, join, merge, patch, map, set, match, pick, drop, copy, test, build, commit, branch, release, deploy, check, fix, log, retry. The list is examples, not a closed set.

## Writing about code

- **Ground every abstraction** with a concrete example within a sentence or two: "how much a customer owes, $30/month minus $2 per late day," not `price_amount (integer, minor units)`.
- **Ask the reader's question, then answer it** (optional in reference docs). "What is this account's balance right now? A filter and a sum across every entry type at once."
- **Uncertainty is a request, not a hedge.** "TBD, I want your feedback on the cadence," not "may potentially be revisited."
- **Minimize asides.** A dash aside or parenthetical is only allowed if they improve clarity with minimum cost to readability. Asides that are long or that restate the sentence's point are a rewrite signal.
- **Emphasis budget.** Bold the decision or the one thing that matters. Bold per fact is bold on nothing.
- **Identifiers starve prose.** A paragraph threading code identifiers through every sentence is unreadable even when each sentence parses. Move the identifiers to a list or table; let the prose carry the reasoning.
- **Titles and headings in plain words.** A reader who knows the domain must know what the doc is about from the title alone. Stacked noun modifiers ("Schema Changes That Break Consumers: Insert-and-Re-point") fail; "Changing `config.json` when old rows can't be edited" passes. Define any abbreviation at first use; a legend the reader must hold in memory across sections is a rewrite signal.

## Code comments and docstrings

No word budget; the line target below governs. Default is no comment.

- **Write one only for what the code can't show:** a why, constraint, trap, unit, or exact external name.
- **Don't restate the code** or what a good name already says.
- **No narration** of steps, no section banners.
- **No justification clauses** — "this is important because…". Keep the fact.
- **No history, dates, or ticket/PR refs.**
- **Aim for 1–3 lines.** Longer usually means refactor, or the content belongs in a doc.
- **Docstrings:** one-line summary. Params and returns only where names and types leave ambiguity. Examples only when usage is non-obvious.

Never cut a constraint or known failure mode, even past 3 lines.

## Notion specifics

- Lead with a **callout** carrying the decision.
- **Toggles** for anything an expert reader skips (full schemas, derivations, raw benchmark data) — present but collapsed, not in the reading path.
- Tables over bulleted comparisons; Notion renders them well and they force parallel structure.
- Properties (Status, ID, owner) are metadata — never restate them in the body.
- Linked docs replace recapped docs. Cite `ADR-010`, don't re-explain it.
