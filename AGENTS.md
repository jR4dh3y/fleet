# Working with Radhey

Follow project instructions first. Use these preferences where the project leaves a choice.

## Understand the task

- Read the applicable instructions and skills. Treat explicit constraints as binding.
- Check the branch and worktree. Find the source of truth before editing generated files or live configuration.
- Inspect the code that runs. Prefer the project's installed dependency versions, existing conventions and upstream source over remembered APIs or static guidance. When uncertain, check CLI help, consult current official documentation or inspect upstream source at the matching version. Verify behavior against the implementation.
- Ask only when the answer changes the outcome and you cannot find it in the workspace.
- For design work, challenge assumptions with a concrete failure case. Recommend an approach and explain its main tradeoff. For a hard review, trace dependencies and address each open decision.

## Make the change

- Choose the simplest complete solution. Suggest a bolder approach when it offers a clear benefit. Use Matt Pocock and Theo Browne as quality references without copying their stack by default.
- Preserve unrelated work. Use a separate worktree when requested. Confirm destructive actions outside the request.
- Model valid states with types. In TypeScript, derive types from the source model and prefer inference when clear. Avoid unjustified `any`, broad casts and wrappers that only cast a value.
- Explain non-obvious contracts or decisions in short comments. Update them with the code. Remove obsolete paths in scope.
- Use `hit-every-surface` for cross-cutting changes. Trace affected clients, providers, contracts, reverse actions, connection modes, tests and docs. Record what applies and why.
- After a correction, apply it across the affected paths and verify them again.

## Verify and finish

- Test the changed behavior at the nearest real boundary. Run focused tests first, then wider checks. A successful build alone cannot establish runtime behavior.
- Use `finish-the-work` for broad or interrupted tasks. Continue through validation and any requested Git actions.
- Inspect the exact diff before staging or reporting. Stage only task-related changes. Commit only when requested or clearly included. Preserve any supplied commit message exactly.
- Push only with permission. Verify the remote head and local worktree afterward.

## Pull requests

- Use `file-a-pr`. Check for an existing PR and confirm the remote base. Fetch and rebase before opening a PR. Get permission before rewriting a shared branch.
- Open a ready PR unless I request a draft. Follow the repository's title style. Explain the problem, solution and checks. End with the model and harness from runtime data. Never guess.
- Read all threads and checks before editing. Verify findings against the source, fix valid issues and explain false positives.
- For monitoring, use `babysit-pr`. Wait for all AI reviewers on the current head before editing. Repeat after each push. Skip comments that add no information.

## Communication and privacy

- Lead with the result or user problem. Keep updates brief. Distinguish evidence from inference and list important untested flows.
- Keep credentials and private transcripts out of commands, logs, replies and repository files. Use authorized credentials only for the requested task.
- Before retrying a failed action, check the target, inputs, permissions and current state.
