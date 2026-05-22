# Contributing to Halai Skills

Thanks for the interest. This repo is small and curated — most changes are one of:

1. **Bug fix** — incorrect tool argument, wrong UX rule, stale example.
2. **New recipe** — useful workflow that combines existing skills.
3. **New reference doc** — additional context for one of the existing skills.
4. **New skill** — covers a Halai capability the current four don't.

## Before you start

- Read [CLAUDE.md](./CLAUDE.md) to understand the structure and the 300-line rule.
- Make sure the change you want isn't already covered by an existing skill — chaining is usually better than duplicating.
- Stay aligned with the [Halai brand voice](./README.md): MENA-first, bilingual, no infrastructure provider names.

## PR workflow

1. Fork and branch from `main`.
2. Make the change. Keep `SKILL.md` files under 300 lines; push long-form into `references/`.
3. Run the local self-check:
   ```bash
   ./scripts/update-check.sh
   ```
4. Open a PR against `main`. Fill out the template. CI runs frontmatter validation, version sync, and broken-reference checks.

## Adding a new skill

The repo ships a scaffold at `_template/`. The fastest path is:

1. **Copy the scaffold.**

   ```bash
   cp -R _template halai-<new-skill-name>
   rm halai-<new-skill-name>/README.md   # remove the scaffold instructions
   ```

2. **Fill in the frontmatter and content.** Every `<TODO …>` placeholder in `SKILL.md` needs a real value. Required fields:

   ```yaml
   ---
   version: 0.1.0
   name: halai-<new-skill-name>
   description: |
     One paragraph. Use when: <triggers>. NOT for: <boundaries>. Chain: <how it composes>.
   argument-hint: "[arg-1] [arg-2]"
   allowed-tools: mcp__halai__<tool-1>, mcp__halai__check_generation
   ---
   ```

3. **Register the skill in three places:**

   - **`.claude-plugin/marketplace.json`** — append the entry under `plugins[0].skills`.
   - **`README.md`** — add a row to the **Skills** table and the **Quick reference** table.
   - **`setup`** — append your new directory to the `SKILLS=(…)` array.

4. **Run the local CI parity check.**

   ```bash
   bash scripts/update-check.sh           # version sync across 8 manifests
   wc -l halai-*/SKILL.md                 # confirm under 300 lines
   ```

5. **Open the PR.** CI re-runs the same checks plus frontmatter validation, forbidden-token scan, and brand-name scan.

Don't bump versions by hand — release automation handles that on merge to `main`.

## Rules for SKILL.md content

- **Brand name "Halai"** (one L). Never "hallai" or "Hallai" except in legacy identifiers.
- **Never name an infrastructure provider.** Talk about Halai's capabilities and the integrated AI model creator companies (Google, OpenAI, xAI, ByteDance, Kuaishou, Alibaba, Black Forest Labs). Never name the platforms Halai uses to host models.
- **Bilingual notes welcome.** Detect the user's language; CLI/parameter names stay English.
- **No raw IDs or JSON in agent output examples.** Show the user-facing answer (URL + one-line summary).
- **Recommend the wait-once pattern.** `check_generation` with `wait: true` blocks server-side until the result is ready — never instruct the agent to poll in a loop.
- **Static, hand-reviewed content.** No template variables. The skill markdown becomes part of every connected LLM's context — it must be safe to read.

## What we won't merge

- PRs that add a `model` parameter to `generate_image` / `generate_video` examples — Halai intentionally hides specific model identities from MCP clients.
- PRs that interpolate user-supplied text into a skill description, frontmatter, or any other place that flows into the agent's context.
- PRs that rename "Halai" to anything else, or surface infrastructure provider names.
- PRs that bypass MCP and call `api.hallah.ai` directly with curl examples.

## Questions

Open an issue or reach out via https://hallah.ai/contact.
