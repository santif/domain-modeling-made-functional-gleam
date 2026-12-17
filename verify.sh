#!/bin/sh
set -eu
cd "$(dirname "$0")"

gleam format --check
for target in erlang javascript; do
  gleam build --target "$target" --warnings-as-errors
  gleam test --target "$target"
done

# Check intentional compilation failures in an isolated project.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/src"
cp gleam.toml manifest.toml "$tmp/"
cp src/order.gleam src/payment.gleam "$tmp/src/"
check_rejection() {
  cp "negative/$1.gleam.txt" "$tmp/src/invalid.gleam"
  if (cd "$tmp" && gleam check --target javascript) >"$tmp/check.log" 2>&1; then
    echo "The compiler accepted the invalid example $1" >&2
    exit 1
  fi
  if ! grep -Fq "$2" "$tmp/check.log" || ! grep -Fq "$3" "$tmp/check.log"; then
    cat "$tmp/check.log" >&2
    exit 1
  fi
  echo "The compiler rejected $1 as expected"
}
check_rejection quantity 'Use of private value' 'UnitQuantity'
check_rejection method 'Type mismatch' 'PaymentMethod'
