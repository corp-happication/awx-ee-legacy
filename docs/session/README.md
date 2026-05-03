# Session Log Workflow

Use one markdown file per work session.

## Naming
`YYYY-MM-DD-hhmm-short-description.md`

## Template

```/dev/null/session-template.md#L1-15
# Session Title
- Status: in_progress | done | blocked
- Summary: one-line purpose
- Related task: optional TASK.md milestone

## Plan
- Item 1
- Item 2

## Log
- Started work.
- Added details as the session progressed.

## Outcome
- Result summary
- Follow-up items
```

## Rules
1. Set `docs/session/.current_session` to the active session filename while work is in progress.
2. Append meaningful progress updates as work advances.
3. When the session finishes, mark status and clear `docs/session/.current_session`.
