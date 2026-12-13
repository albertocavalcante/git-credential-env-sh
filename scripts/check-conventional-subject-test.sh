#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
checker="$script_dir/check-conventional-subject.sh"
failures=0

accept() {
  name=$1
  subject=$2
  if ! "$checker" --subject "$subject" >/dev/null 2>&1; then
    printf 'expected acceptance: %s (%s)\n' "$name" "$subject" >&2
    failures=$((failures + 1))
  fi
}

reject() {
  name=$1
  subject=$2
  if "$checker" --subject "$subject" >/dev/null 2>&1; then
    printf 'expected rejection: %s (%s)\n' "$name" "$subject" >&2
    failures=$((failures + 1))
  fi
}

accept "unscoped" "fix: reject empty responses"
accept "scoped" "feat(client): add typed options"
accept "compound scope" "ci(github/actions): pin checkout"
accept "unicode description" "docs: explain café identifiers"
accept "72-character boundary" "fix: $(printf '%067d' 0 | tr '0' 'a')"

unicode_67=$(printf '%067d' 0 | sed 's/0/é/g')
unicode_68="${unicode_67}é"
accept "72 Unicode characters" "fix: $unicode_67"
accept "73 Unicode characters" "fix: $unicode_68"
reject "invalid UTF-8" "$(printf 'fix: \377')"

for test_shell in sh bash dash; do
  command -v "$test_shell" >/dev/null 2>&1 || continue
  if ! "$test_shell" "$checker" --subject "fix: $unicode_67" >/dev/null 2>&1; then
    printf 'expected 72-character Unicode acceptance with %s\n' "$test_shell" >&2
    failures=$((failures + 1))
  fi
  if ! "$test_shell" "$checker" --subject "fix: $unicode_68" >/dev/null 2>&1; then
    printf 'expected 73-character Unicode acceptance with %s\n' "$test_shell" >&2
    failures=$((failures + 1))
  fi
done

reject "empty" ""
reject "missing type" "reject empty responses"
reject "unknown type" "change: reject empty responses"
reject "empty scope" "fix(): reject empty responses"
reject "uppercase scope" "fix(Client): reject empty responses"
reject "comma in scope" "fix(client,api): reject empty responses"
accept "unscoped breaking marker" "feat!: reject empty responses"
accept "scoped breaking marker" "feat(api)!: reject empty responses"
reject "misplaced breaking marker" "feat!(api): reject empty responses"
reject "duplicate breaking marker" "feat!!: reject empty responses"
reject "double separator space" "fix:  reject empty responses"
reject "leading whitespace" " fix: reject empty responses"
reject "trailing whitespace" "fix: reject empty responses "
reject "tab" "$(printf 'fix: reject\tempty')"
reject "carriage return" "$(printf 'fix: reject empty\r')"
accept "73 characters" "fix: $(printf '%068d' 0 | tr '0' 'a')"
reject "multiline" "$(printf 'fix: first line\nsecond line')"

tmp_file=$(mktemp "${TMPDIR:-/tmp}/conventional-subject.XXXXXX")
trap 'rm -f "$tmp_file"' EXIT HUP INT TERM
printf '%s\n\n%s\n' "fix(core): parse headers safely" "Reason." >"$tmp_file"
if ! "$checker" --commit-file "$tmp_file" >/dev/null 2>&1; then
  printf 'expected commit file acceptance\n' >&2
  failures=$((failures + 1))
fi
printf '%s\n\n%s\n' "feat(api)!: $unicode_68" "BREAKING CHANGE: migrate callers." >"$tmp_file"
if ! "$checker" --commit-file "$tmp_file" >/dev/null 2>&1; then
  printf 'expected long breaking commit file acceptance\n' >&2
  failures=$((failures + 1))
fi
printf '%s\n' "generated summary" >"$tmp_file"
if "$checker" --commit-file "$tmp_file" >/dev/null 2>&1; then
  printf 'expected commit file rejection\n' >&2
  failures=$((failures + 1))
fi

[ "$failures" -eq 0 ] || exit 1
printf 'conventional subject checks passed\n'
