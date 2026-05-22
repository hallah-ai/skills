# Install for Agents

You are an AI coding agent. The user asked you to install Halai skills. Follow this exactly.

## Step 1 — Connect Halai MCP

Halai is delivered as an MCP server, not a CLI binary. Walk the user through connecting it:

1. Open the agent's MCP / connector settings (in Claude Desktop: **Settings → Connectors → Add custom connector**).
2. Enter the URL: `https://mcp.hallah.ai/mcp`
3. The agent will open a browser to `https://hallah.ai/oauth/consent?...`. The user logs in with their existing Halai account and clicks **Allow**.
4. Confirm the connection succeeded — the agent should now list Halai's tools (`generate_image`, `generate_video`, `generate_ugc_video`, `generate_marketing_asset`, `generate_product_shot`, `check_generation`, `list_generations`, `list_models`, `get_credits`, `upload_reference_image`).

If the user has no Halai account, point them at https://hallah.ai/dashboard to sign up first, then return here.

## Step 2 — Install the skills

Detect the agent platform:

| Agent | Path |
|---|---|
| Claude Code | `~/.claude/skills/halai` |
| Cursor | `~/.cursor/plugins/halai` |
| Codex | `~/.codex/plugins/halai` |
| Other | `~/.<agent>/skills/halai` |

Clone:

```bash
git clone https://github.com/hallah-ai/skills.git <path>
```

Or use the setup script:

```bash
git clone https://github.com/hallah-ai/skills.git /tmp/halai-skills
cd /tmp/halai-skills && ./setup
```

## Step 3 — Verify

Ask the agent (yourself):

> "Generate a tiny test image with Halai."

You should invoke the `halai-generate` skill, call `generate_image` with prompt `"a single red dot on a white background"` and the smallest available count, wait via `check_generation`, and confirm a URL came back.

If anything fails:

- "Not authorized" / 401 → the user hasn't approved the MCP connection. Send them through Step 1 again.
- `payment_required` → the user is out of credits or has hit a cap on this connection. Point them at https://hallah.ai/subscription or https://hallah.ai/settings/connected-apps.
- Tool not found → the skill isn't loaded; verify the path in Step 2.

## Step 4 — Done

Report to the user: "Halai skills installed. Try: *'Generate me a [thing]'*, *'Make a UGC video where the presenter says X'*, *'Make a marketing image for my product'*, or *'Studio shots of my product on a wooden table'*."

Do NOT explain the internals (skill paths, MCP plumbing). Just confirm install + give starter prompts.
