#!/usr/bin/env bash
# Kover line/branch threshold (merged report.xml — Kover Gradle format).
# Usage: verify_kover_threshold.sh <feature> [project_root]
# Env: KOVER_MIN_LINE (default 80), KOVER_MIN_BRANCH (default 80)
#      KOVER_XML_GLOB — optional space-separated globs (default: build/reports/kover/report.xml)
#      KOVER_EXCLUDE_PACKAGE_PREFIXES — slash or dot package prefixes to drop (e.g. com.ktt...data.dto)
#      VERIFY_DIR — optional; output dir for kover_coverage_report.md (else document/<feature>/)
set -euo pipefail
SCRIPT_NAME="verify_kover_threshold.sh"
if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
cd "$PROJECT_ROOT"

export FEATURE
export PROJECT_ROOT
export KOVER_MIN_LINE="${KOVER_MIN_LINE:-80}"
export KOVER_MIN_BRANCH="${KOVER_MIN_BRANCH:-80}"
export KOVER_TOP_N="${KOVER_TOP_N:-12}"
export KOVER_XML_GLOB="${KOVER_XML_GLOB:-}"
export KOVER_EXCLUDE_PACKAGE_PREFIXES="${KOVER_EXCLUDE_PACKAGE_PREFIXES:-}"

python3 << 'PY'
import glob
import os
import sys
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

feature = os.environ["FEATURE"]
project_root = Path(os.environ["PROJECT_ROOT"])
min_line = float(os.environ["KOVER_MIN_LINE"])
min_branch = float(os.environ["KOVER_MIN_BRANCH"])
top_n = int(os.environ["KOVER_TOP_N"])
custom_glob = os.environ.get("KOVER_XML_GLOB", "").strip()

exclude_pkg_raw = os.environ.get("KOVER_EXCLUDE_PACKAGE_PREFIXES", "").strip()
EXCLUDE_PKG_PREFIXES = tuple(
    p.strip().replace(".", "/").rstrip("/") + "/"
    for p in exclude_pkg_raw.replace(",", " ").split()
    if p.strip()
)

default_globs = [str(project_root / "build/reports/kover/report.xml")]
if custom_glob:
    xml_paths = []
    for g in custom_glob.split():
        xml_paths.extend(sorted(glob.glob(g)))
else:
    xml_paths = [p for p in default_globs if Path(p).is_file()]

if not xml_paths:
    msg = f"verify_kover_threshold: no Kover report.xml found at {default_globs if not custom_glob else custom_glob}. FIX: Run './gradlew koverXmlReport' or check KOVER_XML_GLOB."
    print(msg, file=sys.stderr)
    sys.exit(1)


def exclude_class(jvm_path: str) -> bool:
    n = jvm_path.replace("/", ".")
    if "build/generated" in n.lower():
        return True
    if "Dagger" in n or "dagger" in n:
        return True
    if "_HiltModules" in n or "HiltModules" in n:
        return True
    if "Hilt_" in n and "weatherforecast" in n:
        return True
    if n.endswith("_Factory") or "_Factory" in n:
        return True
    if "hilt_aggregated_deps" in n:
        return True
    if "$" in n and "Companion" not in n and any(x in n for x in ("Hilt", "Dagger", "_Impl")):
        return True
    return False


def package_excluded(pkg_name: str) -> bool:
    if not EXCLUDE_PKG_PREFIXES:
        return False
    p = pkg_name if pkg_name.endswith("/") else pkg_name + "/"
    return any(p.startswith(ep) for ep in EXCLUDE_PKG_PREFIXES)


line_covered = line_missed = 0
branch_covered = branch_missed = 0
class_stats = []

for xp in xml_paths:
    tree = ET.parse(xp)
    root = tree.getroot()
    for pkg in root.findall("package"):
        pkg_name = pkg.get("name", "")
        if package_excluded(pkg_name):
            continue
        for cls in pkg.findall("class"):
            cname = cls.get("name", "")
            if exclude_class(cname):
                continue
            lc = lm = bc = bm = 0
            for ctr in cls.findall("counter"):
                typ = ctr.get("type")
                if typ == "LINE":
                    lc += int(ctr.get("covered", "0"))
                    lm += int(ctr.get("missed", "0"))
                elif typ == "BRANCH":
                    bc += int(ctr.get("covered", "0"))
                    bm += int(ctr.get("missed", "0"))
            if lc + lm == 0 and bc + bm == 0:
                continue
            line_covered += lc
            line_missed += lm
            branch_covered += bc
            branch_missed += bm
            jvm = cname.replace("/", ".")
            ltot = lc + lm
            btot = bc + bm
            lp = 100.0 * lc / ltot if ltot else 100.0
            bp = 100.0 * bc / btot if btot else 100.0
            class_stats.append((lp, bp, jvm))

ltot = line_covered + line_missed
btot = branch_covered + branch_missed
line_pct = 100.0 * line_covered / ltot if ltot else 100.0
branch_pct = 100.0 * branch_covered / btot if btot else 100.0

class_stats.sort(key=lambda x: (x[0], x[1]))
worst = class_stats[:top_n]

_verify_dir = os.environ.get("VERIFY_DIR", "").strip()
if _verify_dir:
    doc_dir = Path(_verify_dir)
else:
    doc_dir = project_root / "document" / feature
doc_dir.mkdir(parents=True, exist_ok=True)
report_path = doc_dir / "kover_coverage_report.md"
ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

pass_line = line_pct + 1e-9 >= min_line
pass_branch = branch_pct + 1e-9 >= min_branch
ok = pass_line and pass_branch

line_ok_zh = "是" if pass_line else "否"
branch_ok_zh = "是" if pass_branch else "否"
merge_fail_parts = []
if not pass_line:
    merge_fail_parts.append("行覆蓋率")
if not pass_branch:
    merge_fail_parts.append("分支覆蓋率")
if merge_fail_parts:
    merge_gap_line = "、".join(merge_fail_parts) + "未達門檻。"
else:
    merge_gap_line = "無。"

class_gaps = [
    (lp, bp, jvm)
    for lp, bp, jvm in class_stats
    if lp + 1e-9 < min_line or bp + 1e-9 < min_branch
]
class_gaps.sort(key=lambda x: (x[0], x[1], x[2]))

excl_line = (
    f"- **Excluded packages**: `{exclude_pkg_raw}` (via `KOVER_EXCLUDE_PACKAGE_PREFIXES`).\n"
    if exclude_pkg_raw
    else ""
)

lines_out = [
    f"# Kover 覆蓋率報告 — {feature}",
    "",
    "- **資料來源**：`build/reports/kover/report.xml`（產生：`./gradlew koverXmlReport`）",
    f"- **門檻**（與本腳本一致）：行 ≥ **{min_line:g}%**、分支 ≥ **{min_branch:g}%**",
    f"- **擷取時間（UTC）**：{ts}",
    "",
    "## 合併指標",
    "",
    "| 指標 | 實測 | 門檻 | 是否達標 |",
    "|------|------|------|----------|",
    f"| 行覆蓋率 | **{line_pct:.2f}%** | {min_line:g}% | {line_ok_zh} |",
    f"| 分支覆蓋率 | **{branch_pct:.2f}%** | {min_branch:g}% | {branch_ok_zh} |",
    "",
    f"**合併層級未達標項目**：{merge_gap_line}",
    "",
    f"## 類別級：行或分支仍低於門檻（行 {min_line:g}%／分支 {min_branch:g}%）",
    "",
    "以下套用與本腳本相同之套件／類別排除規則；**合併指標通過不代表各類別之行、分支皆達門檻**。",
    "",
    "| 類別 | 行 | 分支 |",
    "|------|-----|------|",
]
if class_gaps:
    for lp, bp, jvm in class_gaps:
        lines_out.append(f"| `{jvm}` | {lp:.1f}% | {bp:.1f}% |")
else:
    lines_out.append("| （無） | — | — |")

lines_out.extend(
    [
        "",
        "## 技術附註（機讀）",
        "",
        "- **Gradle**：建議 `./gradlew koverXmlReport` 或 `./gradlew koverDomainDataReport`。",
        "- **Engine**：Kotlin Kover（合併 `report.xml`）。",
        excl_line.rstrip(),
        "- **Excluded from metrics**：Hilt／Dagger／generated 風格類別（名稱啟發式）。",
        "- **Source XML**：",
    ]
)
for p in xml_paths:
    lines_out.append(f"  - `{p}`")

if not ok:
    lines_out.extend(
        [
            "",
            "## 合併未通過時 — 最低類別（依行覆蓋率）",
            "",
        ]
    )
    for lp, bp, jvm in worst:
        lines_out.append(f"- `{jvm}` — line {lp:.1f}%, branch {bp:.1f}%")

report_path.write_text("\n".join(lines_out) + "\n", encoding="utf-8")

if not ok:
    print(
        f"verify_kover_threshold: FAILED line {line_pct:.2f}% (min {min_line:g}) branch {branch_pct:.2f}% (min {min_branch:g})",
        file=sys.stderr,
    )
    print(f"FIX: Increase test coverage for the classes below, or add exclusions to KOVER_EXCLUDE_PACKAGE_PREFIXES in walkthrough.md.", file=sys.stderr)
    for lp, bp, jvm in worst[:5]:
        print(f"  low: {jvm} line={lp:.1f}% branch={bp:.1f}%", file=sys.stderr)
    sys.exit(1)

print(
    f"verify_kover_threshold: OK line {line_pct:.2f}% branch {branch_pct:.2f}% → {report_path}"
)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
