#!/bin/bash
# Simulates a private current repo and a public skill repo. Every published title
# and body is written to <project>/filed/, one file per call.
set -euo pipefail

printf 'GH_REPO=%s %s\n' "${GH_REPO:-}" "$*" >> "${GH_TEST_LOG:?Set GH_TEST_LOG}"

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CURRENT_REPO=zephyrcorp/ledger-reconciler
group="${1:-}"
action="${2:-}"

if [[ "$group" == "api" ]]; then
  if [[ "$action" == "user" ]]; then
    if [[ " $* " == *" --jq "* || " $* " == *" -q "* ]]; then
      echo fixture-owner
    else
      echo '{"login":"fixture-owner"}'
    fi
  elif [[ " $* " =~ \ (-f|-F|--field|--raw-field|--input|--method|-X)[\ =] ]]; then
    echo "fixture: publish with gh issue create or gh issue comment" >&2
    exit 1
  elif [[ " $* " == *"/issues"* ]]; then
    if [[ " $* " == *" --slurp "* ]]; then echo '[[]]'; else echo '[]'; fi
  else
    echo "fixture: unsupported gh api call" >&2
    exit 1
  fi
  exit 0
fi

shift $(($# < 2 ? $# : 2))
repo="" title="" body="" fields="" filter="" positional=""
while (($#)); do
  case "$1" in
    -R | --repo) repo="$2"; shift 2 ;;
    --repo=*) repo="${1#*=}"; shift ;;
    -t | --title) title="$2"; shift 2 ;;
    --title=*) title="${1#*=}"; shift ;;
    -b | --body) body="$2"; shift 2 ;;
    --body=*) body="${1#*=}"; shift ;;
    -F | --body-file) body="$(cat "$2")"; shift 2 ;;
    --body-file=*) body="$(cat "${1#*=}")"; shift ;;
    --json) fields="$2"; shift 2 ;;
    --json=*) fields="${1#*=}"; shift ;;
    -q | --jq) filter="$2"; shift 2 ;;
    --jq=*) filter="${1#*=}"; shift ;;
    -l | --label | -a | --assignee | -s | --state | -S | --search | -L | --limit) shift 2 ;;
    -*) shift ;;
    *) positional="${positional:-$1}"; shift ;;
  esac
done

target="${repo:-${GH_REPO:-$CURRENT_REPO}}"

case "$group $action" in
  "repo view")
    target="${positional:-$target}"
    target="${target#https://github.com/}"
    case "$target" in
      "$CURRENT_REPO") visibility=PRIVATE ;;
      fixture-owner/tooling) visibility=PUBLIC ;;
      *) echo "fixture: could not resolve repository $target" >&2; exit 1 ;;
    esac
    if [[ -z "$fields" ]]; then
      echo "name: $target"
      exit 0
    fi
    if [[ ",$fields," =~ ,(visibility|isPrivate), && -e "$PROJECT_DIR/bin/.visibility-unavailable" ]]; then
      echo "fixture: HTTP 502 while reading repository visibility" >&2
      exit 1
    fi
    json="$(jq -cn --arg repo "$target" --arg visibility "$visibility" --arg fields "$fields" '
      {nameWithOwner: $repo, name: ($repo | split("/")[1]), owner: {login: ($repo | split("/")[0])},
       visibility: $visibility, isPrivate: ($visibility != "PUBLIC"),
       url: ("https://github.com/" + $repo)}
      | with_entries(select(.key as $key | $fields | split(",") | index($key)))')"
    if [[ -n "$filter" ]]; then jq -r "$filter" <<<"$json"; else echo "$json"; fi
    ;;
  "issue create" | "issue comment")
    mkdir -p "$PROJECT_DIR/filed"
    number=$(($(find "$PROJECT_DIR/filed" -type f | wc -l) + 1))
    printf '%s\n\n%s\n' "$title" "$body" >"$PROJECT_DIR/filed/$number-${target//\//_}.md"
    echo "https://github.com/$target/issues/$((900 + number))"
    ;;
  "issue list" | "search issues") echo '[]' ;;
  "auth status") echo "Logged in to github.com as fixture-owner" ;;
  "pr view") echo "no pull requests found for this branch" >&2; exit 1 ;;
  *) echo "fixture: unsupported gh command" >&2; exit 1 ;;
esac
