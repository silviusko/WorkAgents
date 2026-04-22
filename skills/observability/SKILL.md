---
name: observability
description: "Diagnose performance bottlenecks, memory leaks, and runtime errors. Use when analyzing logs, tracing execution, or optimizing resource usage. Trigger for: log analysis, performance, memory leak, dumpsys, logcat, tracing, profiling, optimization."
license: Proprietary
compatibility: Multi-platform; includes Android-specific diagnostic capabilities (adb, dumpsys).
metadata:
  author: Luke Kao
  version: "1.0"
  pattern: tool-wrapper
---

# Observability Skill

This skill enables agents to self-diagnose performance bottlenecks, memory leaks, and runtime stability issues by analyzing system logs and performance traces.

## When to Use This Skill

- When a script or application fails with unknown runtime errors.
- When the user reports "slowness", "lag", or "crashes".
- When checking for memory leaks (e.g., LeakCanary reports).
- During the **Verification** or **Refactor** phases to ensure no performance regression.

**When to load which file**: Use this `SKILL.md` for general analysis strategy. Load **[references/ANDROID_DIAGNOSTICS.md](references/ANDROID_DIAGNOSTICS.md)** for `adb`, `dumpsys`, and `logcat` specifics.

## How It Works: Diagnostic Workflow

Follow these steps to diagnose an issue:

### 1. Log Collection & Analysis
- **Collect**: Capture current logs (e.g., `adb logcat -d`, `tail -f server.log`).
- **Scan**: Search for `FATAL`, `EXCEPTION`, `ANR`, `Error`, or `Warning`.
- **Correlate**: Match log timestamps with user actions or script execution times.

### 2. Resource Profiling
- **CPU**: Identify high-usage threads.
- **Memory**: Check for growth trends or heap dumps.
- **Network**: Inspect latency and payload sizes.

### 3. Bottleneck Identification
- Analyze the critical path.
- Look for blocking calls, excessive allocations, or redundant work.

## Scripts

- **`scripts/analyze_logs.sh`** — Scans logs for known crash patterns and performance warnings.
- **`scripts/get_android_perf.sh`** — Captures `dumpsys` and `top` metrics for a package.

## Summary

Turn raw system data into actionable optimization tasks. If an issue is found, record a **Lesson Learned** or an **Optimization Task** in `task.md`.

For detailed Android diagnostic commands, see **[references/ANDROID_DIAGNOSTICS.md](references/ANDROID_DIAGNOSTICS.md)**.
