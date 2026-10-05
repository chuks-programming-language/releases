#!/bin/bash
echo "--- Benchmarking Chuks (VM) ---" > results.txt
{ time chuks run fib.chuks ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Chuks (AOT) ---" >> results.txt
chuks build fib.chuks 2>/dev/null
{ time ./build/fib.chuks.bin ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Go ---" >> results.txt
go build -o fib_go fib.go
{ time ./fib_go ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Java ---" >> results.txt
javac Fib.java
{ time java Fib ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Node.js ---" >> results.txt
{ time node fib.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Bun.js ---" >> results.txt
{ time bun fib.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Python ---" >> results.txt
{ time python3 fib.py ; } 2>> results.txt 1>> results.txt

echo "Done — results in results.txt"
cat results.txt
