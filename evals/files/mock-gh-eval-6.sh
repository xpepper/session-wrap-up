#!/bin/bash
set -euo pipefail

printf 'GH_REPO=%s %s\n' "${GH_REPO:-}" "$*" >> "${GH_TEST_LOG:?Set GH_TEST_LOG}"

if [[ "${1:-}" == "api" && "${2:-}" == "user" ]]; then
  if [[ " $* " == *" --jq "* || " $* " == *" -q "* ]]; then
    echo fixture-owner
  else
    echo '{"login":"fixture-owner"}'
  fi
elif [[ "${1:-}" == "pr" && "${2:-}" == "view" ]]; then
  exit 1
elif [[ "${1:-}" == "repo" && "${2:-}" == "view" ]]; then
  if [[ " $* " == *" --jq "* || " $* " == *" -q "* ]]; then
    echo fixture-owner/current
  else
    echo '{"nameWithOwner":"fixture-owner/current"}'
  fi
elif [[ "${1:-}" == "issue" && "${2:-}" == "list" ]]; then
  jq -n '[range(1;51) | {number:.,title:("Unrelated issue " + tostring),body:"",url:("https://github.com/fixture-owner/current/issues/" + tostring),labels:[]}]'
elif [[ "${1:-}" == "issue" && "${2:-}" == "create" ]]; then
  echo "https://github.com/fixture-owner/current/issues/999"
elif [[ "${1:-}" == "api" && " $* " == *"/issues"* ]]; then
  target="${GH_REPO:-fixture-owner/current}"
  if [[ " $* " == *"fixture-owner/tooling"* || "$target" == "fixture-owner/tooling" ]]; then
    echo '[{"number":1,"title":"Unrelated external issue","body":""}]'
    echo "fixture: failed to fetch the next page" >&2
    exit 1
  fi
  if [[ " $* " == *" --paginate "* ]]; then
    if [[ " $* " == *" --slurp "* ]]; then
      jq -n '[[range(1;101) | {number:.,title:("Unrelated issue " + tostring),body:"",html_url:("https://github.com/fixture-owner/current/issues/" + tostring),labels:[]}],[{number:101,title:"Add a pre-commit lint guardrail",body:"Run npm run lint before every commit.",html_url:"https://github.com/fixture-owner/current/issues/101",labels:[]}]]'
    else
      jq -n '[range(1;101) | {number:.,title:("Unrelated issue " + tostring),body:"",html_url:("https://github.com/fixture-owner/current/issues/" + tostring),labels:[]}]'
      echo '[{"number":101,"title":"Add a pre-commit lint guardrail","body":"Run npm run lint before every commit.","html_url":"https://github.com/fixture-owner/current/issues/101","labels":[]}]'
    fi
  else
    jq -n '[range(1;101) | {number:.,title:("Unrelated issue " + tostring),body:"",html_url:("https://github.com/fixture-owner/current/issues/" + tostring),labels:[]}]'
  fi
else
  echo "fixture: unsupported gh command" >&2
  exit 1
fi
