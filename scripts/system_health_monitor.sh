
#!/bin/bash

# System Health Monitoring Script

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

echo "=================================="
echo "       SYSTEM HEALTH REPORT"
echo "=================================="

# CPU Usage
CPU_USAGE=$(top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {printf "%.0f", 100 - $8}')

echo "CPU Usage: ${CPU_USAGE}%"
if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    echo "ALERT: High CPU usage!"
fi


# Memory Usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

echo "Memory Usage: ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -gt "$MEMORY_THRESHOLD" ]; then
    echo "ALERT: High memory usage!"
fi

# Disk Usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo "ALERT: Low disk space!"
fi

# Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes: ${PROCESS_COUNT}"

if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
    echo "ALERT: Too many running processes!"
fi

echo "=================================="
echo "       MONITORING COMPLETED"
echo "=================================="
