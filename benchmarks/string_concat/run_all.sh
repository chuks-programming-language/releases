#!/bin/bash
echo "--- Benchmarking Chuks (VM) ---" > results.txt
{ time chuks run strings.chuks ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Chuks (AOT) ---" >> results.txt
chuks build strings.chuks 2>/dev/null
{ time ./build/strings.chuks.bin ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Go ---" >> results.txt
go build -o strings_go strings.go
{ time ./strings_go ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Java ---" >> results.txt
javac Strings.java
{ time java Strings ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Node.js ---" >> results.txt
{ time node strings.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Bun.js ---" >> results.txt
{ time bun strings.js ; } 2>> results.txt 1>> results.txt

echo -e "\n--- Benchmarking Python ---" >> results.txt
{ time python3 strings.py ; } 2>> results.txt 1>> results.txt

echo "Done — results in results.txt"
cat results.txt
