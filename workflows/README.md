# Developer Workspace Workflows

This directory contains a suite of custom shell scripts designed to automate routine development tasks, particularly focused on Git operations and Drupal CI/CD workflows. These scripts are globally accessible via terminal aliases configured in your shell environment.

## 🚀 Installation & Setup

To use these workflows globally from any terminal window, append the following configuration to your shell profile (`~/.bashrc` or `~/.zshrc`):

```bash
# ==========================================
# General Terminal Aliases
# ==========================================
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Git shortcuts
alias gs='git status'
alias gl='git log --oneline'
alias gp='git pull'

# Local environment tools
alias ddev-up='ddev start && ddev ssh'
alias lando-up='lando start && lando ssh'

# ==========================================
# Workflow Shortcuts
# ==========================================
# Define the root path to your custom scripts
export WF_DIR="$HOME/Projects/ws-knowledge/workflows"

alias wf-start='$WF_DIR/feature-start.sh'
alias wf-sync='$WF_DIR/sync-main.sh'
alias wf-deploy='$WF_DIR/drupal-deploy.sh'
alias wf-cex='$WF_DIR/config-export.sh'
alias wf-build='$WF_DIR/theme-build.sh'
alias wf-core='$WF_DIR/core-update.sh'
alias wf-push='$WF_DIR/feature-push.sh'
alias wf-phpcs='$WF_DIR/phpcs-check.sh'
alias wf-audit='$WF_DIR/security-audit.sh'
alias wf-dbreset='$WF_DIR/db-reset.sh'

# Ensure scripts are executable
chmod +x $WF_DIR/*.sh
```

*Don't forget to reload your shell after updating:*

```bash
source ~/.bashrc  # For Bash

# OR

source ~/.zshrc   # For Zsh
```

## Google API key for AI workflows

The Google-backed workflows (`smart_translate.sh`, `smart_refine.sh`, `smart_promptify.sh`, and `smart_regex.sh`) read the `GOOGLE_API_KEY_FREE` environment variable via `google-key.sh`.

Using a dedicated `GOOGLE_API_KEY_FREE` variable keeps these scripts on a free-tier project key and avoids spending paid Tier 1 `GOOGLE_API_KEY` tokens.

Add it to your `~/.bashrc`:

```bash
export GOOGLE_API_KEY_FREE="your-free-tier-api-key"
```

> **Note for desktop keyboard shortcuts:** GUI shortcut launchers do not always source `~/.bashrc`. If you trigger these scripts from a desktop shortcut rather than a terminal, also export `GOOGLE_API_KEY_FREE` in `~/.profile` or `~/.config/environment.d/`.

---

## 🛠️ Command Reference

Every script in `workflows/` is listed below in the format **`command`**: what it does and what arguments it accepts.

### Git Workflows

- **`wf-start <TICKET-ID> [category]`** (`feature-start.sh`): Creates a new branch from a fresh mainline (`main`/`master`). Arguments: `<TICKET-ID>` (required, e.g. `ID-123`), `[category]` (optional: `feature` [default], `bugfix`, `hotfix`, `test`), `-h|--help`.
- **`wf-sync`** (`sync-main.sh`): Merges the latest mainline (`main`/`master`) into the current feature branch, automatically stashing and restoring uncommitted changes if present. Arguments: `-h|--help`.
- **`wf-push [--force]`** (`feature-push.sh`): Pushes the current branch to `origin`, setting upstream tracking automatically if needed (refuses to push directly to `main`/`master`). Arguments: `--force` / `-f` (force push with lease), `-h|--help`.

### Drupal Workflows

- **`wf-deploy [flags]`** (`drupal-deploy.sh`): Runs the Drupal post-deploy cycle (`composer install` → `drush updb` → `drush cim` → `drush cr`). Arguments: `--cr` (cache rebuild only), `--no-composer` (skip `composer install`), `--no-updb` (skip database updates), `--no-cim` (skip config import), `-h|--help`.
- **`wf-cex [--diff]`** (`config-export.sh`): Exports Drupal configuration (`lando drush cex -y`) and stages `config/` for commit (`git add`). Arguments: `--diff` (also show `git diff` of staged config), `-h|--help`.
- **`wf-build [flags]`** (`theme-build.sh`): Builds frontend theme assets (auto-detecting `gulp` or `npm`) and clears Drupal cache. Arguments: `--gulp` (force gulp), `--npm` (force `npm run build`), `--watch` (start watch mode without cache clear), `-h|--help`.
- **`wf-core <VERSION> <TICKET-ID>`** (`core-update.sh`): Runs the full Drupal core update workflow (branch check/create → cleanup → `composer require` → `updb` → `cr` → `git add` → `commit`). Arguments: `<VERSION>` (required, e.g. `10.6.3`), `<TICKET-ID>` (required, e.g. `ID-123`), `-h|--help`.
- **`wf-dbreset [path/to/dump.sql.gz]`** (`db-reset.sh`): Imports a database dump and runs the full Drupal rebuild cycle. Arguments: `[path/to/dump.sql.gz]` (optional, defaults to `database.sql.gz` in project root), `-h|--help`.
- **`wf-phpcs [flags] [path]`** (`phpcs-check.sh`): Runs PHP CodeSniffer (`Drupal`, `DrupalPractice`) on custom modules and/or themes. Arguments: `--modules` (scan custom modules only), `--themes` (scan custom themes only), `--fix` (auto-fix with `phpcbf` first, then report), `[path]` (optional specific file or directory), `-h|--help`.
- **`wf-audit [path/to/modules]`** (`security-audit.sh`): Runs a comprehensive security and code quality audit (PHPCS, PHPStan, Semgrep with `semgrep-ssrf-rules.yml`, Composer audit) and writes a timestamped report in the current directory. Arguments: `[path/to/modules]` (optional, auto-detects `docroot/modules/custom` or `web/modules/custom`), `-h|--help`.

### Clipboard (AI Utilities)

All four scripts read input from the system clipboard (`wl-paste` on Wayland or `xclip` on X11), call Google Gemini/Gemma models using `GOOGLE_API_KEY_FREE` (with automatic fallback to local Ollama if offline or cloud fails), and write the result back to the clipboard.

- **`$WF_DIR/smart_translate.sh [lang]`**: Translates clipboard text (Russian ↔ English/Romanian). Arguments: `[lang]` (optional target language when translating from Russian: `en` or `ro`; remembered in `/tmp/last_lang`). Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_refine.sh`**: Polishes and improves grammar, flow, and tone of clipboard text while preserving its original language and ASCII punctuation. Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_promptify.sh`**: Rewrites a raw clipboard prompt into a clear, execution-ready instruction for AI coding agents (`FINAL_PROMPT:`). Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_regex.sh`**: Generates a PCRE-compatible regex from a sample string in the clipboard (uses deterministic patterns for email/URL/phone before calling AI). Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).

### Shared Libraries & Prompts

- **`source "$WF_DIR/wf-common.sh"`**: Shared Bash helper library (colored logging, `wf_die`, git/Lando guards, `WF_DRY_RUN=1` support). Not executed directly.
- **`source "$WF_DIR/google-key.sh"`**: Shared helper that loads `GOOGLE_API_KEY_FREE` into `API_KEY` via `load_google_api_key`. Not executed directly.
- **`refactor.md` / `review.md`**: Markdown prompt templates for code refactoring and code review.

---

## ⚙️ Architecture Notes

### Shared Helpers (`wf-common.sh`)

To keep the scripts DRY (Don't Repeat Yourself), common utilities are extracted into `wf-common.sh`. This includes:

- **Execution Guards:** Validations to ensure scripts are executed in valid states (e.g., checking if the directory is a git repository).
- **Color Outputs:** Standardized colored UI logging for success, warnings, and error messages.
- **Dry-Run Mode:** Safe run executions (`WF_DRY_RUN=1`) to preview actions before making destructive changes.
