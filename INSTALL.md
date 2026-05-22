# Install Halai Skills

Four skills ship in this repo:

- **`halai-generate`** — image and video generation, references, image-to-video
- **`halai-ugc-studio`** — presenter + script UGC videos with optional product
- **`halai-marketing-studio`** — branded marketing image or video from a product photo and a creative prompt
- **`halai-product-studio`** — studio-quality product photography in a described scene

They chain naturally: `halai-product-studio` produces hero shots whose URLs can be reused as `reference_image_url` for `halai-generate` or `halai-marketing-studio`. All four run on Halai's hosted MCP server — credits, daily / monthly caps, and audit log are tied to your Halai account.

## Prerequisites

Connect Halai to your agent (one-time):

1. Open your agent's **MCP / connector settings**.
2. Add a new MCP server with URL: `https://mcp.hallah.ai/mcp`
3. The agent opens a browser to `hallah.ai` — log in with your existing Halai account, review the requested permissions, click **Allow**.
4. You're connected. No CLI to install.

Verify by asking your agent: *"Check my Halai credit balance."* It should call `get_credits` and report your balance.

## Option 1 — `npx skills` (recommended, cross-agent)

Works with Claude Code, Cursor, Codex, and any agent that picks up `~/.<agent>/skills/<name>/SKILL.md`. Requires Node.js.

```bash
npx skills add hallah-ai/skills
```

Installs all four skills. The `skills` CLI auto-detects the host agent and writes each skill to the right path.

## Option 2 — Claude Code marketplace

Claude Code only. Inside Claude Code:

```
/plugin marketplace add hallah-ai/skills
/plugin install halai@halai
```

Pulls the plugin manifest from `.claude-plugin/marketplace.json` and registers all four skills as `/halai:generate`, `/halai:ugc-studio`, `/halai:marketing-studio`, `/halai:product-studio`.

## Option 3 — Setup script

Universal fallback. Clones the repo locally and symlinks each skill into the agent's expected directory.

```bash
git clone --depth 1 https://github.com/hallah-ai/skills.git halai-skills
cd halai-skills
./setup
```

The script auto-detects Claude Code / Cursor / Codex (override with `--host <agent>`) and symlinks each skill subdirectory into place. Idempotent.

## Verify

In your agent, ask:

> "Generate a minimal test image with Halai."

The agent should invoke `halai-generate`, call the `generate_image` MCP tool with a tiny prompt, wait for the result via `check_generation`, and deliver the URL.

If it doesn't work, the most common cause is that the Halai MCP connection isn't approved — repeat the prerequisites above.

## Updating

| Method | Update command |
|---|---|
| `npx skills` | re-run `npx skills add hallah-ai/skills` |
| Claude Code marketplace | `/plugin update halai@halai` |
| Setup script | `cd halai-skills && git pull && ./setup` |

## Troubleshooting

| Symptom | Fix |
|---|---|
| Agent says "Halai not connected" / "MCP server not authorized" | Re-run prerequisites; ensure `https://mcp.hallah.ai/mcp` is added in your agent and the OAuth dialog finished with **Allow** |
| `payment_required` error from any skill | Top up credits at https://hallah.ai/subscription, or raise the daily / monthly cap on this connection at https://hallah.ai/settings/connected-apps |
| Skill not showing up after install | Restart the agent. Verify the file lives at the expected path (see `INSTALL_FOR_AGENTS.md` table) |
| Skill triggers but tool calls fail | Re-approve the connection — Halai auto-revokes grants on password change |
