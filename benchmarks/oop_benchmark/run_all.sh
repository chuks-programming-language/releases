#!/bin/bash
echo "--- Benchmarking Chuks (VM) ---" > results.txt
{ time chuks run oop.chuks ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Chuks (AOT) ---" >> results.txt
chuks build oop.chuks 2>/dev/null
{ time ./build/oop.chuks.bin ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Go ---" >> results.txt
go build -o oop_go oop.go
{ time ./oop_go ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Java ---" >> results.txt
javac Oop.java
{ time java Oop ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Node.js ---" >> results.txt
{ time node oop.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Bun.js ---" >> results.txt
{ time bun oop.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Python ---" >> results.txt
{ time python3 oop.py ; } 2>> results.txt 1>> results.txt

echo "Done — results in results.txt"
cat results.txt
