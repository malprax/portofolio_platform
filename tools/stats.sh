#!/bin/bash

echo "========================"

echo "STATISTICS"

echo "========================"

echo

echo "Dart Files"

find lib -name "*.dart" | wc -l

echo

echo "Images"

find assets -type f | wc -l

echo

echo "Fonts"

find assets/fonts -type f 2>/dev/null | wc -l

echo

echo "Total Project Size"

du -sh .