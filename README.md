# Halai AI Skills

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
[![Version](https://img.shields.io/badge/version-0.2.0-green.svg)](./VERSION)
[![Skills](https://img.shields.io/badge/skills-4-blueviolet.svg)](#skills)

Agent skills for generative media via [Halai](https://hallah.ai) — image, video, UGC, marketing, and product studios. Works with Claude Code, Cursor, Codex, and any agent that loads Markdown-based skills.

Skills drive Halai's hosted Model Context Protocol (MCP) server at `https://mcp.hallah.ai/mcp`. Connect once via OAuth in your agent, install these skills, and your agent can generate on your account.

## Install

Pick one. Each method walks you through connecting the Halai MCP server and installing the skills together.

### `npx skills` — recommended, cross-agent

```bash
npx skills add hallah-ai/skills
```

### Claude Code marketplace

Inside Claude Code:

```
/plugin marketplace add hallah-ai/skills
/plugin install halai@halai
```

### Setup script

Universal fallback:

```bash
git clone --depth 1 https://github.com/hallah-ai/skills.git halai-skills
cd halai-skills
./setup
```

More options in [INSTALL.md](./INSTALL.md). Agent-driven install (paste into your agent): [INSTALL_FOR_AGENTS.md](./INSTALL_FOR_AGENTS.md).

## Skills

| Skill | Invoke | Description |
|---|---|---|
| [`halai-generate`](./halai-generate) | `/halai:generate` | Image and video generation. Default models pick the right capability — high-fidelity image, fast iteration, cinematic video, image-to-video, references. Reads `halai://about` and `list_models` for live capabilities. |
| [`halai-ugc-studio`](./halai-ugc-studio) | `/halai:ugc-studio` | UGC-style videos with a presenter character speaking a script you provide, optionally featuring a product. |
| [`halai-marketing-studio`](./halai-marketing-studio) | `/halai:marketing-studio` | Branded marketing creative built from a product photo plus a creative prompt — image or video. |
| [`halai-product-studio`](./halai-product-studio) | `/halai:product-studio` | Professional product photography — your product placed in a described scene, multiple variants. |

The skills chain naturally:

- **Marketing campaign** → `halai-product-studio` for hero shots → `halai-marketing-studio` for paid-social variants → `halai-ugc-studio` for presenter UGC.
- **Quick brief** → `halai-generate` for one-off images and videos with no product context.

All four skills route through the same MCP connection — credits, daily / monthly caps, and audit log all stay tied to your Halai account.

## Quick reference

| What you want | Skill | Note |
|---|---|---|
| Any image or video from a prompt | `halai-generate` | Calls `generate_image` / `generate_video`, then `check_generation` with `wait: true` |
| Image with a reference photo (style, character, composition) | `halai-generate` | Pass `reference_image_url` |
| Image-to-video animation | `halai-generate` | Pass `reference_image_url` to `generate_video` |
| **Image with Arabic / on-image text** | **`halai-marketing-studio`** | **`output_type: "image"` — best on-image typography** |
| Presenter video reading a script | `halai-ugc-studio` | Provide `script` + `presenter_image_url` |
| Branded marketing image or video from a product photo | `halai-marketing-studio` | Provide `product_image_url` + creative `prompt` |
| Studio-quality product photo in a custom scene | `halai-product-studio` | Provide `product_image_url` + `scene_prompt` |
| Fix / improve a product image | `halai-product-studio` | Pass the user's photo as `product_image_url` |
| Check credit balance or daily caps | any skill | All skills can call `get_credits` |
| Discover what models Halai exposes today | any skill | Call `list_models` (returns brand-safe catalog) |

For the **full routing playbook** (what tool wins when multiple skills could apply, special cases like Arabic typography, multi-step chains, anti-patterns), see [SCENARIOS.md](./SCENARIOS.md). Every SKILL.md links to it.

## Connecting Halai to your agent

These skills assume the Halai MCP server is connected to your agent. One-time setup:

1. Open your agent's MCP / connector settings.
2. Add a new MCP server with URL: `https://mcp.hallah.ai/mcp`
3. The agent opens a browser → log in at `hallah.ai` → approve the requested scopes → you're connected.

After that, every skill in this repo can call Halai's tools on your behalf. Generations debit credits from your Halai account (same balance as the web app at hallah.ai).

## What Halai is

Halai is a production-grade generative media platform built for the MENA region and global creative professionals. It integrates models from leading AI research labs — Google, OpenAI, xAI, ByteDance, Kuaishou, Alibaba, and Black Forest Labs — into cohesive, workflow-driven studios. These skills surface Halai's capabilities to your favorite AI coding agent.

## License

MIT — see [LICENSE](./LICENSE).
