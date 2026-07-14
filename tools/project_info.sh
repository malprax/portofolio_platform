#!/bin/bash

echo "=============================="

echo "PROJECT INFORMATION"

echo "=============================="

echo

echo "Flutter Version"

flutter --version

echo

echo "Project Size"

du -sh .

echo

echo "Total Dart Files"

find lib -name "*.dart" | wc -l

echo

echo "Total Lines"

find lib -name "*.dart" | xargs cat | wc -l

echo

echo "Pub Packages"

flutter pub deps