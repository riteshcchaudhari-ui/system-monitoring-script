#!/bin/bash

# ======================================================
# SYSTEM MONITORING SCRIPT
# Monitors: Disk usage, Memory usage, Top processes
# Author: Your Name
# Date:04JUL26 
# ======================================================

# Add these color definitions at the top of the script
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Then use them in echo statements:
echo -e "${GREEN}✅ Disk usage is normal${NC}"
echo -e "${RED}🔴 WARNING: Disk usage is HIGH!${NC}"

# ======================================================
# CONFIGURATION - Customize these thresholds
# ======================================================
DISK_THRESHOLD=80     # Alert if disk usage exceeds 80%
MEMORY_THRESHOLD=80   # Alert if memory usage exceeds 80%
LOG_FILE="system_monitor.log"   # Log file location
ALERT_FILE="alert.log"   # Separate file for alerts only



# Function to log messages with timestamps
log_message() {
	local message="$1"
	local timestamp=$(date +"%d-%m-%Y %H:%M:%S")
	echo "[$timestamp] $message" | tee -a "$LOG_FILE"
}

# Function to log critical alerts
log_alert() {
    local alert="$1"
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "⚠️ [$timestamp] ALERT: $alert" | tee -a "$LOG_FILE" "$ALERT_FILE"
}

# Function to display section headers
print_header() {
    echo ""
    echo "=========================================="
    echo "$1"
    echo "=========================================="
}

# ======================================================
# 1. CHECK DISK USAGE
# ======================================================
check_disk_usage(){
	print_header "DISK USAGE CHECK"
	
	# Get disk usage percentage (remove % sign)
	disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

	echo "Current disk usage: ${disk_usage}%"

	if [ $disk_usage -gt $DISK_THRESHOLD ]
	then
		log_alert "Disk usage: ${disk_usage}% (Threshold: ${DISK_THRESHOLD}%)"
		echo "🔴 WARNING: Disk usage is HIGH! Clean up some space."
	else
		log_message "Disk usage is ${disk_usage}% - Normal"
	        echo "✅ Disk usage is normal"
	fi

	echo ""
}

# ======================================================
# 2. CHECK MEMORY USAGE
# ======================================================
check_memory_usage() {
	print_header "MEMORY USAGE CHECK"

	# Get memory usage from free command
	 total_mem=$(free -m | awk 'NR==2 {print $2}')
     	 used_mem=$(free -m | awk 'NR==2 {print $3}')
	 mem_percent=$((used_mem * 100 / total_mem))

	 echo "Memory usage: ${mem_percent}% (${used_mem}MB / ${total_mem}MB)"

	  # Check if memory usage exceeds threshold
	    if [ $mem_percent -gt $MEMORY_THRESHOLD ]; then
		log_alert "Memory usage is ${mem_percent}% (Threshold: ${MEMORY_THRESHOLD}%)"
		echo "🔴 WARNING: Memory usage is HIGH! Consider closing some applications."
	    else
		log_message "Memory usage is ${mem_percent}% - Normal"
		echo "✅ Memory usage is normal"
	    fi

	    echo ""
}

# ======================================================
# 3. SHOW TOP PROCESSES
# ======================================================
show_top_processes() {
	print_header "TOP CPU-CONSUMING PROCESSES"	

	echo "Top 5 processes by CPU usage:"
	echo "-----------------------------"
	ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "%-8s %-6s %-30s\n", $2, $3"%", $11}'
        log_message "Displayed top 5 CPU-consuming processes"
    
        echo ""
    
        print_header "TOP MEMORY-CONSUMING PROCESSES"

	echo "Top 5 processes by Memory usage:"
	echo "-------------------------------"
	ps aux --sort=-%mem | head -6 | tail -5 | awk '{printf "%-8s %-6s %-30s\n", $2, $4"%", $11}'
	log_message "Displayed top 5 memory-consuming processes"
}

# Add this function to the script
check_system_uptime() {
    print_header "SYSTEM UPTIME"
    uptime
    echo ""
    log_message "System uptime checked"
}

# ======================================================
# 4. MAIN EXECUTION
# ======================================================
main() {
    echo "======================================================"
    echo "        SYSTEM MONITORING SCRIPT STARTING"
    echo "======================================================"
    log_message "=== System Monitoring Started ==="
    echo ""
    
    # Run all monitoring functions
    check_disk_usage
    check_memory_usage
    show_top_processes
    check_system_uptime

    echo "======================================================"
    echo "        MONITORING COMPLETE"
    echo "======================================================"
    log_message "=== System Monitoring Completed ==="
    echo ""
    echo "📁 Log file: $LOG_FILE"
    echo "📁 Alert file: $ALERT_FILE"
}

# Run the main function
main
