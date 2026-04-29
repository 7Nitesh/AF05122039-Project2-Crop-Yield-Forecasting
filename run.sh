#!/usr/bin/env bash
# Compile and run the Crop Yield Prediction System (Linux/macOS)
set -e

mkdir -p bin

echo "Compiling Java sources..."
javac -d bin -cp "lib/*" $(find src -name "*.java")

echo "Launching application..."
java -cp "bin:lib/*" com.cropyield.Main
