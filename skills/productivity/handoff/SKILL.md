---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

# Hand off the session

Write a document summarising this conversation so a fresh agent can continue the work. An
argument says what the next session will focus on: tailor the document to it.

- Save it in the project's temporary folder: the top-level `tmp`, else `temp` or
  `temporary`; if none exists, create `tmp` at the project root. Never the OS temp directory.
- The folder is gitignored: if the root `.gitignore` does not ignore it, add an entry for
  it, such as `tmp/`, creating the file if there is none.
- Reference what other artifacts hold (PRDs, plans, ADRs, issues, commits, diffs) by path or
  URL instead of repeating it.
- Include a "Suggested skills" section: the skills the next agent should invoke.
- Redact any sensitive information, such as API keys, passwords or personally identifiable
  information.
