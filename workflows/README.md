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

The Google-backed workflows (`smart_translate.sh`, `smart_refine.sh`, `smart_promptify.sh`, and `smart_regex.sh`) read the free-tier key from the GNOME Login keyring through `secret-tool` (via `google-key.sh`).

Using a dedicated `google-api-key-free` credential keeps these scripts on a free-tier project key (separate from paid Tier 1 keys) and works from both terminals and desktop keyboard shortcuts (unlike `~/.bashrc`).

Install the command-line bridge if it is missing:

```bash
sudo apt install libsecret-tools
```

Store (or overwrite) the free-tier key in the Login keyring using the `credential` attribute (no `application` lock, so the entry can be shared across multiple projects):

```bash
secret-tool store --label='Google API key (Free)' credential google-api-key-free
```

When prompted, paste your free-tier key. `secret-tool` stores it in the keyring so the key itself is not written to disk in plaintext or shell history.

Two keys live side by side in the Login keyring and may be shared across multiple projects:
- `credential google-api-key` — paid Tier 1 key (not used by these workflows)
- `credential google-api-key-free` — free-tier key (used by `smart_*.sh`)

Useful commands to manage the free-tier entry:

```bash
# Check that the free-tier key exists (without printing its value)
secret-tool lookup credential google-api-key-free >/dev/null && echo "OK" || echo "MISSING"

# Delete the free-tier entry
secret-tool clear credential google-api-key-free
```

---

## 🛠️ Command Reference

Every script in `workflows/` is listed below in the format **`command`**: what it does and what arguments it accepts.

### Git Workflows

- **`wf-start <TICKET-ID> <BASE-BRANCH> [category]`** (`feature-start.sh`): Creates a new branch from an explicit base branch (auto-stashing uncommitted changes). Arguments: `<TICKET-ID>` (required, e.g. `ID-123`), `<BASE-BRANCH>` (required, e.g. `main`, `develop`, `maintanance_update`), `[category]` (optional: `feature` [default], `bugfix`, `hotfix`, `test`), `-h|--help`. Env: `WF_DRY_RUN=1`.
- **`wf-sync <SOURCE-BRANCH>`** (`sync-main.sh`): Merges the latest changes from an explicit source branch into the current feature branch, automatically stashing and restoring uncommitted changes if present. Arguments: `<SOURCE-BRANCH>` (required), `-h|--help`. Env: `WF_DRY_RUN=1`.
- **`wf-push [--force]`** (`feature-push.sh`): Pushes the current branch to `origin`, setting upstream tracking automatically if needed (refuses to push directly to `main`, `master`, or `develop`). Arguments: `--force` / `-f` (force push with lease), `-h|--help`. Env: `WF_DRY_RUN=1`.

### Drupal Workflows

All platform-dependent Drupal scripts auto-detect `ddev` (`.ddev/`), `lando` (`.lando.yml`), or `local`. Override with `WF_PLATFORM=ddev|lando|local`, and preview commands with `WF_DRY_RUN=1` (where supported).

- **`wf-deploy [flags]`** (`drupal-deploy.sh`): Runs the Drupal post-deploy cycle (`composer install` → `drush updb` → `drush cim` → `drush cr`). Arguments: `--cr` (cache rebuild only), `--no-composer` (skip `composer install`), `--no-updb` (skip database updates), `--no-cim` (skip config import), `-h|--help`. Env: `WF_PLATFORM`, `WF_DRY_RUN=1`.
- **`wf-cex [--diff]`** (`config-export.sh`): Exports Drupal configuration (`drush cex -y`) and stages `config/` for commit (`git add`). Arguments: `--diff` (also show `git diff --cached --stat` of staged config), `-h|--help`. Env: `WF_PLATFORM`, `WF_DRY_RUN=1`.
- **`wf-build [flags]`** (`theme-build.sh`): Builds frontend theme assets (auto-detecting `gulp` or `npm`) and clears Drupal cache. Arguments: `--gulp` (force gulp), `--npm` (force `npm run build`), `--watch` (start watch mode without cache clear), `-h|--help`. Env: `WF_PLATFORM`, `WF_DRY_RUN=1`.
- **`wf-core <VERSION> <TICKET-ID>`** (`core-update.sh`): Runs the full Drupal core update workflow (branch check/create → cleanup → `composer require` → `updb` → `cr` → `git add` → `commit`). Arguments: `<VERSION>` (required, e.g. `10.6.3`), `<TICKET-ID>` (required, e.g. `ID-123`), `-h|--help`. Env: `WF_PLATFORM`, `WF_DRY_RUN=1`.
- **`wf-dbreset [path/to/dump.sql.gz]`** (`db-reset.sh`): Imports a database dump and runs the full Drupal rebuild cycle. Arguments: `[path/to/dump.sql.gz]` (optional, defaults to `database.sql.gz` in project root), `-h|--help`. Env: `WF_PLATFORM`, `WF_DRY_RUN=1`.
- **`wf-phpcs [flags] [path]`** (`phpcs-check.sh`): Runs PHP CodeSniffer (`Drupal`, `DrupalPractice`) on custom modules and/or themes. Arguments: `--modules` (scan custom modules only), `--themes` (scan custom themes only), `--fix` (auto-fix with `phpcbf` first, then report), `[path]` (optional specific file or directory), `-h|--help`.
- **`wf-audit [path/to/modules]`** (`security-audit.sh`): Runs a comprehensive security and code quality audit (PHPCS, PHPStan, Semgrep with `semgrep-ssrf-rules.yml`, Composer audit) and writes a timestamped report in the current directory. Uses `ddev`/`lando`/`local` for PHPCS, PHPStan, and Composer audit. Arguments: `[path/to/modules]` (optional, auto-detects `docroot/modules/custom` or `web/modules/custom`), `-h|--help`. Env: `WF_PLATFORM`.

### Clipboard (AI Utilities)

All four scripts read input from the system clipboard (`wl-paste` on Wayland or `xclip` on X11), call Google Gemini/Gemma models using the free-tier key from GNOME Keyring (`google-api-key-free`, with automatic fallback to local Ollama if offline or cloud fails), and write the result back to the clipboard.

- **`$WF_DIR/smart_translate.sh [lang]`**: Translates clipboard text (Russian ↔ English/Romanian). Arguments: `[lang]` (optional target language when translating from Russian: `en` or `ro`; remembered in `/tmp/last_lang`). Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_refine.sh`**: Polishes and improves grammar, flow, and tone of clipboard text while preserving its original language and ASCII punctuation. Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_promptify.sh`**: Rewrites a raw clipboard prompt into a clear, execution-ready instruction for AI coding agents (`FINAL_PROMPT:`). Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).
- **`$WF_DIR/smart_regex.sh`**: Generates a PCRE-compatible regex from a sample string in the clipboard (uses deterministic patterns for email/URL/phone before calling AI). Arguments: none. Env: `PROVIDER` (`google` [default] or `ollama`), `MODEL` (override for `ollama`).

### Shared Libraries & Prompts

- **`source "$WF_DIR/wf-common.sh"`**: Shared Bash helper library (colored logging, `wf_die`, git/platform guards, `detect_platform`, `wf_exec`, `wf_drush`, `wf_composer`, `wf_db_import`, `WF_DRY_RUN=1` support). Not executed directly.
- **`source "$WF_DIR/google-key.sh"`**: Shared helper that loads the free-tier Google API key from GNOME Keyring (`credential=google-api-key-free`) into `API_KEY` via `load_google_api_key`. Not executed directly.
- **`refactor.md` / `review.md`**: Markdown prompt templates for code refactoring and code review.

---

## ⚙️ Architecture Notes

### Shared Helpers (`wf-common.sh`)

To keep the scripts DRY (Don't Repeat Yourself), common utilities are extracted into `wf-common.sh`. This includes:

- **Execution Guards:** Validations to ensure scripts are executed in valid states (e.g., checking if the directory is a git repository).
- **Color Outputs:** Standardized colored UI logging for success, warnings, and error messages.
- **Dry-Run Mode:** Safe run executions (`WF_DRY_RUN=1`) to preview actions before making destructive changes.
