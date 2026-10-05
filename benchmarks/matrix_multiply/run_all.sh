#!/bin/bash
echo "--- Benchmarking Chuks (VM) ---" > results.txt
{ time chuks run matrix.chuks ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Chuks (AOT) ---" >> results.txt
chuks build matrix.chuks 2>/dev/null
{ time ./build/matrix.chuks.bin ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Go ---" >> results.txt
go build -o matrix_go matrix.go
{ time ./matrix_go ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Java ---" >> results.txt
javac Matrix.java
{ time java Matrix ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Node.js ---" >> results.txt
{ time node matrix.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Bun.js ---" >> results.txt
{ time bun matrix.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Python ---" >> results.txt
{ time python3 matrix.py ; } 2>> results.txt 1>> results.txt

echo "Done — results in results.txt"
cat results.txt
