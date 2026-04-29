# Crop Yield Prediction System

A desktop Java Swing application that predicts crop yield based on key agricultural factors — soil type, rainfall, temperature, fertilizer usage, and land area — using MySQL via JDBC for persistence. Stores historical crop data and learns from past records to improve predictions over time.

## Features

- Farmer registration and login
- Predict crop yield from input parameters with a hybrid model:
  - **Agronomic model** — applies multiplicative environmental factors (Gaussian-style response curves) for soil suitability, rainfall, temperature, and fertilizer to a crop's base yield
  - **Historical k-nearest blend** — weights past actual yields for the same crop + soil by feature distance, then blends with the agronomic estimate
  - Confidence score and tailored recommendations for each prediction
- Save and review historical crop records — predictions improve as you add data
- Browse, sort, and delete past records
- See every past prediction with its inputs and confidence
- Reports tab — averages by crop, soil, year, and best-performing crop per farmer

## Project Structure

```
CropYieldPrediction/
├── src/com/cropyield/
│   ├── Main.java                            # Application entry point
│   ├── db/DatabaseConnection.java           # JDBC connection manager
│   ├── models/                              # Data classes (Farmer, Crop, SoilType, ...)
│   ├── dao/                                 # Database access objects
│   ├── service/YieldPredictionService.java  # Prediction engine
│   └── ui/                                  # Swing UI panels and frames
├── sql/schema.sql                           # MySQL schema + sample data
├── lib/                                     # Place mysql-connector-j-x.x.x.jar here
├── run.sh / run.bat                         # Build & run scripts
└── README.md
```

## Prerequisites

- **Java JDK 8 or newer** (`java -version`)
- **MySQL Server 5.7+ / 8.0+** running locally
- **MySQL Connector/J** (JDBC driver) — download `mysql-connector-j-9.x.x.jar` from
  https://dev.mysql.com/downloads/connector/j/  and place it in the `lib/` folder.

## Setup

### 1. Create the database

Open a MySQL client (MySQL Workbench, phpMyAdmin, or terminal) and run:

```bash
mysql -u root -p < sql/schema.sql
```

This creates a `crop_yield` database with all tables, 9 soil types, 10 crops, a demo farmer (`demo` / `demo`), and 5 sample historical records.

### 2. Configure database credentials

Open `src/com/cropyield/db/DatabaseConnection.java` and update if needed:

```java
private static final String URL = "jdbc:mysql://localhost:3306/crop_yield?useSSL=false&serverTimezone=UTC";
private static final String USER = "root";
private static final String PASSWORD = "root";
```

### 3. Add the JDBC driver

Download the MySQL Connector/J JAR and place it in the `lib/` folder, e.g.:

```
lib/mysql-connector-j-9.0.0.jar
```

## Run

### On Linux / macOS

```bash
chmod +x run.sh
./run.sh
```

### On Windows

```bat
run.bat
```

These scripts compile the Java sources into `bin/` and launch the app with the JDBC driver on the classpath.

### Manual compilation (any OS)

```bash
mkdir -p bin
javac -d bin -cp "lib/*" $(find src -name "*.java")
java -cp "bin:lib/*" com.cropyield.Main
```

(On Windows replace `:` with `;` in the classpath separator.)

## Usage

1. Launch the app — you'll see the **Login** window.
2. Use the demo account (`demo` / `demo`) or click **Register** to create your own.
3. After login, you'll see five tabs:
   - **Predict Yield** — pick a crop and soil type, enter rainfall, temperature, fertilizer, and land area, then click *Predict Yield*. The app shows total predicted yield, yield per hectare, a confidence score, and tailored recommendations. The button "Use Ideal Values" auto-fills the best-known values for that crop.
   - **Add Historical Record** — log a past harvest. Future predictions for that crop + soil combo will incorporate this record.
   - **My Records** — browse and delete your historical records.
   - **Prediction History** — every prediction you've ever made is saved here.
   - **Reports** — averages and trends across your farm: best crops, best soils, year-over-year totals.

## How prediction works

`YieldPredictionService` combines two signals:

1. **Agronomic model** — for each environmental input (rainfall, temperature, fertilizer), a Gaussian response curve gives a factor between 0.05 and 1.0 (1.0 at the crop's ideal value, tapering toward 0 as inputs stray). Soil suitability is a multiplier from the lookup table. These factors multiply the crop's `base_yield_per_ha`.

2. **Historical k-nearest blend** — when ≥3 past records exist for the same crop + soil, each record's actual yield-per-hectare is weighted by `1 / (1 + distance)` in the normalized feature space (rainfall, temperature, fertilizer). The weighted average is blended with the agronomic estimate; the more historical data, the more weight it gets.

The result is total predicted yield (kg), yield per hectare, a confidence percentage, and concrete recommendations (e.g. "Rainfall is below ideal — consider irrigation").

## Troubleshooting

- **"Cannot connect to MySQL"** — Make sure MySQL service is running and credentials in `DatabaseConnection.java` are correct.
- **"MySQL JDBC Driver not found"** — Download Connector/J and put the JAR inside `lib/`.
- **`Public Key Retrieval is not allowed`** — Append `&allowPublicKeyRetrieval=true` to the JDBC URL in `DatabaseConnection.java`.
- **Low confidence predictions** — Add more historical records for the same crop + soil combination on the "Add Historical Record" tab.
