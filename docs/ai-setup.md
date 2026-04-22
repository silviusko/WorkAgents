# AI artifacts setup (skills, agents, rules)

This repository keeps **canonical** content under:

| Path | Purpose |
|------|---------|
| `skills/` | Agent Skills (`skills/<name>/SKILL.md`) |
| `agents/` | Agent / delegated-session prompts (`*.md`) |
| `rules/` | Project rules (e.g. Cursor `*.mdc`, Claude Code `*.md`); `README.md` is not installed |

Installation uses **`scripts/setup.sh`** only (symlinks). **This flow does not use `npx skills`.**

**Requires `python3`** on `PATH` (used to resolve symlink targets for safety checks).

## Quick start

From the repo root:

```bash
./scripts/setup.sh -y --providers cursor --scope project --with-agents --with-rules
```

That will:

- Link each `skills/<name>/` tree into **`.agents/skills/<name>`** (project scope for Cursor).
- Link each `agents/*.md` into **`.agent/agents/`** (generic, any tool / paste workflows).
- When `--providers` includes **`cursor`**, also link the same files into **`.cursor/agents/`** (Cursor agent discovery).
- When `--providers` includes **`claude-code`**, also link into **`.claude/agents/`** ([Claude Code project agents](https://code.claude.com/docs/en/agents)).
- Link each `rules/*` (except `README.md`) into **`--rules-target`** (default **`.agent/rules/`**, tool-agnostic alongside **`.agent/agents/`**), and **only when** **`--providers`** includes **`cursor`** / **`claude-code`**, also into **`.cursor/rules/`** and **`.claude/rules/`** respectively (aligned with [Cursor project rules](https://cursor.com/docs/context/rules) and [Claude Code modular rules](https://code.claude.com/docs/en/memory)).

**Gemini CLI / Antigravity** do not use a multi-file `rules/` directory like Cursor or Claude Code; context is typically **`GEMINI.md`** (and imports) at the project root — see [Gemini CLI context](https://geminicli.com/docs/cli/gemini-md/). This repo’s `rules/` → `GEMINI.md` is not automated by `setup.sh`.

### Agent paths by provider (reference)

| Provider | Project-local (default `--scope project`) | User-wide (`--scope global`) |
|----------|-------------------------------------------|-------------------------------|
| **Generic** | `.agent/agents/` | Not used; keep project-local or copy manually |
| **Cursor** | `.cursor/agents/` | `~/.cursor/agents/` |
| **Claude Code** | `.claude/agents/` | `~/.claude/agents/` |
| **gemini-cli / antigravity** | No extra path in `setup.sh` | Rely on **skills** under `.agents/skills` / `~/.gemini/skills` etc.; agents stay under **`.agent/agents/`** unless you symlink manually |

`gemini-cli` 與 **Antigravity** 目前以 **Agent Skills** 為主；公開文件未與 Claude 相同層級的「agents 目錄」約定，故腳本不另建目錄。

### Rules paths by provider (reference)

| Role | Project-local (`--scope project`) |
|------|-----------------------------------|
| **Generic (default `--rules-target`)** | `.agent/rules/` |
| **Cursor** (when `cursor` is in `--providers`) | `.cursor/rules/` |
| **Claude Code** (when `claude-code` is in `--providers`) | `.claude/rules/` |

With **`--without-skills`** and no **`--providers`**, `--with-rules` only populates **`.agent/rules/`** (unless you pass **`--rules-target`**).

## Command reference

| Option | Description |
|--------|-------------|
| `--repo-root PATH` | Repository root (default: parent of `scripts/`) |
| `--scope project \| global` | **project**: paths under repo (e.g. `.agents/skills`). **global**: user home (e.g. `~/.cursor/skills`). Default: **project**. |
| `--providers LIST` | Comma-separated: `cursor`, `claude-code`, `gemini-cli`, `antigravity`. If omitted with `-y`, defaults to **`cursor`**. If omitted interactively, a short menu is shown. |
| `--with-skills` | Install skills (default **on**) |
| `--without-skills` | Skip skills |
| `--with-agents` | Link `agents/` → `--agents-target` **and** vendor dirs for each id in `--providers` (`cursor` → `.cursor/agents`, `claude-code` → `.claude/agents`) |
| `--with-rules` | Symlink each file under `rules/` into `--rules-target` (default `.agent/rules`), and into `.cursor/rules` / `.claude/rules` only for each id present in `--providers` |
| `--agents-target PATH` | Relative to repo root. Default: `.agent/agents` |
| `--rules-target PATH` | Relative to repo root. Default: `.agent/rules` (always installed; deduplicated if same as a provider path) |
| `--dry-run` | Print actions only |
| `-y`, `--yes` | Non-interactive: skip agent/rules prompts, **and** skip overwrite confirmation after conflict scan |
| `--uninstall` | Remove our symlinks (see Uninstall section) |
| `-h`, `--help` | Show help |

### Environment variables

| Variable | Effect |
|----------|--------|
| `SKILLS_SCOPE` | Same as `--scope` |
| `SKILLS_PROVIDERS` | Same as `--providers` |
| `SETUP_DRY_RUN=1` | Same as `--dry-run` |

## Global install example

Link skills into user-wide tool directories (paths follow [vercel-labs/skills Supported Agents](https://github.com/vercel-labs/skills#supported-agents) as a reference):

```bash
./scripts/setup.sh -y --scope global --providers cursor,claude-code --with-skills
```

Agents and rules remain **project-local** by default; pass `--with-agents` / `--with-rules` to refresh links under this repo.

To refresh **only** agents into Cursor + Claude paths without reinstalling skills:

```bash
SKILLS_PROVIDERS=cursor,claude-code ./scripts/setup.sh -y --without-skills --with-agents
```

Without `SKILLS_PROVIDERS` / `--providers`, `--with-agents` only updates **`--agents-target`** (default `.agent/agents/`).

## Safety (install)

1. **`--repo-root`** may be any absolute or relative path; it is normalized with **`python3`** `realpath` so the repo can live in any folder.
2. Before overwriting, the script checks each destination:
   - **Symlink** whose target **already matches** the intended source → **skip** (idempotent).
   - **Symlink** pointing **elsewhere**, or a **non-symlink** in the way → listed as a conflict.
3. If any conflict exists and you did **not** pass **`-y`**, you get **one** “Proceed with overwrite?” prompt after seeing the full list.
4. **`-y`** skips that confirmation and proceeds (use in CI or when you accept overwrites).

## Uninstall (`--uninstall`)

Removes **only** symlinks whose target path is under this repo’s **`skills/`**, **`agents/`**, or **`rules/`**. Other symlinks or real directories are left in place (with a warning).

- **`--with-agents`**: removes matching filenames from **`.agent/agents`**, **`.cursor/agents`**, and **`.claude/agents`** under the repo (project scope), or **`~/.cursor/agents`** / **`~/.claude/agents`** in global scope — you do **not** need to repeat `--providers`.
- **`--with-skills`**: pass **`--providers`** (or `SKILLS_PROVIDERS`) so each skill base directory is visited (same as install).
- **`--with-rules`**: removes matching rule symlinks from **`--rules-target`**, **`.agent/rules`**, **`.cursor/rules`**, and **`.claude/rules`** (project scope), or **`~/.cursor/rules`** / **`~/.claude/rules`** in global scope — you do **not** need to repeat **`--providers`**.

```bash
./scripts/setup.sh -y --dry-run --uninstall --with-skills --with-agents --with-rules --providers cursor,claude-code,gemini-cli,antigravity
```

## See also

- Agent index: `skills/workflow-orchestrator/references/AGENTS.md`
- Gate ↔ unit-test skills: `skills/workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md`
