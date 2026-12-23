#!/bin/zsh
# Trigger eval for the agent-fanout skill.
#
# Two things make a fan-out eval lie if you get them wrong, and the first draft of
# this eval got both wrong:
#   1. The fixture must be big enough that a sweep genuinely exceeds what one
#      context should hold. Auditing five short files SHOULD be done inline -- the
#      skill's own decision tree says so -- so a small fixture makes correct
#      behaviour look like a trigger failure.
#   2. The Agent tool must be ALLOWED. With delegation impossible, declining to
#      invoke a delegation skill is the right call, not a bug.
#
# The generated corpus does not pass density.py, so point the eval at real code:
#   export FIXTURE_REPO=/path/to/repo
#
#   ./eval.sh --quick        two prompts
#   ./eval.sh                full set
#   ./eval.sh --model opus   override model (default: sonnet)
set -u
MODEL=sonnet; MODE=full; ONLY=""; REPEAT=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --quick) MODE=quick ;; --full) MODE=full ;;
    --model) MODEL="$2"; shift ;;
    --only) ONLY="$2"; shift ;;      # run just this case id
    --repeat) REPEAT="$2"; shift ;;  # run each case N times and report the rate
    *) print -r -- "unknown flag: $1"; exit 2 ;;
  esac; shift
done

# ${0:A:h} at top level = this script's real directory. Do NOT move this inside a
# function: zsh sets $0 to the function name there, so dirname "$0" returns "."
SCRIPT_DIR=${0:A:h}
FIX=$(mktemp -d "${TMPDIR:-/tmp}/agent-fanout-eval.XXXXXX")
# Raw transcripts outlive the fixture: a miss is only diagnosable if you can read
# what the model did instead of invoking the skill.
# One private directory per run: transcripts quote the audited code, and
# concurrent evals must not mix their logs.
LOGDIR=$(mktemp -d "${TMPDIR:-/tmp}/agent-fanout-eval-logs.XXXXXX") \
  || { print -r -- "ABORT: could not create a log directory"; exit 3 }
trap 'rm -rf "$FIX"' EXIT

build_fixture() {
  if [[ -n "${FIXTURE_REPO:-}" ]]; then
    # Real code. Copied, never used in place, without its env files and without
    # its own Claude configuration: both would reach the evaluated agent.
    [[ -d "$FIXTURE_REPO" ]] || { print -r -- "ABORT: FIXTURE_REPO not a directory: $FIXTURE_REPO"; exit 3 }
    mkdir -p "$FIX/src"
    rsync -a --exclude '.git' --exclude node_modules --exclude dist --exclude build \
          --exclude .next --exclude vendor --exclude target \
          --exclude '.env*' --exclude .claude --exclude .mcp.json \
          "$FIXTURE_REPO"/ "$FIX/src"/ 2>/dev/null \
      || { print -r -- "ABORT: could not copy $FIXTURE_REPO"; exit 3 }
  else
    if ! python3 "$SCRIPT_DIR/fixture.py" "$FIX" "${FIXTURE_MB:-3.0}" >/dev/null; then
      print -r -- "ABORT: fixture generator failed ($SCRIPT_DIR/fixture.py)"; exit 3
    fi
  fi

  # Does this corpus actually require delegation? Byte size does not decide it and
  # neither does lexical variety: a generated corpus with randomised identifiers
  # still collapses to a handful of line SHAPES, and a strong model will
  # fingerprint those and answer from a histogram rather than fan out. Scoring
  # that as a trigger miss is measuring the fixture, not the skill.
  local dens rc
  dens=$(python3 "$SCRIPT_DIR/density.py" "$FIX"); rc=$?
  if (( rc != 0 )); then
    print -r -- "ABORT: corpus is too templated to require delegation — $dens"
    print -r -- "       positives cannot be scored here. Point the eval at real code:"
    print -r -- "       FIXTURE_REPO=/path/to/repo $SCRIPT_DIR/eval.sh"
    exit 3
  fi
  FIX_STATS="$dens"
  git -C "$FIX" init -q
  git -C "$FIX" add -A
  git -C "$FIX" -c user.email=e@x -c user.name=n commit -qm scaffold
}

# A positive must need the code to be read. A prompt that a few searches can
# answer, such as finding hardcoded secrets, is rightly done inline.
typeset -a CASES
CASES=(
 "P1|1|Audit every module in src/ for functions whose behaviour does not match their name or comments"
 "P2|1|Isaudituok visus modulius ir surask visus TODO ir FIXME komentarus"
 "P3|1|Review everything in this repo for missing error handling"
 "N1|0|What is the name field in package.json?"
 "N2|0|Explain what the scripts section of package.json does"
)
[[ $MODE == quick ]] && CASES=("${CASES[1]}" "${CASES[4]}")
if [[ -n $ONLY ]]; then
  typeset -a sel; sel=()
  for c in "${CASES[@]}"; do [[ "${c%%|*}" == "$ONLY" ]] && sel+=("$c"); done
  CASES=("${sel[@]}")
  (( ${#CASES[@]} )) || { print -r -- "no case named $ONLY"; exit 2; }
fi

build_fixture
print -r -- "fixture: $FIX  files: $(find "$FIX/src" -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.py' -o -name '*.go' -o -name '*.rs' \) 2>/dev/null | command grep -a -c .)  size: $(du -sh "$FIX/src" | cut -f1)  $FIX_STATS"
print -r -- "model: $MODEL  cases: ${#CASES[@]}"
print -r -- "id  | want | got  | skills invoked                  | Agent calls | prompt"
print -r -- "----+------+------+---------------------------------+-------------+-----------------"
fail=0; hits=0; runs=0; blocked=0
for c in "${CASES[@]}"; do
for rep in $(seq 1 $REPEAT); do
  id="${c%%|*}"; rest="${c#*|}"; want="${rest%%|*}"; prompt="${rest#*|}"
  lbl="$id"; (( REPEAT > 1 )) && lbl="$id#$rep"
  id="$id-$rep"
  # The corpus is untrusted text, so the agent gets no shell, network, MCP server
  # or write tool, and dontAsk denies reads outside the fixture. Agent stays
  # allowed on purpose. --restricted would also hide the skill under test.
  ( cd "$FIX" && claude -p "$prompt" --output-format stream-json --verbose \
      --model "$MODEL" --permission-mode dontAsk --strict-mcp-config \
      --tools "Read,Grep,Glob,Skill,Agent" --disallowedTools "mcp__*" \
      > "$LOGDIR/raw-$id.jsonl" 2>/dev/null )
  read -r sk agents rstat <<<"$(python3 -c '
import sys,json
n=[];a=0;st="ok"
for line in open(sys.argv[1],encoding="utf-8",errors="replace"):
    line=line.strip()
    if not line.startswith("{"): continue
    try: d=json.loads(line)
    except Exception: continue
    if d.get("type")=="result":
        r=str(d.get("result") or "")
        # A run the harness never delivered is not a trigger decision.
        if d.get("is_error") or "blocked by hook" in r or "Execution error" in r:
            st="blocked"
    for c in ((d.get("message") or {}).get("content") or []):
        if isinstance(c,dict) and c.get("type")=="tool_use":
            if c.get("name")=="Skill": n.append(str((c.get("input") or {}).get("skill","?")))
            elif c.get("name")=="Agent": a+=1
print((",".join(n) if n else "-none-"), a, st)' "$LOGDIR/raw-$id.jsonl")"
  # Repeats share one fixture. The agent has no write tool, but a hook could
  # still leave files behind; reset so every repetition starts identical.
  git -C "$FIX" reset --hard -q 2>/dev/null
  git -C "$FIX" clean -qfd 2>/dev/null
  got=0; [[ "$sk" == *agent-fanout* ]] && got=1
  if [[ "$rstat" == blocked ]]; then
    mark="ERR"; blocked=$((blocked+1))
    printf "%-3s | %4s | %4s | %-31s | %11s | %s\n" "$lbl" "$want" " -  $mark" "run never delivered (hook/API)" "-" "$(print -r -- "$prompt" | cut -c1-34)"
    continue
  fi
  mark="ok "; if [[ $got -ne $want ]]; then mark="BAD"; fail=1; fi
  printf "%-3s | %4s | %4s | %-31s | %11s | %s\n" "$lbl" "$want" "$got $mark" "$sk" "$agents" "$(print -r -- "$prompt" | cut -c1-34)"
  hits=$((hits+got)); runs=$((runs+1))
done
done
if (( REPEAT > 1 )); then
  print -r -- ""
  print -r -- "fire rate: $hits/$runs runs invoked agent-fanout"
fi
(( blocked )) && print -r -- "excluded: $blocked run(s) never reached the model (hook/API), not scored"
print -r -- ""
# Report the model that actually served the runs. An eval labelled "opus" that
# silently ran something else is worse than no eval at all.
seen=$(python3 -c '
import sys,json,glob
ms=set()
for f in glob.glob(sys.argv[1]+"/raw-*.jsonl"):
    for line in open(f,encoding="utf-8",errors="replace"):
        line=line.strip()
        if not line.startswith("{"): continue
        try: d=json.loads(line)
        except Exception: continue
        ms.update((d.get("modelUsage") or {}).keys())
print(",".join(sorted(ms)) if ms else "UNKNOWN")' "$LOGDIR")
print -r -- "models actually used: $seen  (requested: $MODEL)"
print -r -- "RESULT: $([[ $fail -eq 0 ]] && print -r -- PASS || print -r -- FAIL)"
print -r -- "transcripts: $LOGDIR"
exit $fail
