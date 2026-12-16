#!/usr/bin/env bash
# Runs every tests/*_test.gd headless and fails if any of them fails.
# Usage: GODOT=/path/to/godot bash tests/run_all.sh
set -u
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."

# a fresh checkout has no .godot import cache, and tests load imported textures
"$GODOT" --headless --path . --import --quit > /dev/null 2>&1

failed=0
for t in tests/*_test.gd; do
	out=$(timeout 120 "$GODOT" --headless --fixed-fps 60 --path . -s "res://$t" 2>&1)
	code=$?
	if [ "$code" -eq 0 ] && grep -q "RESULT: PASS" <<< "$out"; then
		echo "PASS $t"
	else
		echo "FAIL $t (exit $code)"
		grep -E "FAIL|ERROR" <<< "$out" | head -20
		failed=$((failed + 1))
	fi
done
echo "$failed test file(s) failed"
[ "$failed" -eq 0 ]
