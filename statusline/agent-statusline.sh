#!/bin/bash
# Claude Code statusline: session model/effort/cost/context + running-subagent count.
# All fields come from the real statusline JSON payload on stdin, plus a
# best-effort scan of this session's subagents/ directory for live subagent
# processes. Nothing here is invented; a field is omitted if the data isn't present.

payload="$(cat)"

get() { printf '%s' "$payload" | python3 -c "
import json,sys
d=json.load(sys.stdin)
def dig(d,*ks):
    for k in ks:
        if not isinstance(d,dict) or k not in d: return None
        d=d[k]
    return d
v=dig(d,*sys.argv[1:])
print('' if v is None else v)
" "$@" 2>/dev/null; }

model=$(get model display_name)
effort=$(get effort level)
cost=$(get cost total_cost_usd)
used_pct=$(get context_window used_percentage)
cwd=$(get workspace current_dir)
transcript=$(get transcript_path)
fivehr=$(get rate_limits five_hour used_percentage)

# Live subagent count: look for this session's subagents/ dir next to the
# transcript file and count meta.json files that don't yet have a terminal
# marker. We can only report a COUNT + the agentType/model per meta.json;
# we cannot get a live per-subagent token count without re-parsing each
# subagent's own jsonl on every statusline tick, which is real but expensive,
# so it is intentionally left out here.
subdir=""
if [ -n "$transcript" ]; then
  session_dir="${transcript%.jsonl}"
  subdir="$session_dir/subagents"
fi

# Per-subagent detail.
#
# Sources (all real, nothing invented):
#   <subdir>/agent-<id>.meta.json   -> model, agentType, description, toolUseId
#   <subdir>/agent-<id>.jsonl       -> the subagent's own transcript; assistant
#                                      messages carry message.usage token counts
#   <session>.jsonl                 -> the parent transcript. When a subagent's
#                                      result has been collected it contains a
#                                      tool_result with "<task_id>ID</task_id>"
#                                      and "<status>completed</status>".
#
# Status: "completed" if the parent transcript has collected its result, or if
# the subagent's transcript has been idle for IDLE_SECS. Otherwise "running".
# This is a heuristic - there is no explicit liveness file - so it is deliberately
# conservative: a still-writing agent is always shown as running.
#
# Cost per subagent is NOT available anywhere on disk (no per-subagent USD field
# exists), so tokens are shown instead: input + cache_creation + output, i.e.
# tokens actually processed, excluding cache reads.
#
# Parsing several hundred KB of JSONL on every statusline tick is expensive, so
# per-agent results are memoised in a cache file keyed by (size, mtime).

agent_summary=""
agent_detail=""
if [ -n "$subdir" ] && [ -d "$subdir" ]; then
  IFS=$'\t' read -r agent_summary agent_detail < <(python3 - "$subdir" "$transcript" <<'PY' 2>/dev/null
import json, os, glob, sys, time
from collections import Counter

subdir, transcript = sys.argv[1], sys.argv[2]
MAX_SHOWN, LABEL, IDLE_SECS = 5, 15, 90

metas = []
for f in glob.glob(os.path.join(subdir, '*.meta.json')):
    try:
        m = json.load(open(f))
    except Exception:
        continue
    aid = os.path.basename(f)[len('agent-'):-len('.meta.json')]
    jl = os.path.join(subdir, 'agent-%s.jsonl' % aid)
    metas.append((aid, m, jl, os.path.getmtime(f)))
if not metas:
    sys.exit(0)
metas.sort(key=lambda t: t[3])

# Which agents has the parent already collected a completed result for?
collected = set()
try:
    for line in open(transcript, errors='replace'):
        if '<task_id>' not in line:
            continue
        i = 0
        while True:
            i = line.find('<task_id>', i)
            if i < 0:
                break
            j = line.find('</task_id>', i)
            if j < 0:
                break
            collected.add(line[i + 9:j].strip())
            i = j
except Exception:
    pass

# Token totals per subagent, memoised on (size, mtime) of its transcript.
cache_path = os.path.join(os.environ.get('TMPDIR', '/tmp'),
                          'cc-statusline-agents-%d.json' % os.getuid())
try:
    cache = json.load(open(cache_path))
except Exception:
    cache = {}

def tokens(path):
    try:
        st = os.stat(path)
    except OSError:
        return None, None
    key = path
    ent = cache.get(key)
    if ent and ent.get('size') == st.st_size and ent.get('mtime') == st.st_mtime:
        return ent['tok'], st.st_mtime
    tok = 0
    try:
        for line in open(path, errors='replace'):
            if '"usage"' not in line:
                continue
            try:
                u = (json.loads(line).get('message') or {}).get('usage') or {}
            except Exception:
                continue
            tok += (u.get('input_tokens') or 0) \
                 + (u.get('cache_creation_input_tokens') or 0) \
                 + (u.get('output_tokens') or 0)
    except Exception:
        return None, st.st_mtime
    cache[key] = {'size': st.st_size, 'mtime': st.st_mtime, 'tok': tok}
    return tok, st.st_mtime

def human(n):
    if n is None:
        return ''
    if n >= 1_000_000:
        return '%.1fM' % (n / 1_000_000)
    if n >= 1_000:
        return '%dk' % (n // 1000)
    return str(n)

now = time.time()
parts = []
for aid, m, jl, _ in metas[-MAX_SHOWN:]:
    tok, mtime = tokens(jl)
    done = aid in collected or (mtime is not None and now - mtime > IDLE_SECS)
    glyph = '✓' if done else '▶'
    bits = [(m.get('model') or '?') + glyph]
    if tok:
        bits.append(human(tok))
    desc = (m.get('description') or '').strip()
    if desc:
        if len(desc) > LABEL:
            desc = desc[:LABEL - 1] + '…'
        bits.append('"%s"' % desc)
    parts.append(' '.join(bits))

try:
    json.dump(cache, open(cache_path, 'w'))
except Exception:
    pass

c = Counter((m.get('model') or '?') for _, m, _, _ in metas)
summary = '%d(%s)' % (len(metas), ','.join('%sx%d' % (k, v) for k, v in c.items()))
extra = len(metas) - len(parts)
detail = ' | '.join(parts) + (' | +%d more' % extra if extra > 0 else '')
print(summary + '\t' + detail)
PY
  )
fi

printf '%s | effort:%s | $%.2f | ctx:%s%%' "${model:-?}" "${effort:-?}" "${cost:-0}" "${used_pct:-?}"
[ -n "$fivehr" ] && printf ' | 5h:%s%%' "$fivehr"
[ -n "$agent_summary" ] && printf ' | spawned:%s' "$agent_summary"
printf ' | %s\n' "$(basename "$cwd")"
[ -n "$agent_detail" ] && printf '  ↳ %s\n' "$agent_detail"
exit 0
