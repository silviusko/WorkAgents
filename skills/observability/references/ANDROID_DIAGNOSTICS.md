# Android Diagnostics Guide

Specific commands and tools for observing Android application behavior.

## Logcat Analysis

Capture logs for a specific package:
```bash
adb logcat -d --pid=$(adb shell pidof -s <package_name>)
```

Search for common critical markers:
- `FATAL EXCEPTION`
- `ANR in <package>`
- `LeakCanary`: Look for `DisplayLeakService` or `leak` keywords.
- `Lifecycle`: Look for fragment/activity lifecycle transitions.

## Performance Metrics (`dumpsys`)

### Graphics & Frames
```bash
adb shell dumpsys gfxinfo <package_name>
```
Look for **Janky frames** and **99th percentile** render times.

### Memory Usage
```bash
adb shell dumpsys meminfo <package_name>
```
Check **Private Dirty** memory and **Heap** size to detect leaks.

### Power & Battery
```bash
adb shell dumpsys batterystats <package_name>
```

## System Tracing

Start a trace for 5 seconds:
```bash
adb shell atrace --async_start -b 16384 view sched am dalvik
# ... wait ...
adb shell atrace --async_stop > trace.txt
```
Analyze the `trace.txt` file for long UI thread blocking.

## LeakCanary Integration

If `LeakCanary` is installed:
1.  Check Logcat for `Watching` or `Retained` messages.
2.  If a leak is found, look for the `Heap Dump` path in logs.
3.  Instruct the user to provide the leak trace or analyze it if exported to text.
