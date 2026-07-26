# Codex setup for Finn-loop

This folder adds a lightweight Codex-based workflow for the Finn-loop ideas:

- spec: turn a raw idea into a clear Linear issue
- build: implement the issue and open a PR
- review: review the PR against the issue and CI

This is intentionally simpler than the Claude Code version. It keeps the same product rules, but uses Codex prompts plus GitHub and Linear API access instead of Claude Code skills and `/loop`.

## Prerequisites

Install and authenticate these tools first:

- Git
- Node.js 20+
- GitHub CLI (`gh`)
- Codex CLI
- A Linear API token

## 1. Install the tools

### GitHub CLI

```bash
gh auth login
```

Verify access:

```bash
gh auth status
gh repo view
```

### Codex CLI

Install the Codex CLI according to your platform and authenticate:

```bash
codex auth login
```

### Linear

Create a Linear personal API key in your Linear settings.

Set these environment variables in your shell or PowerShell profile:

```powershell
$env:LINEAR_API_KEY="your-linear-api-key"
$env:LINEAR_TEAM_KEY="ENG"
```

On Linux/macOS, use:

```bash
export LINEAR_API_KEY="your-linear-api-key"
export LINEAR_TEAM_KEY="ENG"
```

## 2. Run the setup checker

On Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup-codex.ps1
```

On bash:

```bash
bash ./scripts/setup-codex.sh
```

The script checks for Git, GitHub CLI, Node.js, Codex, and the required Linear environment variables.

## 3. Connect Linear and GitHub to the workflow

### GitHub

Use the repository's existing GitHub remote and authenticate with `gh`:

```bash
git remote -v
gh auth status
```

If the repo is not already configured correctly, add the remote:

```bash
git remote add origin https://github.com/<owner>/<repo>.git
```

### Linear

The workflow expects a Linear team key such as `ENG` and a Linear API token. The prompts in this folder assume that you will use those values when creating or updating issues.

Recommended setup:

- keep the team key in `LINEAR_TEAM_KEY`
- keep the token in `LINEAR_API_KEY`
- use the same team for all issue creation and state changes

## 4. Use the Codex prompts

The prompt templates live in:

- [codex/prompts/spec.md](prompts/spec.md)
- [codex/prompts/build.md](prompts/build.md)
- [codex/prompts/review.md](prompts/review.md)

Use them with Codex in this order:

1. Spec: turn an idea into a concrete Linear issue with acceptance criteria
2. Build: implement the issue and open a PR
3. Review: review the PR and post a verdict

## 5. Basic operating rules

- one issue per PR
- no scope creep beyond the issue contract
- use the issue as the source of truth
- do not merge without human review
- keep the worktree clean before starting a build pass

## 6. First test

Run a smoke test:

```bash
gh auth status
codex --version
```

Then start with the spec prompt and create one small issue first.
