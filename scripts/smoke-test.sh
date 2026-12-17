#!/bin/sh
set -eu

docker=${DOCKER:-docker}
image=${1:?usage: smoke-test.sh IMAGE}
fixtures="$(CDPATH='' cd -- "$(dirname -- "$0")/../tests/fixtures" && pwd)"

# Mustache parses option flags only when stdin is a terminal.
version=$("$docker" run --rm --network none -t "$image" --version)
case "$version" in
  'Mustache v'*) printf '%s\n' "$version" | tr -d '\r' ;;
  *) printf 'Unexpected Mustache version output: %s\n' "$version" >&2; exit 1 ;;
esac

rendered=$(printf '%s\n' '{"name":"World"}' |
  "$docker" run --rm --network none -i \
    --mount "type=bind,src=$fixtures,dst=/fixtures,readonly" \
    "$image" - /fixtures/greeting.mustache)
if [ "$rendered" != 'Hello, World!' ]; then
  printf 'Unexpected Mustache output: %s\n' "$rendered" >&2
  exit 1
fi
printf '%s\n' "$rendered"
