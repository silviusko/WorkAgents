# Agent Skill Creation — Reference

This document is the supplementary reference for the **agent-skill-creation** skill. It contains detailed explanations for sections summarized in the main [SKILL.md](../SKILL.md). Use it when you need structure, workflow, patterns, or troubleshooting details.

---

## Skill design patterns (`metadata.pattern` vocabulary)

Use **`metadata.pattern`** in `SKILL.md` frontmatter so humans and tools can classify skills. Values are **lowercase**; use a **single primary** pattern when possible. For combined behavior, use a **plus-separated** string (e.g. `pipeline + generator`) or add a one-line note in the body.

| Pattern | Intent | Typical layout |
|--------|--------|----------------|
| **tool-wrapper** | After trigger, load **only** the references needed; treat linked docs as source of truth | Short `SKILL.md` + `references/*`; explicit “when to read which file” |
| **generator** | Stepwise fill-in from **`assets/`** templates + rules in `references/` | `assets/*-template*`; forbid empty sections unless waived |
| **reviewer** | Process in `SKILL.md`; **criteria** in `references/*checklist*` | Output grouped by severity (error / warning / info) when the skill defines it |
| **inversion** | Multi-turn clarification; **do not** emit final artifacts until gates are satisfied | Interview / intake doc in `references/`; link from orchestrator or first gate |
| **pipeline** | Strict ordering with **gates** (human confirm and/or `verify_*.sh` + JSON) | Gate table in `SKILL.md`; deep detail in `references/` |

**Composition**: Pipelines may end with a reviewer; generators may follow inversion; orchestrators chain skills — document the chain in the body without duplicating full gate tables.

### Choosing a primary pattern (text decision tree)

Some guides illustrate “Choosing the right pattern” **only as a figure**; this is a **searchable, text** version aligned with the pattern table above. Pick one **primary** `metadata.pattern` first; combine patterns when the workflow needs it (for example `pipeline + generator`).

**Quick mapping — if the skill mainly…**

| Goal | Primary pattern |
|------|-----------------|
| Enforce a **strict multi-step** workflow with explicit checkpoints; steps **must not** be skipped | **pipeline** |
| **Clarify incomplete** requirements before a final artifact; interview or gate instead of guessing | **inversion** |
| Produce a **fixed-section** document from **`assets/`** templates plus rules in `references/` | **generator** |
| **Audit** against criteria in **`references/*checklist*`**, with severity-style findings | **reviewer** |
| **On-demand conventions** for **one library or stack**; load **`references/`** only when that work is in scope | **tool-wrapper** |

**Question order** — use the **first** strong match; treat the rest as secondary or composed behavior.

1. **Fixed step order** with **gates** and no skipping? → **pipeline**
2. **Guessing** inputs would be **unacceptable**? → **inversion**
3. Main deliverable is a **filled template** with stable sections? → **generator**
4. Main value is **checklist-driven review** (error / warning / info)? → **reviewer**
5. Main value is **single-domain or API** expertise on trigger? → **tool-wrapper**

#### Diagram (Mermaid) — matches “Choosing the Right Pattern”

**Choosing the Right Pattern** — decision guide for `SKILL.md` design (same structure as the official flowchart; **Tool Wrapper** is reached from two branches).

```mermaid
flowchart TD
    Start([Start]) --> Q1{Does the skill produce output?}
    Q1 -->|Yes| Q2{From a template?}
    Q1 -->|No| Q3{Does it evaluate existing input?}
    Q2 -->|Yes| Generator["Generator (document_create)"]
    Q2 -->|No| TW["Tool Wrapper (book_open)"]
    Q3 -->|Yes| Reviewer["Reviewer (checklist)"]
    Q3 -->|No| Q4{Needs user input first?}
    Q4 -->|Yes| Inversion["Inversion (chat_question)"]
    Q4 -->|No| Q5{Has ordered steps?}
    Q5 -->|Yes| Pipeline["Pipeline (workflow_steps)"]
    Q5 -->|No| TW
```

### Pattern architecture diagrams (Mermaid)

Figures below mirror the five-pattern article diagrams: **Tool Wrapper**, **Generator**, **Reviewer**, **Inversion**, **Pipeline**.

#### Pattern 1: Tool Wrapper — Teach the agent a library

*No scripts, no templates — pure knowledge.*

```mermaid
flowchart LR
    TW_SK["SKILL.md<br/>Trigger keywords in description<br/>Review + Write instructions"] -->|load_skill_resource| TW_REF["references/<br/>conventions.md<br/>Best practices and rules"]
    TW_REF -->|Knowledge applied| TW_AGENT["Agent applies rules<br/>Domain expert behavior when skill is loaded"]
```

#### Pattern 2: Generator — Produce structured output from templates

*Template enforces structure, style guide enforces quality.*

```mermaid
flowchart LR
    GEN_SK["SKILL.md<br/>Step-by-step generation process"] -->|HOW to write| GEN_STYLE["references/style-guide.md<br/>Tone, formatting rules"]
    GEN_SK -->|WHAT to produce| GEN_TPL["assets/report-template.md<br/>Output structure"]
    GEN_TPL -->|Fill template| GEN_OUT["Structured Output<br/>Report, doc, or config filled from template"]
```

#### Pattern 3: Reviewer — Evaluate against a standard

*Swap the checklist to get a different review type.*

```mermaid
flowchart LR
    REV_IN["User's Code<br/>Input to review<br/>code_file"] -->|Submit| REV_SK["SKILL.md<br/>Review protocol<br/>Load, Apply, Report"]
    REV_SK -->|Load rules| REV_CHK["references/review-checklist.md<br/>Rules by severity"]
    REV_SK -->|Produce| REV_OUT["Review Report<br/>Findings by severity<br/>Score + Recommendations"]
```

#### Pattern 4: Inversion — The skill interviews you

*Agent asks, user answers — skill drives the conversation.*

```mermaid
flowchart TD
    INV_P1["Phase 1: Discovery<br/>Q1: Problem?<br/>Q2: Users?<br/>Q3: Scale?"] -->|All answered| INV_P2["Phase 2: Constraints<br/>Q4: Platform?<br/>Q5: Tech stack?<br/>Q6: Requirements?"]
    INV_P2 -->|All answered| INV_P3["Phase 3: Synthesis<br/>Load template<br/>Fill from answers<br/>Confirm with user"]
```

#### Pattern 5: Pipeline — Enforce a multi-step workflow with gates

*Gate conditions prevent skipping validation.*

```mermaid
flowchart LR
    PL_S1["Step 1: Parse & Inventory<br/>search_code"] --> PL_G1{Gate 1<br/>User confirms?}
    PL_G1 -->|Yes| PL_S2["Step 2: Generate Docstrings<br/>edit_document"]
    PL_S2 --> PL_G2{Gate 2<br/>User approves?}
    PL_G2 -->|Yes| PL_S3["Step 3: Assemble Docs<br/>merge_documents"]
    PL_S3 --> PL_S4["Step 4: Quality Check<br/>verified"]
```

**Optional `metadata` keys** (when helpful):

- **`domain`**: short scope label (e.g. `android-ddd`, `testing`).
- **`steps`**: gate or phase count as a string (e.g. `"12"`).
- **`severity-levels`**: for reviewer skills (e.g. `error, warning, info`).

---

## Content Organization Strategy

### Progressive Disclosure Pattern

Structure content for efficient context usage:

1. **Metadata** (~100 tokens): Loaded at startup for all skills
   - `name` and `description` fields

2. **Instructions** (< 5000 tokens recommended): Loaded when skill is activated
   - Main `SKILL.md` body content
   - Keep under **500 lines** for optimal performance

3. **Resources** (as needed): Loaded only when required
   - Files in `scripts/`, `references/`, or `assets/`
   - Smaller files mean less context usage

### Content Distribution

**Main SKILL.md should contain:**
- Core principles and concepts
- Basic patterns and examples
- Quick reference tables
- Best practices summary
- Troubleshooting guide
- References to detailed content
- **All content in English** (descriptions, explanations, code comments)

**References/ should contain:**
- Detailed examples and patterns
- Advanced use cases
- Comprehensive reference material
- Domain-specific documentation

**Scripts/ should contain:**
- Executable code
- Self-contained utilities
- Well-documented with error handling

---

## File Length Management

### When Main File Exceeds 500 Lines

1. **Identify detailed content** that can be moved
   - Long code examples
   - Comprehensive reference material
   - Advanced patterns

2. **Create references/ directory**
   ```bash
   mkdir -p skill-name/references
   ```

3. **Move detailed content** to reference files
   - `EXAMPLES.md` for detailed code examples
   - `REFERENCE.md` for comprehensive reference
   - `PATTERNS.md` for advanced patterns

4. **Update main SKILL.md**
   - Replace detailed content with summary
   - Add references: `See [references/EXAMPLES.md](references/EXAMPLES.md) for details.`

### Example: Simplifying a Skill

**Before (502 lines):**
```markdown
## Use Case Testing Patterns

### Basic Use Case Test
[50 lines of detailed code]

### Use Case with Normal Flow
[40 lines of detailed code]

### Use Case with Exception Flow
[40 lines of detailed code]
```

**After (267 lines):**
```markdown
## Use Case Testing Patterns

### Basic Pattern
[10 lines of concise example]

For detailed examples, see [references/EXAMPLES.md](references/EXAMPLES.md).
```

---
## Skill Deployment

Once a skill is created and validated under the canonical `skills/` directory, it must be linked or copied to the target tool paths (e.g., `.cursor/skills`, `.claude/skills`, `.agents/skills`).

**Manual Linking**: Create a symlink from the target tool's skill directory to the canonical source.

Example:
```bash
ln -s /path/to/canonical/skills/my-skill /path/to/tool/skills/my-skill
```

The repository's `scripts/setup.sh` automates this process using the `--with-agents` and `--providers` flags.

---

## Directory Organization

### scripts/ Directory

**Purpose**: Executable code that agents can run

**Best Practices**:
- Include helpful error messages
- Handle edge cases gracefully
- Document dependencies clearly
- Make scripts self-contained when possible

**Example Structure**:
```
scripts/
├── check_coverage.py
├── generate_report.py
└── validate_data.sh
```

### Scripts for agentic use (summary)

When an agent runs your script, it reads stdout/stderr to decide what to do next. Follow [Using scripts in skills](https://agentskills.io/skill-creation/using-scripts):

- **No interactive prompts**: Agents run in non-interactive shells. Accept input via CLI flags, env vars, or stdin. Require missing args and print usage/options on error.
- **Document with `--help`**: Brief description, flags, and usage examples so the agent can discover the interface.
- **Helpful errors**: Say what went wrong, what was expected, and what to try (e.g. "Error: --format must be one of: json, csv. Received: xml").
- **Structured output**: Prefer JSON/CSV/TSV for stdout; send progress and diagnostics to stderr so output is parseable.
- **One-off commands**: For existing tools, use pinned commands: `uvx tool@version`, `pipx run 'tool==version'`, `npx tool@version`, etc. State prerequisites in SKILL.md or `compatibility`.
- **Self-contained scripts**: Use inline dependency declarations (e.g. PEP 723 for Python, Deno/Bun imports) so the agent can run with one command without a separate install step.
- **Idempotency, dry-run, exit codes**: Prefer idempotent behavior; support `--dry-run` for destructive ops; use distinct exit codes and document them in `--help`.

Full details: [Using scripts in skills](#using-scripts-in-skills) (one-off commands, self-contained scripts, agentic design checklist).

### references/ Directory

**Purpose**: Additional documentation loaded on demand

**Best Practices**:
- Keep individual files focused
- Use descriptive filenames (`EXAMPLES.md`, `REFERENCE.md`, `PATTERNS.md`)
- Smaller files mean less context usage
- Reference from main SKILL.md

**Example Structure**:
```
references/
├── EXAMPLES.md      # Detailed code examples
├── REFERENCE.md     # Comprehensive reference
└── PATTERNS.md      # Advanced patterns
```

### assets/ Directory

**Purpose**: Static resources (templates, images, data files)

**Example Structure**:
```
assets/
├── templates/
│   └── template.txt
├── images/
│   └── diagram.png
└── data/
    └── lookup.json
```

---

## File References

### Using Relative Paths

Always use relative paths from skill root:

```markdown
See [the reference guide](references/REFERENCE.md) for details.

Run the extraction script:
scripts/extract.py
```

### Reference Depth

- ✅ Keep references **one level deep** from `SKILL.md`
- ❌ Avoid deeply nested reference chains

---

## Skill Creation Workflow

### Step 1: Plan Content Structure

1. Identify core concepts and principles
2. List detailed examples and patterns
3. Determine what belongs in main file vs references
4. Plan directory structure

### Step 2: Create Skill Directory

```bash
mkdir -p skill-name/{scripts,references,assets}
```

### Step 3: Write Main SKILL.md

1. Write YAML frontmatter with required fields (all in English)
2. Add core content (principles, basic patterns) in English
3. Keep under 500 lines
4. Add references to detailed content
5. **Ensure all descriptions, explanations, and comments are in English**

### Step 4: Create Reference Files

1. Move detailed examples to `references/EXAMPLES.md`
2. Add comprehensive reference to `references/REFERENCE.md` if needed
3. Ensure files are focused and well-organized

### Step 5: Add Scripts (if needed)

1. Create executable scripts in `scripts/`
2. Add proper error handling
3. Document usage in main SKILL.md

### Step 6: Validate Skill

1. Check frontmatter format
2. Verify `name` matches directory name
3. Validate file lengths
4. Test file references
5. Ensure content organization follows progressive disclosure

---

## Common Patterns

### Pattern 1: Skill with Detailed Examples

**Structure:**
```
skill-name/
├── SKILL.md              # Core concepts + basic examples
└── references/
    └── EXAMPLES.md       # Detailed examples
```

**Main SKILL.md:**
```markdown
## Basic Pattern
[Concise example]

For detailed examples, see [references/EXAMPLES.md](references/EXAMPLES.md).
```

### Pattern 2: Skill with Executable Scripts

**Structure:**
```
skill-name/
├── SKILL.md              # Usage instructions
└── scripts/
    ├── script1.py
    └── script2.sh
```

**Main SKILL.md:**
```markdown
## Using Scripts

Run the analysis script:
```bash
python3 scripts/script1.py input.txt
```
```

### Pattern 3: Skill with Multiple References

**Structure:**
```
skill-name/
├── SKILL.md
└── references/
    ├── EXAMPLES.md       # Code examples
    ├── REFERENCE.md      # API reference
    └── PATTERNS.md       # Advanced patterns
```

---

## Evaluating skill output quality

Follow [Evaluating skill output quality](https://agentskills.io/skill-creation/evaluating-skills) to test whether your skill produces good outputs reliably.

### Test cases (`evals/evals.json`)

Each test case has:
- **prompt**: Realistic user message
- **expected_output**: Human-readable description of success
- **files** (optional): Input files the skill needs
- **assertions** (add after first run): Verifiable statements — e.g. "The output file is valid JSON", "The chart has labeled axes", "The report includes at least 3 recommendations"

Example:
```json
{
  "skill_name": "csv-analyzer",
  "evals": [
    {
      "id": 1,
      "prompt": "I have a CSV of monthly sales in data/sales.csv. Find top 3 months by revenue and make a bar chart.",
      "expected_output": "A bar chart image with top 3 months by revenue, labeled axes.",
      "files": ["evals/files/sales.csv"],
      "assertions": [
        "The output includes a bar chart image file",
        "The chart shows exactly 3 months",
        "Both axes are labeled"
      ]
    }
  ]
}
```

Tips: Vary phrasing (formal/casual), include edge cases, use realistic paths and context. Start with 2–3 cases, then add assertions after you see first outputs.

### Workspace layout

Organize results by iteration and config:

```
skill-workspace/
└── iteration-1/
    ├── eval-<id>/
    │   ├── with_skill/
    │   │   ├── outputs/
    │   │   ├── timing.json    # total_tokens, duration_ms
    │   │   └── grading.json
    │   └── without_skill/
    │       ├── outputs/
    │       ├── timing.json
    │       └── grading.json
    └── benchmark.json        # Aggregated pass rate, time, tokens
```

Each run: clean context, same prompt, save outputs and timing. For baseline use "without_skill" or an older skill snapshot.

### Grading

For each assertion record **PASS** or **FAIL** with **evidence** (quote or reference the output). Example `grading.json`:

```json
{
  "assertion_results": [
    { "text": "The output includes a bar chart image file", "passed": true, "evidence": "Found chart.png in outputs" },
    { "text": "Both axes are labeled", "passed": false, "evidence": "Y-axis labeled; X-axis has no label" }
  ],
  "summary": { "passed": 1, "failed": 1, "total": 2, "pass_rate": 0.5 }
}
```

Require concrete evidence for a PASS. If the assertion is too vague or too brittle, revise it.

### Analysis and iteration

- **Assertions that always pass in both** → remove or replace; they don’t show skill value.
- **Assertions that always fail in both** → fix the assertion, test case, or skill scope.
- **Pass with_skill, fail without_skill** → this is where the skill adds value; understand which instructions made the difference.
- **High variance across runs** → tighten instructions or add examples to reduce ambiguity.
- **Human review**: Use reviewer feedback (and execution transcripts) together with failed assertions to propose skill changes. Generalize from feedback; keep the skill lean; consider bundling repeated logic in `scripts/`.

Iteration loop: revise skill → rerun all cases in `iteration-<N+1>/` → grade → analyze → repeat until satisfied.

---

## Using scripts in skills

See [Using scripts in skills](https://agentskills.io/skill-creation/using-scripts) for the full guide. Below: one-off commands, self-contained scripts, and agentic design details.

### One-off commands (pin versions)

Use runtime tools so the agent doesn’t need a local install. Pin versions for reproducibility.

| Runtime | Example |
|--------|--------|
| **uvx** (Python) | `uvx ruff@0.8.0 check .` — requires [uv](https://docs.astral.sh/uv/). |
| **pipx** (Python) | `pipx run 'black==24.10.0' .` |
| **npx** (Node) | `npx eslint@9 --fix .` — ships with npm. |
| **bunx** (Bun) | `bunx eslint@9 --fix .` — when Bun is the environment. |
| **go run** (Go) | `go run golang.org/x/tools/cmd/goimports@v0.28.0 .` |

State prerequisites in SKILL.md or `compatibility` (e.g. "Requires Node.js 18+").

### Self-contained scripts (inline dependencies)

Scripts that declare dependencies inline can be run with one command.

**Python (PEP 723)** — run with `uv run script.py` or `pipx run script.py`:

```python
# /// script
# dependencies = ["beautifulsoup4>=4.12"]
# ///
from bs4 import BeautifulSoup
# ... use BeautifulSoup
```

**Deno** — dependencies via `npm:` or `jsr:`:

```typescript
#!/usr/bin/env -S deno run
import * as cheerio from "npm:cheerio@1.0.0";
// ...
```

**Bun** — auto-install at run when no `node_modules`:

```typescript
#!/usr/bin/env bun
import * as cheerio from "cheerio@1.0.0";
```

For complex or repeated logic, prefer a script in `scripts/` over long one-off commands.

### Agentic design checklist

- **No interactive prompts**: Require all input via CLI flags, env, or stdin. On missing required args, print usage and exit (e.g. "Error: --env is required. Options: dev, staging, prod.").
- **`--help`**: Include short description, options, and 1–2 usage examples so the agent can discover the interface.
- **Errors**: Message = what went wrong + what was expected + what to try (e.g. "Error: --format must be one of: json, csv. Received: xml").
- **Structured output**: Prefer JSON/CSV/TSV on stdout; progress and diagnostics on stderr so the agent can parse output reliably.
- **Output size**: If output can be large, default to a summary or support `--output FILE` / pagination so tool output isn’t truncated.
- **Idempotency**: Safe to retry (e.g. "create if not exists").
- **Destructive ops**: Prefer `--dry-run` and/or explicit flags (e.g. `--confirm`) and document exit codes in `--help`.

---

## Best Practices

### Language Requirements

1. **Use English for all content** - Descriptions, documentation, code comments must be in English
2. **Consistent terminology** - Use consistent English terms throughout
3. **Clear explanations** - Write clear, concise English explanations
4. **Code comments in English** - All code examples should have English comments

### Content Organization

1. **Start with core principles** - What is this skill about? (in English)
2. **Provide basic examples** - Show common usage patterns (with English comments)
3. **Reference detailed content** - Point to references for advanced topics
4. **Keep main file concise** - Focus on essential information

### Real expertise and refinement (per [Best practices for skill creators](https://agentskills.io/skill-creation/best-practices))

- **Start from real expertise**: Extract patterns from real tasks (steps that worked, corrections you made, input/output formats). Or synthesize from project artifacts: runbooks, API specs, code review history, version control history.
- **Refine with real execution**: Run the skill on real tasks, then revise. Use execution traces to fix vague instructions or remove irrelevant ones.

### Context and control

- **Spending context wisely**: Add what the agent lacks (project conventions, edge cases, specific APIs). Omit what it already knows. Design **coherent units** (one skill = one unit of work). Prefer **moderate detail**; exhaustive docs can hurt.
- **Calibrating control**: Be flexible where multiple approaches are valid; be prescriptive for fragile or critical sequences. Provide **defaults, not menus**. Favor **procedures over declarations** (teach how to approach a class of problems, not a single instance).

### Patterns

- **Output format templates**: Give a concrete template so the agent can pattern-match.
- **Checklists**: For multi-step workflows with dependencies or validation gates.
- **Validation loops**: Do work → run validator (script or checklist) → fix → repeat until pass.
- **Plan-validate-execute**: For batch/destructive ops: produce a plan (e.g. JSON), validate against source of truth, then execute.
- **Bundle scripts**: If the agent repeatedly reinvents the same logic, put a tested script in `scripts/`.

### File Length Management

1. **Monitor file length** - Keep main SKILL.md under 500 lines
2. **Identify detailed content** - Look for long code blocks or comprehensive references
3. **Move to references** - Create focused reference files
4. **Update main file** - Replace with summary and reference link

### Progressive Disclosure

1. **Metadata first** - Essential info in frontmatter
2. **Core content** - Main concepts in SKILL.md
3. **Details on demand** - Detailed content in references
4. **Scripts when needed** - Executable code in scripts/

---

## Troubleshooting

### Problem: Main file exceeds 500 lines

**Solution:**
1. Identify detailed content (examples, comprehensive references)
2. Create `references/` directory
3. Move detailed content to reference files
4. Update main file with summary and reference links

### Problem: Content is hard to find

**Solution:**
1. Review content organization
2. Ensure clear section headings
3. Add table of contents if needed
4. Improve cross-references between files

### Problem: Scripts are not executable

**Solution:**
1. Check file permissions: `chmod +x scripts/*.py`
2. Verify shebang line: `#!/usr/bin/env python3`
3. Test script execution manually
4. Document dependencies clearly

---

## Quick Reference

| Task | Command/Pattern |
|------|----------------|
| Create skill structure | `mkdir -p skill-name/{scripts,references,assets}` |
| Check file length | `wc -l skill-name/SKILL.md` |
| Validate name field | Check: lowercase, hyphens, matches directory |
| Reference file | `[text](references/FILE.md)` |
| Script reference | `scripts/script.py` |
| Eval test cases | `evals/evals.json` (prompt, expected_output, files, assertions) |
| Eval workspace | `iteration-N/eval-<id>/with_skill/`, `without_skill/` + outputs, timing.json, grading.json |
| One-off command (pinned) | `uvx tool@version`, `npx tool@version`, `pipx run 'tool==version'` |
