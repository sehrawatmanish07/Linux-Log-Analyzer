# Linux Log Analyzer

A Bash-based Linux project that collects, analyzes, and generates reports from system login records.

## Overview

Linux Log Analyzer is a command-line tool developed using Bash scripting and `jq`. It analyzes Linux login records in JSON format and generates a readable report containing useful login statistics.

The project also includes a monthly execution check that can automatically run the analyzer when a terminal is opened on or after the 25th of each month.

Each report covers the 25th of last month to the 25th of this month.

## Features

- Collects Linux login records using `wtmpdb`.
- Processes JSON data using `jq`.
- Counts total login records.
- Identifies unique usernames and hostnames.
- Finds the most frequently appearing username.
- Displays hostname distribution.
- Calculates missing hostname count and percentage.
- Generates timestamped login analysis reports.
- Supports monthly automated execution.

## Technologies Used

- **Bash Scripting** – Main scripting language.
- **jq** – JSON processing.
- **wtmpdb** – Login record collection.
- **Linux (Kali Linux)** – Development and testing environment.
- **Git & GitHub** – Version control and project hosting.

## Project Structure

```text
Linux-Log-Analyzer/
├── .gitignore
├── log_analyzer.sh
└── monthly_check.sh
```

Generated reports and runtime data are stored locally and excluded from GitHub.

## Requirements

- Linux operating system
- Bash
- jq
- wtmpdb
- Git (for cloning the repository)

## Installation

Clone the repository:

```bash
git clone https://github.com/sehrawatmanish07/Linux-Log-Analyzer.git
```

Navigate into the project directory:

```bash
cd Linux-Log-Analyzer
```

Give execution permission:

```bash
chmod +x log_analyzer.sh monthly_check.sh
```

## Usage

Run the main analyzer:

```bash
./log_analyzer.sh
```

The analyzer collects login records, processes the data, and generates a report.

To run the monthly check manually:

```bash
./monthly_check.sh
```
### Automatic monthly check

To run the check automatically, add this line to the bottom of '~/.bashrc'. Change the path if you cloned the repository somewhere else.

```bash
bash "$HOME/Linux-Log-Analyzer/monthly_check.sh"
```

## Learning Outcomes

Through this project, I practiced:

- Bash scripting and functions.
- Linux command-line operations.
- JSON parsing using `jq`.
- Error handling in shell scripts.
- Working with Linux login records.
- Automating tasks using Bash.
- Version control using Git and GitHub.

## Future Improvements

- Analyze failed login attempts.
- Identify suspicious login patterns.
- Add IP-based login analysis.
- Improve report visualization.

---

**Author:** [sehrawatmanish07](https://github.com/sehrawatmanish07)

**Project:** Linux Log Analyzer
