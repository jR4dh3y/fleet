# Handling private data

## Session audits

Search only the history needed to answer the question. Summarize patterns and counts. Omit transcripts, personal identifiers and session IDs unless an ID is essential for verification. Review the result for private data before sharing.

## Credentials

Use a credential manager or a protected key file. Reference secrets by name. Never print their values or embed them in commands, aliases or repository files. If a credential appears in logs, arrange for rotation.

## Before committing

Review the staged diff for raw exports, environment files, authentication databases and browser profiles. Run `./scripts/check.sh`. The scanner recognizes common credential patterns and cannot establish that a file is safe to publish.

