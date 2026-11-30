# New Machine Setup — SNH Claude Code Environment (non-AWS)

Everything needed to replicate the Claude Code setup on a fresh Mac, without
the AWS deployment platform. Follow top to bottom; each step ends with a
verification command.

---

## 1. Install the tools (Homebrew)

```bash
# Homebrew itself (if missing)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Core toolchain
brew install gh node python postgresql@17
```

Verify:

```bash
gh --version && node -v && python3 -V
/usr/local/opt/postgresql@17/bin/psql --version   # (Apple Silicon: /opt/homebrew/opt/...)
```

## 2. Install Claude Code

```bash
npm install -g @anthropic-ai/claude-code
claude --version
claude          # first run walks through Anthropic login
```

## 3. GitHub — CLI + SSH

We ALWAYS use SSH for git remotes (HTTPS OAuth tokens break on workflow-file
pushes).

```bash
# 3a. SSH key
ssh-keygen -t ed25519 -C "you@example.com"         # accept defaults
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# 3b. GitHub CLI login (choose SSH as the git protocol when prompted,
#     and let it upload your new public key)
gh auth login

# 3c. Verify
ssh -T git@github.com          # "Hi <user>! You've successfully authenticated"
gh auth status
```

If a repo was cloned over HTTPS, switch it:
`git remote set-url origin git@github.com:owner/repo.git`

## 4. Install the Claude Code configuration

From this folder, on the `non-aws` branch:

```bash
./sync.sh install
```

(Or manually: copy `claude/CLAUDE.md` → `~/.claude/CLAUDE.md`,
`claude/commands/` → `~/.claude/commands/`, and `claude/skills/` →
`~/.claude/skills/`.)

This gives every Claude Code session the SNH conventions (stack, folder
structure, auth/RBAC baseline, security standards, The AI Tells, UI and design
standards, the design workflow, the `/context` folder convention, data
reporting standards, and writing rules) plus all the slash commands and skills.

Verify the commands and skills landed:

```bash
ls ~/.claude/commands/ | wc -l     # expect ~20 .md files, not 1
ls ~/.claude/skills/               # expect checkpoint
```

If `commands/` has only `setup.md`, you are running an old snapshot that
predates 2026-08-03. The global CLAUDE.md references `/polish`, `/critique`,
`/audit`, `/teach-impeccable` and others, and they will silently not exist.

## 4a. Plugins (not installed by sync.sh)

Some skills come from plugins rather than this repo, and `sync.sh` cannot
install them:

- **Org-managed plugins** (`snh-ledger`, `cme-corp-brand`,
  `snh-ppt-formatter`, `anthropic-skills`, `cowork-plugin-management`) arrive
  automatically once you log in to Claude Code with your SNH account. Nothing
  to install by hand.
- **Marketplace plugins** come from `anthropics/claude-plugins-official`,
  registered under `~/.claude/plugins/`. Manage them from an interactive
  `claude` session with `/plugin`.

Verify the SNH brand kit is available, since the design workflow depends on it
for SNH-branded projects:

```bash
claude
# In the session, ask: "list the snh-ledger skills you have"
# Expect: ledger-brand, ledger-deck, ledger-pdf, ledger-doc, ledger-chart, ledger-diagram
```

If they are missing, check that you are logged in with the SNH account
(`/status` in an interactive session) before doing anything else. A project
kicked off without them will invent its own brand instead of using The Ledger.

> **Do not copy `~/.claude/settings.json` between machines.** It can contain
> plaintext MCP server tokens. It is deliberately excluded from this snapshot.
> Set up MCP servers fresh on each machine.

## 5. Smoke test

```bash
mkdir /tmp/cc-test && cd /tmp/cc-test && claude
# In the session:  /setup        → should create .claude/ AND a /context folder
#                                  (context/README.md + inbox/ + knowledge/)
# Conventions check: ask "what stack do we use?" → should answer from CLAUDE.md
# Commands check:    type /pol   → /polish should autocomplete
```

---

## What's where (after setup)

| Thing | Location |
|---|---|
| Global conventions | `~/.claude/CLAUDE.md` |
| Slash commands (`/setup`, `/polish`, `/critique`, …) | `~/.claude/commands/` |
| Skills (`checkpoint`) | `~/.claude/skills/` |
| Plugins (org-managed + marketplace) | `~/.claude/plugins/` |

## Known gaps this doc cannot close

- **MCP servers.** Configured per-machine in `~/.claude/settings.json`, which
  is not snapshotted because it can hold plaintext tokens.
- **Hosting.** This branch ships no deploy pipeline. Where each project runs is
  decided per project and recorded in that project's CLAUDE.md.
