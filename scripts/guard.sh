#!/usr/bin/env bash
# Бюджет строк и grep-запреты (A84, Z42, TR-80).
# Вынесено из ci.yml при внедрении ADR-0022: job static зовёт этот скрипт.
set -uo pipefail

fail=0
SRC_LIMIT=200
TEST_LIMIT=200
SCRIPT_LIMIT=250
CSS_LIMIT=200

check_lines() {
    local limit="$1"
    shift
    local file lines
    for file in "$@"; do
        [ -f "$file" ] || continue
        lines=$(wc -l < "$file")
        if [ "$lines" -gt "$limit" ]; then
            echo "✗ $file: $lines > $limit"
            fail=1
        fi
    done
}

check_lines "$SRC_LIMIT" $(find src -type f \( -name '*.ts' -o -name '*.tsx' \))
check_lines "$TEST_LIMIT" $(find test -type f \( -name '*.test.ts' -o -name '*.test.tsx' \))
check_lines "$SCRIPT_LIMIT" $(find scripts -type f -name '*.mjs')
check_lines "$CSS_LIMIT" $(find css -type f -name '*.css')

if grep -RIn ">= 100\|>= 70\|>= 40" src/core/game-rules.ts; then
    echo "✗ пороги-литералы в src/core/game-rules.ts"
    fail=1
fi
if grep -RIn "retry" src/core src/data src/hooks src/App.tsx; then
    echo "✗ retry в src"
    fail=1
fi
if grep -RIn "console\.log" src; then
    echo "✗ console.log в src"
    fail=1
fi
if grep -RIn "from '../app" src/data; then
    echo "✗ data импортирует app"
    fail=1
fi
if grep -RIn "SessionState" src; then
    echo "✗ SessionState в src"
    fail=1
fi
if grep -RIn "confirm(\|alert(\|prompt(" src; then
    echo "✗ нативные диалоги в src"
    fail=1
fi

if [ "$fail" -eq 0 ]; then
    echo "✅ бюджеты и запреты соблюдены"
fi
exit "$fail"
