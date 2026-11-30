# SNH Claude Code Setup (non-AWS)

A portable snapshot of the Claude Code configuration: the global `CLAUDE.md`,
the slash commands, and the checkpoint skill. Use it to set up a new machine,
onboard a teammate, or recover the setup if anything is lost.

This is the `non-aws` branch. It carries no AWS infrastructure, no Terraform,
and no `/deploy` skill. The `main` branch has all of that; everything else is
the same on both.

**New machine?** Start with [docs/NEW-MACHINE-SETUP.md](docs/NEW-MACHINE-SETUP.md).

> **Adopting this setup for a different org?** `claude/CLAUDE.md` assumes the
> SNH brand kit (the `snh-ledger` plugin) for SNH-branded projects. Swap those
> references for your own brand, or delete that kickoff question.

## What's in here

```
claude/
  CLAUDE.md                  Global conventions every Claude Code session loads:
                             stack (Next.js + FastAPI + Postgres), folder
                             structure, GitHub/SSH rules, auth/RBAC baseline
                             (JWT, seed admin read from env), security
                             standards, The AI Tells (what never ships in UI,
                             copy, email, texts, and code), UI + design
                             standards, the design workflow (per-project depth
                             tier + SNH-brand kickoff questions, mockup
                             approval), the /context folder convention, data
                             reporting & analytics standards, and
                             writing/copywriting rules.
  commands/                  All 20 slash commands. /setup scaffolds a project's
                             context/ and docs/ folders plus its CLAUDE.md; the
                             rest are the design workflow (/polish, /critique,
                             /audit, /teach-impeccable, …), /architecture, and
                             /readme. The global CLAUDE.md references these by
                             name, so a machine without them is broken.
  skills/checkpoint/         Reconciles docs against the code, cleans up dead
                             files, and writes HANDOFF.md for the next agent.

  NOT here: ~/.claude/settings.json (can hold plaintext MCP tokens) and
  ~/.claude/plugins/ (org-managed + marketplace, arrive on SNH login).

docs/
  NEW-MACHINE-SETUP.md       Step-by-step: Homebrew tools, GitHub CLI + SSH
                             keys, Claude Code install, config install, smoke
                             test.

sync.sh                      ./sync.sh snapshot  — refresh this folder from the
                                                   live config after changes
                             ./sync.sh install   — push this folder INTO a new
                                                   machine's live config
```

## The one-paragraph version of how everything works

Code is written locally (Next.js frontend, FastAPI backend, Homebrew Postgres)
and pushed to GitHub over SSH. Every Claude Code session loads the global
`CLAUDE.md`, which sets the conventions; the slash commands and the checkpoint
skill supply the workflows. Hosting is decided per project: this branch ships
no deploy pipeline, and `CLAUDE.md` tells Claude to ask where a project should
run before creating any infrastructure.

## Keeping this snapshot fresh

This folder is a **copy**, not the live config. After meaningful changes to
`~/.claude/CLAUDE.md`, the commands, or the skills, run:

```bash
"./sync.sh" snapshot
```

Run it from this branch. The `sync.sh` on `main` also copies the AWS
directories and will fail on a machine that does not have them.

Snapshot last refreshed: 2026-11-29.

## Two remotes, one push

`origin` is configured with two push URLs, so a single `git push` updates both
accounts:

```
gubi-ganguly/claude-code-setup   (primary)
gubiganguly/claude-code-setup    (secondary)
```

Both are SSH and both are private. The one SSH key reaches the secondary
because `gubi-ganguly` holds write access there as a collaborator. `git fetch`
and `git pull` still read from the primary only.

To push to just one: `git push secondary main`, or use the explicit URL.
