#!/bin/sh
set -eu

fail() {
  printf '%s\n' "conventional subject check failed: $1" >&2
  exit 1
}

if [ "$#" -ne 2 ]; then
  fail "usage: $0 --subject <subject> | --commit-file <path>"
fi

case "$1" in
  --subject)
    subject=$2
    ;;
  --commit-file)
    [ -f "$2" ] || fail "commit message file does not exist: $2"
    subject=$(sed -n '1p' "$2")
    ;;
  *)
    fail "usage: $0 --subject <subject> | --commit-file <path>"
    ;;
esac

case "$subject" in
  *'
'*)
    fail "the subject must be exactly one line"
    ;;
esac

[ -n "$subject" ] || fail "the subject is empty"

if printf '%s\n' "$subject" | LC_ALL=C grep -q '[[:cntrl:]]'; then
  fail "the subject must not contain control characters"
fi

if ! printf '%s' "$subject" | iconv -f UTF-8 -t UTF-8 >/dev/null 2>&1; then
  fail "the subject must be valid UTF-8"
fi

pattern='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9][a-z0-9._/-]*\))?!?: [^[:space:]](.*[^[:space:]])?$'
if ! printf '%s\n' "$subject" | grep -Eq "$pattern"; then
  fail "expected type(scope): description with an allowed lowercase type and scope; an optional ! marker may follow the type or scope"
fi
