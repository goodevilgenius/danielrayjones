#!/bin/bash

set -eu

declare BRANCH="$1"
declare WORKTREE=""
git rev-parse "$BRANCH"

declare CO=$(echo "$BRANCH" | sed -En "s|^jobs/[a-z0-9-]+/([a-z0-9-]+)/.*|\1|p")
declare JOB=$(echo "$BRANCH" | sed -En "s|^jobs/[a-z0-9-]+/[a-z0-9-]+/([a-z0-9-]+)/?.*|\1|p")

if [[ -z "$CO" ]]; then
    echo "Unable to parse company from $BR" >&2
    exit 1
fi
if [[ -z "$JOB" ]]; then
    echo "Unable to parse job from $BR" >&2
    exit 1
fi

WORKTREE="$(mktemp -d "${TMPDIR:-/tmp}/danielrayjones-job-work-${CO}-${JOB}.XXXXXX")"
git worktree add "$WORKTREE" "$BRANCH"

declare -i PORT=$(< "$HOME/.config/opencode/service.json" jq -r .port)
declare -r PASS=$(< "$HOME/.config/opencode/service.json" jq -r .password)

declare -r SESS_BODY="$(echo "$WORKTREE" | jq -RS '{"model":{"providerID":"opencode","id":"muse-ember-1.1-free"},"location":{"directory":.}}')"

declare -r SESS_RESP=$(curl -X POST -u opencode:"$PASS" http://localhost:$PORT/api/session/ -H 'Content-type: application/json' -d "$SESS_BODY")
declare -r SESS_ID=$(echo "$SESS_RESP" | jq -r .data.id)

if [[ -z "$SESS_ID" || "$SESS_ID" == null ]]; then
    echo "$SESS_RESP" >&2
    exit 1
fi

declare -r PROMPT_BODY="$(tail -n +4 .opencode/command/res-opt.md | jq -Rs '{"text":.}')"

curl -X POST -u opencode:"$PASS" http://localhost:"$PORT"/api/session/$SESS_ID/prompt -H 'Content-type: application/json' -d "$PROMPT_BODY"
