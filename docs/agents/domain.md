# Domain docs

## Read before exploring domain behavior

Read `GLOSSARY.md` at the repository root and relevant decisions in `docs/adr/`.
If they do not exist, proceed silently. Create them lazily through domain modeling
when a term or decision is resolved, rather than scaffolding empty documents.
Also follow the existing architecture and task guides linked from `AGENTS.md`.

## Layout and usage

This fork uses a single context: root `GLOSSARY.md` and `docs/adr/NNNN-title.md`.
Use the glossary's terms in tickets, tests and proposals. Surface conflicts with
an existing ADR explicitly before proposing a different decision.
