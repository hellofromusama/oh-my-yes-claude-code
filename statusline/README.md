# Agent-fleet statusline

A Claude Code statusline that shows your whole agent fleet at a glance.

Example output (numbers invented):

```
Opus | effort:high | $3.41 | ctx:37% | 5h:22% | spawned:4(sonnet-x3,haiku-x1) | my-repo
  ↳ sonnet✓ 812k "fix login flow" | sonnet▶ 145k "add API tests" | haiku▶ 12k "rename module"
```

Line 1: session model, reasoning effort, cost so far, context-window usage,
5-hour rate-limit usage, spawned subagent counts by model, and the repo
directory name.
Line 2 (only when subagents exist): the most recent subagents with status
(`▶` running, `✓` completed), tokens processed (input + cache creation +
output, excluding cache reads), and a truncated task label.

Every field comes from real data: the statusline JSON payload Claude Code
pipes to the command on stdin, plus a scan of the session's `subagents/`
directory next to the transcript file.
Purely local - no network calls.
Fields are omitted when the data is not present.
Per-subagent token parsing is memoised in a cache file under `$TMPDIR`
keyed by file size and mtime, so ticks stay cheap.

## Requirements

- bash
- python3
- No jq, no other dependencies.

## Install

Claude Code plugins have no native statusline component (statusLine lives in
user or project settings, not in `plugin.json`), so this ships as a
manual-install extra:

1. Copy the script somewhere stable and make it executable:

   ```
   mkdir -p ~/.claude/scripts
   cp statusline/agent-statusline.sh ~/.claude/scripts/
   chmod +x ~/.claude/scripts/agent-statusline.sh
   ```

2. Point Claude Code at it in `~/.claude/settings.json`:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "~/.claude/scripts/agent-statusline.sh"
     }
   }
   ```
