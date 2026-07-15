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

VALIDATOR_FILE="tools/validate_project_json.py"

if [ -f "$VALIDATOR_FILE" ]; then
  run_check \
    "Validate Project JSON and Assets" \
    python3 "$VALIDATOR_FILE"
else
  echo
  echo "SKIP: $VALIDATOR_FILE was not found."
  FAILED=1
fi

ACADEMIC_VALIDATOR_FILE="tools/validate_academic_json.py"

if [ -f "$ACADEMIC_VALIDATOR_FILE" ]; then
  run_check \
    "Validate Academic JSON" \
    python3 "$ACADEMIC_VALIDATOR_FILE"
else
  echo
  echo "SKIP: $ACADEMIC_VALIDATOR_FILE was not found."
  FAILED=1
fi

run_check \
  "Format Dart Source" \
  dart format \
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
