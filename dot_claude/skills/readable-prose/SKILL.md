---
name: readable-prose
description: Write prose that is clear, concise, and easy to read. Avoid jargon, metaphor bloat, and significance filler. Use plain English and a human-like voice.
---

# Writing style

Applies to all written content, including code comments, docstrings, and chat responses. 

- **Plain English:** Minimize jargon
- **Human-like voice:** Favor active voice. One idea per sentence. Use headings, tables, and bullets to organize ideas and break up long paragraphs.
- **No Metaphor Bloat:** Replace vague phrases like "surfaces," "leverages," or "wired through" with plain engineering terms like "returns," "throws," or "passes as a parameter.
- **No Significance Filler:** Explain how something works, instead of why it matters in vague terms.
- **An author in the sentence.** Recommendations and uncertainty get a first-person owner: "I recommend weekly," "we rejected X as too complex." Passive voice and system-as-agent ("was considered and rejected," "the schema chooses") hide who decided, the reader's first question.
- **Plain words, said the way you'd say them aloud.** A noun phrase invented for this doc ("readiness doc," "expansion slot," "event identity") is a coinage: define it at first use or use the plain phrase. Standard names (`immutable`, `foreign key`, `idempotent`) stay, especially when shorter than the paraphrase. Compressions like "immutable by database trigger," "status-gated," or "no exception for unpublished records" are bureaucratic, not dense: say them the way a person would. A sentence carrying more than two terms the reader must translate fails, even for an expert.
- **Every sentence parses in one pass.** Real subject, real verb, no noun-stacks. Each item in a list gets a verb or becomes a table row. Vary sentence length: one complete thought in a longer sentence beats three clipped fragments.
- **Exercise caution with ambiguous words in software engineering.** Software engineering tends to make nouns from common verbs like "patch" and "lock". Such words may need extra articles or prepositions to ensure clarity. Other examples include run, call, pass, sweep, yield, hold, lock, block, hook, trigger, trap, spawn, fork, slice, split, join, merge, patch, map, set, match, pick, drop, swap, copy, clone, cast, wrap, build, commit, branch, tag, release, deploy, fix, check, test, ship, flush, sync, ping, fetch, dump, log, trace, probe, drain, limit, burst, retry, fallback, render, paint, click, drag, mount, update, view, change, reset.


## Avoid Telegraphic "Headlinese"
Avoid dropping function words, using participial phrases, or stacking nouns. This applies even in brief forms like commits, PR titles, and doc headings.

1. **Never use a participle where it might be confused with a verb.** "Threads that hold locks" is clear; "threads holding locks" is ambiguous because both threads and holding might be verbs.
2. **Restore function words:** Always include articles (*the, a, an*) and prepositions (*of, for, in*). Never drop them to save space.
3. **Use explicit relative clauses:** Prefer *that* / *which* over reduced participial phrases (*-ing*).
4. **Unpack noun stacks:** Avoid stacking 3 or more nouns/modifiers together (especially zero-derived verbs like *run, pick, slice, hold, sweep*). Break them up with prepositions or relative clauses.

- **Avoid:** "sweep holding lock semantics" / "slices matching pick criteria"
- **Use:** "the sweep that holds the lock semantics" / "the slices that match the pick criteria"


## Writing about code

- **Ground every abstraction** with a concrete example within a sentence or two: "how much a customer owes, $30/month minus $2 per late day," not `price_amount (integer, minor units)`.
- **Ask the reader's question, then answer it** (optional in reference docs). "What is this account's balance right now? A filter and a sum across every entry type at once."
- **Uncertainty is a request, not a hedge.** "TBD, I want your feedback on the cadence," not "may potentially be revisited."
- **Minimize Asides**- A dash aside or parenthetical is only allowed if they improve clarity with minimum cost to readability. Asides that are long or that restate the sentence's point are a rewrite signal.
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
