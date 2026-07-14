#!/usr/bin/env bash

PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT" || exit 1

FAILED=0

print_header() {
  echo
  echo "================================================"
  echo " $1"
  echo "================================================"
}

run_check() {
  TITLE="$1"
  shift

  print_header "$TITLE"

  "$@"
  STATUS=$?

  if [ "$STATUS" -eq 0 ]; then
    echo
    echo "PASS: $TITLE"
  else
    echo
    echo "FAIL: $TITLE"
    FAILED=1
  fi
}

echo "================================================"
echo " Malprax Project Quality Check"
echo " Project: $(basename "$PROJECT_ROOT")"
echo "================================================"

if [ -f "tools/validate_projects.py" ]; then
  run_check \
    "Validate Project JSON" \
    python3 tools/validate_projects.py
else
  echo
  echo "SKIP: tools/validate_projects.py was not found."
fi

run_check \
  "Check Dart Formatting" \
  dart format \
    --output=none \
    --set-exit-if-changed \
    lib \
    test

run_check \
  "Resolve Flutter Dependencies" \
  flutter pub get

run_check \
  "Flutter Analyze" \
  flutter analyze

run_check \
  "Flutter Tests" \
  flutter test

print_header "Quality Check Summary"

if [ "$FAILED" -eq 0 ]; then
  echo "ALL CHECKS PASSED"
  echo
  echo "Project is ready for the next development step."
  exit 0
fi

echo "ONE OR MORE CHECKS FAILED"
echo
echo "Review the failure output above before continuing."
exit 1
