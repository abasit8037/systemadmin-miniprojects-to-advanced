# 🖥️ Server Performance Stats

A lightweight Bash script to monitor and analyze basic Linux server performance statistics.

This project is part of my **Linux System Administration: Beginner to Advanced** learning journey.

The script collects essential system performance information using standard Linux utilities and `/proc` filesystem data.

## 🎯 Project Objectives

The goal of this project is to understand how Linux servers manage system resources and how Bash scripting can automate performance monitoring.

## 📋 Features

### Required Features

- Total CPU usage (used vs idle percentage).
- Memory usage (used vs available, including percentages).
- Disk usage (used vs free, including percentages).
- Top 5 processes by CPU usage.
- Top 5 processes by memory usage.

### Additional Features

- Operating system information.
- Kernel version and architecture.
- System uptime.
- CPU core count.
- System load average (1, 5, and 15 minutes).
- Logged-in users.
- Failed login attempts.
- Optional colored terminal output.
- Command-line help option.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Bash | Shell scripting |
| Linux `/proc` | CPU and memory statistics |
| `awk` | Data processing and calculations |
| `ps` | Process monitoring |
| `df` | Disk usage |
| `free` | Manual memory verification |
| `uname` | Kernel information |
| `uptime` | System uptime and load |
| `who` | Logged-in users |
| `lastb` | Failed login information |

## 💻 System Environment

Tested on:

- OS: Ubuntu 24.04.5 LTS
- Kernel: Linux 7.0.0-43-generic
- Architecture: x86_64
- Shell: Bash

The script is designed for Linux systems with the required standard utilities.

## 📂 Project Structure

```text
01-server-performance-stats/
│
├── README.md
├── server-stats.sh
│
└── screenshots/
    ├── server-overview.png
    ├── cpu-memory-stats.png
    └── process-stats.png
```

## ⚙️ Installation and Usage

### 1. Clone the Repository

```bash
git clone git@github-personal:abasit8037/linux-systemadmin-miniprojects-to-advanced.git
```

### 2. Navigate to the Project

```bash
cd linux-systemadmin-miniprojects-to-advanced/01-Beginner-Projects/01-server-performance-stats
```

### 3. Make the Script Executable

```bash
chmod +x server-stats.sh
```

### 4. Run the Script

```bash
./server-stats.sh
```

For more complete failed-login information, run:

```bash
sudo ./server-stats.sh
```

### 5. Disable Colored Output

```bash
./server-stats.sh --no-color
```

### 6. Display Help

```bash
./server-stats.sh --help
```

## 📊 How It Works

### 1. CPU Usage

Reads `/proc/stat` twice with a one-second interval and calculates CPU utilization by comparing total CPU time against idle time.

### 2. Memory Usage

Reads `/proc/meminfo` and uses `MemAvailable` to estimate how much memory is available to applications.

### 3. Disk Usage

Uses `df` to collect filesystem capacity and calculate used and available disk space.

### 4. Top Processes

Uses `ps` to sort running processes by CPU and memory utilization.

### 5. System Information

Uses standard Linux utilities and system files to collect OS version, kernel, uptime, load average, and logged-in user information.

### 6. Failed Login Attempts

Checks available authentication records using `lastb` or authentication log files. Root privileges may be required.

## 📸 Screenshots

Add screenshots of your actual script output here.

### Server Performance Overview

![Server Overview](screenshots/server-overview.png)

### CPU and Memory Statistics

![CPU and Memory](screenshots/cpu-memory-stats.png)

### Top Processes

![Top Processes](screenshots/process-stats.png)

## 🧪 Testing

The script was tested using:

```bash
bash -n server-stats.sh
```

```bash
./server-stats.sh --no-color
```

```bash
sudo ./server-stats.sh
```

```bash
./server-stats.sh --help
```

## 📚 Key Learnings

Through this project, I learned:

- How Linux exposes system performance information through `/proc`.
- How to calculate CPU utilization using CPU time counters.
- How to analyze available and used memory.
- How to monitor filesystem capacity.
- How to identify resource-intensive processes.
- How to automate system monitoring using Bash.
- How to troubleshoot Linux performance information.

## 🌍 Real-World Applications

System administrators can use these techniques to:

- Identify high CPU utilization.
- Investigate memory consumption.
- Monitor disk capacity.
- Identify resource-intensive applications.
- Perform initial server health checks.
- Automate basic server diagnostics.

**Note:** This is a basic diagnostic utility, not a replacement for continuous production monitoring solutions.

## 🚀 Future Improvements

- Add configurable monitoring intervals.
- Generate server performance reports.
- Export statistics to CSV.
- Add threshold-based alerts.
- Support historical performance tracking.
- Improve process sampling accuracy.

## 👨‍💻 Author

**Basit Usmani**

Linux System Administration | DevOps | Cloud Computing

GitHub: [@abasit8037](https://github.com/abasit8037)

---

⭐ If you find this project useful, consider giving this repository a star!

**Learn → Practice → Troubleshoot → Document → Improve.**
