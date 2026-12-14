#!/bin/bash

set -eu

declare STATUS=${1:-submitted}
declare STATUS=$(echo "$STATUS" | tr A-Z a-z | tr " " -)
declare DAY=${2:-now}
DAY=$(date -d "$DAY" +%Y-%m-%d)
declare BR=${3:-$(git rev-parse --abbrev-ref HEAD)}
declare CO=$(echo "$BR" | sed -En "s|^jobs/[a-z0-9-]+/([a-z0-9-]+)/.*|\1|p")
declare JOB=$(echo "$BR" | sed -En "s|^jobs/[a-z0-9-]+/[a-z0-9-]+/([a-z0-9-]+)/?.*|\1|p")

if [[ -z "$CO" ]]; then
    echo "Unable to parse company from $BR" >&2
    exit 1
fi
if [[ -z "$JOB" ]]; then
    echo "Unable to parse job from $BR" >&2
    exit 1
fi

git branch -m "$BR" "jobs/${STATUS}/${CO}/${JOB}/${DAY}"
