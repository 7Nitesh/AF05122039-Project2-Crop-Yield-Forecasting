@echo off
REM Compile and run the Crop Yield Prediction System (Windows)

if not exist bin mkdir bin

echo Compiling Java sources...
dir /s /b src\*.java > sources.txt
javac -d bin -cp "lib/*" @sources.txt
del sources.txt

echo Launching application...
java -cp "bin;lib/*" com.cropyield.Main
pause
