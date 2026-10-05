#!/bin/bash
echo "--- Benchmarking Chuks (VM) ---" > results.txt
{ time chuks run trees.chuks ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Chuks (AOT) ---" >> results.txt
chuks build trees.chuks 2>/dev/null
{ time ./build/trees.chuks.bin ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Go ---" >> results.txt
go build -o trees_go trees.go
{ time ./trees_go ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Java ---" >> results.txt
javac Trees.java
{ time java Trees ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Node.js ---" >> results.txt
{ time node trees.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Bun.js ---" >> results.txt
{ time bun trees.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Python ---" >> results.txt
{ time python3 trees.py ; } 2>> results.txt 1>> results.txt

echo "Done — results in results.txt"
cat results.txt
