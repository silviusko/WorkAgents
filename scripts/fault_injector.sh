#!/usr/bin/env bash
# scripts/fault_injector.sh
# Creates a chaos configuration for Saga/Reliability testing.
# Usage: fault_injector.sh <action> [params]

CONFIG_FILE="${PROJECT_ROOT:-.}/chaos_config.json"

case "$1" in
  "reset")
    echo "{}" > "$CONFIG_FILE"
    echo "[INFO] Chaos configuration reset."
    ;;
  "network_delay")
    DELAY=${2:-5000}
    echo "{\"network_delay_ms\": $DELAY}" > "$CONFIG_FILE"
    echo "[INFO] Network delay injected: ${DELAY}ms"
    ;;
  "server_error")
    CODE=${2:-500}
    echo "{\"http_status\": $CODE}" > "$CONFIG_FILE"
    echo "[INFO] HTTP Error injected: $CODE"
    ;;
  "disk_full")
    echo "{\"disk_full\": true}" > "$CONFIG_FILE"
    echo "[INFO] Disk full injected."
    ;;
  *)
    echo "Usage: fault_injector.sh [reset|network_delay|server_error|disk_full]"
    exit 1
    ;;
esac
