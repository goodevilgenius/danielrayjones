#!/bin/bash

set -eu

declare CO=""
declare JOB=""
declare URL=""
declare LI_URL=""
declare COMMIT="📖 Add job description for "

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
git checkout -b "jobs/in-prog/${CO}/${JOB}" prod

if [[ -z "$URL" ]]; then
    echo "Missing url" >&2
    exit 1
fi

echo "$URL" > job.url
git add job.url

if [[ -n "$LI_URL" ]]; then
    echo "$LI_URL" > job.li.url
    git add job.li.url
fi

echo "Recording job description"
declare TMP=$(mktemp)
cat > $TMP

if (( $(wc -c < $TMP) == 0 )); then
    echo "Missing job description" >&2
    exit 1
fi

cat $TMP > job-description.txt
git add job-description.txt
rm $TMP

git commit -m "$COMMIT"
