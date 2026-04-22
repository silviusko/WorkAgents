#!/bin/bash

# analyze_logs.sh - Scans an input log file or adb logcat for error patterns.
# Usage: ./analyze_logs.sh [log_file]

set -e

LOG_FILE=$1

if [ -z "$LOG_FILE" ]; then
    echo "No log file provided. Capturing 'adb logcat -d'..."
    LOG_FILE=$(mktemp)
    adb logcat -d > "$LOG_FILE"
    TEMP_LOG=true
fi

echo "--- Analyzing Log: $LOG_FILE ---"

# Look for Crashes and Exceptions
echo "Checking for Crashes & Exceptions..."
grep -Ei "FATAL EXCEPTION|Exception|Error|RuntimeException|NullPointerException" "$LOG_FILE" | tail -n 20 || echo "None found."

# Look for ANRs
echo ""
echo "Checking for ANRs..."
grep -Ei "ANR in|Application Not Responding" "$LOG_FILE" || echo "None found."

# Look for Leaks (LeakCanary)
echo ""
echo "Checking for Memory Leaks (LeakCanary)..."
grep -Ei "LeakCanary|DisplayLeakService|retained" "$LOG_FILE" || echo "None found."

# Look for Jank/Performance
echo ""
echo "Checking for Janky frames / slow rendering..."
grep -Ei "skipped [0-9]+ frames|Choreographer|Slow delivery" "$LOG_FILE" | tail -n 10 || echo "None found."

if [ "$TEMP_LOG" = true ]; then
    rm "$LOG_FILE"
fi

echo "--- Analysis Complete ---"
