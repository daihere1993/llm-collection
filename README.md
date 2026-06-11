# llm-collection

Personal AI skills and commands for projects that use Codex, Claude Code, or Cursor.

This repo keeps each skill as a self-contained folder. A copied skill should include its own `SKILL.md`, references, scripts, assets, and agent metadata, so it can work in a target project without depending on files elsewhere in this repo.

## Structure

```text
skills/
  commit-skill/
    SKILL.md
    references/
    scripts/
    agents/
scripts/
  install.sh
```

Skill conventions:

- Put each skill in `skills/<name>/`.
- Include `SKILL.md` in every skill folder.
- Put supporting material inside the skill folder, using `references/`, `scripts/`, `assets/`, or `agents/` as needed.
- Do not use a cross-skill `shared/` folder unless several skills start repeating the same large reference or script.

## Install A Skill

Install a skill by copying it into a project:

```bash
scripts/install.sh commit-skill /path/to/project
```

By default, the script installs into all supported platform directories. You can choose one platform when needed:

```bash
scripts/install.sh commit-skill /path/to/project --platform claude
scripts/install.sh commit-skill /path/to/project --platform cursor
```

Install all skills:

```bash
scripts/install.sh --all /path/to/project --platform cursor
```

Platform targets:

| Platform | Target directory |
| --- | --- |
| Codex | `.agents/skills/<skill-name>/` |
| Claude Code | `.claude/skills/<skill-name>/` |
| Cursor | `.cursor/skills/<skill-name>/` |

Codex repo-scoped skills use `.agents/skills`. Claude Code supports project skills under `.claude/skills`. Cursor support uses the common `.cursor/skills` project convention.

## Update A Skill

This repo uses copy-based installation. Installed skills do not update automatically.

After changing a skill here, run the same install command again. If the target project already has that skill, `scripts/install.sh` backs up the old copy under the platform skills directory:

```text
.backup/<skill-name>-YYYYMMDD-HHMMSS/
```

Use `--no-backup` to overwrite without keeping the old copy:

```bash
scripts/install.sh commit-skill /path/to/project --platform codex --no-backup
```

## Included Skills

### commit-skill

`commit-skill` helps an agent turn working-tree changes into focused git commits. It guides safe staging, Conventional Commit message writing, dry-run validation, and final commit creation.

The skill includes its own commit helper at:

```text
skills/commit-skill/scripts/commit.sh
```

Only install skills and scripts you trust. A skill can include executable scripts that an agent may run inside a target project.
