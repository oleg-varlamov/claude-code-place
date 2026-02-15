# Claude Code Marketplace - Project Context

## Project Purpose

This is a personal marketplace repository for Claude Code skills and plugins that can be synchronized across multiple machines (home and work) using Git.

## Important Guidelines

### When Working on This Repository

1. **Do NOT create files without asking first**
   - Only create files that are explicitly requested
   - Do not assume what documentation or scripts might be "helpful"
   - Ask before adding README files, setup scripts, guides, or cheatsheets

2. **Keep it minimal**
   - This is a personal utility repository, not a public marketplace
   - Avoid over-engineering or adding "nice to have" features
   - Focus on the core functionality: storing and syncing skills/plugins

3. **No excessive documentation**
   - README.md should be brief and contain only essential information
   - Do not create multiple documentation files (SETUP.md, USAGE.md, CONTRIBUTING.md, etc.)
   - Users know how to use Git and symbolic links - no need for detailed tutorials

## Repository Structure

```
claude-code-place/
├── skills/                    # User skills
│   └── {skill-name}/
│       ├── SKILL.md          # Required: skill definition
│       └── references/       # Optional: reference materials
├── plugins/                   # User plugins
│   └── {plugin-name}/
│       ├── .claude-plugin/
│       │   └── plugin.json   # Plugin metadata
│       └── ...
├── .claude/                   # Claude Code settings
├── README.md                  # Brief usage instructions
├── CLAUDE.md                  # This file - project context
└── .gitignore                 # Git ignore rules
```

## Current Contents

### Skills

#### ddd-clean-architecture-and-solid
- **Purpose:** Applies SOLID principles, TDD, clean code practices, and professional software design
- **Location:** `skills/ddd-clean-architecture-and-solid/`
- **Usage:** `@skills/ddd-clean-architecture-and-solid` or automatic when writing code
- **Contains:** SKILL.md with instructions and references/ folder with detailed documentation

### Plugins

Several example plugins exist in `plugins/` directory:
- deployment-plugin
- formatter-plugin
- review-plugin

## How This Repository Works

### Setup
1. Clone repository to a consistent location on each machine
2. Create symbolic links from `~/.claude/skills/` to skills in this repository
3. Claude Code automatically picks up skills through symlinks

### Synchronization
1. Work on one machine, commit changes to Git
2. Push to GitHub repository
3. Pull changes on other machines
4. Symbolic links automatically reflect updated content

### Adding New Skills
1. Create folder in `skills/{skill-name}/`
2. Create `SKILL.md` with YAML frontmatter and instructions
3. Optionally add reference materials in `references/`
4. Commit and push
5. Create symlink on machines where needed

## Lessons Learned

### User Preferences
- **Minimal intervention:** Only do what's explicitly asked
- **No assumptions:** Don't create "helpful" files or scripts without permission
- **Ask first:** When in doubt about creating additional files, ask the user
- **Keep it simple:** This is a personal utility, not a product for distribution

### What NOT to Do
- ❌ Create installation scripts (install-windows.ps1, install-unix.sh)
- ❌ Generate extensive documentation (SETUP.md, USAGE.md, QUICKSTART.md, PUBLISH.md, CONTRIBUTING.md, CHEATSHEET.md)
- ❌ Add "nice to have" features without being asked
- ❌ Assume the user needs tutorials or guides
- ❌ Over-engineer simple solutions

### What TO Do
- ✅ Create only what's requested
- ✅ Keep README.md brief and to the point
- ✅ Ask before adding any new files
- ✅ Focus on core functionality
- ✅ Respect the user's technical knowledge

## Technical Details

### Git Configuration
- **Repository:** https://github.com/oleg-varlamov/claude-code-place
- **Branch:** main
- **Line endings:** Configured via .gitattributes (LF for .sh, CRLF for .ps1)

### Skill Format
Skills must include YAML frontmatter:
```yaml
---
name: skill-name
description: Brief description
---
```

### Symbolic Links

**Windows (PowerShell as Administrator):**
```powershell
New-Item -ItemType SymbolicLink `
  -Path "$env:USERPROFILE\.claude\skills\skill-name" `
  -Target "D:\github\claude-code-place\skills\skill-name"
```

**Linux/macOS:**
```bash
ln -s ~/path/to/claude-code-place/skills/skill-name \
  ~/.claude/skills/skill-name
```

## Future Work

When the user asks to add new skills or plugins:
1. Confirm the exact requirements
2. Create only the necessary files
3. Do not add extra documentation unless requested
4. Update README.md only if needed

## Notes

- User is technically proficient - no need for hand-holding
- Repository is primarily for personal use across multiple machines
- Simplicity and minimalism are preferred over comprehensive documentation
- Always ask before creating additional files or "improvements"
