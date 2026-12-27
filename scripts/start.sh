#!/bin/bash

set -eu

declare CO=""
declare JOB=""
declare URL=""
declare LI_URL=""
declare COMMIT="📖 Add job description for "
declare BRANCH=""
declare WORKTREE=""
declare DESCFILE=""
declare BRANCH_CREATED=false
declare COMMITTED=false

cleanup() {
    if [[ -n "$WORKTREE" ]]; then
        git worktree remove --force "$WORKTREE" 2>/dev/null || rm -rf "$WORKTREE"
        git worktree prune 2>/dev/null || true
    fi
    if [[ "$BRANCH_CREATED" == true && "$COMMITTED" != true ]]; then
        git branch -D "$BRANCH" 2>/dev/null || true
    fi
    if [[ -n "$DESCFILE" ]]; then
        rm -f "$DESCFILE"
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

fnc=set_co

set_co() {
    CO="$1"
    fnc=set_job
}

set_job() {
    JOB="$1"
    fnc=set_url
}

set_url() {
    URL="$1"
    fnc=noop
}

noop() {
    true
}

while (( $# > 0 )); do
    case "$1" in
        --li|-l)
            shift
            LI_URL="$1"
            ;;
        *) $fnc "$1" ;;
    esac
    shift
done

if [[ -z "$CO" ]]; then
    read -p "Company name? " CO
fi
if [[ -z "$CO" ]]; then
    echo "Missing company name" >&2
    exit 1
fi

if [[ -z "$JOB" ]]; then
    read -p "Job title? " JOB
fi
if [[ -z "$JOB" ]]; then
    echo "Missing job title" >&2
    exit 1
fi

if [[ -z "$URL" ]]; then
    read -p "url? " URL
fi

slugify() {
    echo "$1" | tr A-Z a-z | tr " " - | sed -E -e 's/[^a-z0-9-]+/-/g' -e 's/^-+//' -e 's/-+$//' -e 's/-+/-/g'
}

COMMIT+="$JOB at $CO"
CO="$(slugify "$CO")"
JOB="$(slugify "$JOB")"
BRANCH="jobs/in-prog/${CO}/${JOB}"

if [[ -z "$URL" ]]; then
    echo "Missing url" >&2
    exit 1
fi

echo "Recording job description"
DESCFILE="$(mktemp)"
cat > "$DESCFILE"

if (( $(wc -c < "$DESCFILE") == 0 )); then
    echo "Missing job description" >&2
    exit 1
fi

WORKTREE="$(mktemp -d "${TMPDIR:-/tmp}/danielrayjones-job-start.XXXXXX")"
git worktree add -b "$BRANCH" "$WORKTREE" prod
BRANCH_CREATED=true

echo "$URL" > "$WORKTREE/job.url"
git -C "$WORKTREE" add job.url

if [[ -n "$LI_URL" ]]; then
    echo "$LI_URL" > "$WORKTREE/job.li.url"
    git -C "$WORKTREE" add job.li.url
fi

cat "$DESCFILE" > "$WORKTREE/job-description.txt"
git -C "$WORKTREE" add job-description.txt

git -C "$WORKTREE" commit -m "$COMMIT"
COMMITTED=true

echo "Created $BRANCH branch (temporary worktree removed)"
