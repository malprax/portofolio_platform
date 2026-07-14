#!/bin/bash

find lib \
| sort \
> backup/tree.txt

echo "Tree exported."