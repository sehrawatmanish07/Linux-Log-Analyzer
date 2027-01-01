# 🖥️ Linux System Monitor

**One command, one report: see whether your Linux system needs attention.**

A modular Bash tool that checks logins, resources, services, system errors and `sudo` failures, then gives an overall status of `OK`, `WARNING` or `INCOMPLETE`.

```bash
git clone https://github.com/sehrawatmanish07/Linux-System-Monitor.git
cd Linux-System-Monitor
bash log_analyzer.sh
```

> Check the [requirements](#requirements) first. `sudo` access is needed.

## What It Checks

| Check | What you get | Warns when |
|---|---|---|
| 👤 Logins | Users, hostnames and record totals | Summary only |
| 💾 Disk | Usage of each filesystem checked | 80% or more |
| 🧠 Memory | Percentage in use | 80% or more |
| ⚙️ Load | 15-minute load against CPU capacity | 100% or more |
| 🔧 Services | Failed `systemd` services | Any failure |
| 📋 System errors | Total and top 5 sources | Any error |
| 🔐 Security | `sudo` authentication failures | Any failure |

## Reporting Period

Each report covers the last completed period, from the 25th of one month up to the 25th of the next (the end date itself is not included). Login records, system errors and `sudo` failures use this period. Disk, memory, load and services show the state **at the time the report runs**.

A monthly check can run the report automatically when the latest completed period has not been reported yet. A report with failed checks is retried on the next run. See [Usage](#usage).

## Report Status

| Status | Meaning |
|---|---|
| `OK` | All system checks ran and none raised a warning |
| `WARNING` | All system checks ran and at least one raised a warning |
| `INCOMPLETE` | At least one system check failed to run |

## Technologies Used

- **Bash:** main scripting language.
- **jq:** JSON processing.
- **wtmpdb:** login record collection.
- **systemd (`journalctl`, `systemctl`):** system logs and service status.
- **awk, grep, sort, uniq:** text processing.
- **df, free, /proc/loadavg:** disk, memory and load information.
- **Git and GitHub:** version control and hosting.
- **ShellCheck:** script linting.
- **Kali Linux:** development and testing environment.

## Project Structure

```text
Linux-System-Monitor/
├── modules/
│   ├── disk.sh
│   ├── errors.sh
│   ├── load.sh
│   ├── memory.sh
│   ├── security.sh
│   └── service.sh
├── .gitignore
├── log_analyzer.sh
├── monthly_check.sh
└── README.md
```

## Requirements

- Linux with `systemd` (developed on Kali Linux)
- Bash
- `wtmpdb` and its database at `/var/log/wtmp.db`
- `jq`
- `sudo` access
- Git, to clone the repository

## Installation

```bash
git clone https://github.com/sehrawatmanish07/Linux-System-Monitor.git
cd Linux-System-Monitor
chmod +x log_analyzer.sh monthly_check.sh
```

The files in `modules/` are loaded by `log_analyzer.sh`, so they don't need execute permission.

## Usage

Run the report:

```bash
./log_analyzer.sh
```

Run the monthly check, which only creates a report if one is due:

```bash
./monthly_check.sh
```

### Automatic Monthly Check

To run the check when you open a terminal, add this line to the bottom of `~/.bashrc`. Change the path if you cloned the repository somewhere else.

```bash
bash "$HOME/Linux-System-Monitor/monthly_check.sh"
```

`sudo` may ask for your password when the report runs.

## Output

Files are saved in `$HOME/log_analyzer/reports/`:

- `login_records_YYYY-MM-DD.txt`: the report, named by the date it was created.
- `login_records.json`: the raw login records.

These files can contain usernames and hostnames. Remove private details before sharing them.

## Limitations

- Only `sudo` authentication failures are checked, not SSH or other failed logins.
- The monthly check run only when a terminal is opened. If several periods are missed, only the latest one is reported.
- A report with status `INCOMPLETE` still counts as that month's run.

## Future Improvements

- Schedule the report with a `systemd` timer.
- Check failed SSH logins.
- Move the warning limits into a config file.

## Learning Outcomes

- Bash functions, modules and error handling.
- Text processing with `awk`, `grep`, `sort` and `uniq`.
- JSON processing with `jq`.
- Reading the system journal with `journalctl`.
- Version control with Git and GitHub.

---

**Author:** [sehrawatmanish07](https://github.com/sehrawatmanish07)

⭐ *Linux System Monitor* is a hands-on project built to learn Bash scripting and Linux system administration.
