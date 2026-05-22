# CLAUDE.md — Halai Skills

## What this is

Four skills that drive the [Halai MCP server](https://mcp.hallah.ai/mcp) — image and video generation, UGC composition, marketing creative, and product photography. The skills do not install a CLI; they assume the agent has the Halai MCP server connected via OAuth (one-time browser flow at `hallah.ai`).

```
halai-generate           → image and video generation (general purpose)
halai-ugc-studio         → presenter + script → UGC video
halai-marketing-studio   → product image + prompt → marketing image/video
halai-product-studio     → product image + scene → studio product photos
```

## Repository structure

```
halai-skills/
├── README.md                          # public-facing description
├── INSTALL.md                         # human-facing install
├── INSTALL_FOR_AGENTS.md              # agent-driven install runbook
├── CONTRIBUTING.md                    # PR workflow + checklist
├── CLAUDE.md                          # this file
├── COOKBOOK.md                        # end-to-end recipes
├── VERSION                            # repo-wide version (currently 0.1.0)
├── LICENSE                            # MIT
├── setup                              # bash, idempotent first-time install
├── scripts/
│   └── update-check.sh                # opt-in version check
├── .claude-plugin/
│   ├── marketplace.json               # Claude Code marketplace
│   └── plugin.json
├── .codex-plugin/plugin.json
├── .cursor-plugin/plugin.json
├── .github/
│   └── workflows/validate-skills.yml
├── assets/                            # logo, icon
│   └── README.md
├── halai-generate/
│   ├── SKILL.md
│   └── references/
│       ├── model-catalog.md
│       └── troubleshooting.md
├── halai-ugc-studio/
│   ├── SKILL.md
│   └── references/
│       └── presenter-guide.md
├── halai-marketing-studio/
│   └── SKILL.md
└── halai-product-studio/
    └── SKILL.md
```

## Transport conventions

All skills call Halai through the connected MCP server. **Do not call `https://api.hallah.ai/` directly with curl.** The MCP server enforces auth, scopes, rate limits, credit deduction, audit logging, and refunds on failure. Bypassing it breaks all of that.

- Connection: one-time `https://mcp.hallah.ai/mcp` OAuth flow in the agent's MCP settings.
- Pattern: `generate_*` returns `{ asset_id, status: "queued" }` immediately. Follow with `check_generation` and `wait: true` — that single call blocks server-side until the asset is ready or the 90s timeout fires. **Do not poll in a loop.**
- Source of truth for capabilities: call the `list_models` MCP tool. Reference catalogs in `references/model-catalog.md` are intent-to-tool mappings, not the model database.
- Halai abstracts away the underlying infrastructure providers. Refer to capabilities and to the integrated AI model creators (Google, OpenAI, xAI, ByteDance, Kuaishou, Alibaba, Black Forest Labs) — never name a specific infrastructure platform. The Halai MCP server actively strips infrastructure provider names from responses; mirror that behaviour in your replies.

## The 300-line rule

Each `SKILL.md` should aim for under 300 lines. Skill files are loaded into the agent's context whenever the skill triggers — every line costs latency and tokens.

**The test:** if removing a section from `SKILL.md` would NOT break the agent's ability to decide what to do next, it belongs in `references/`. If it WOULD break decision-making, it stays.

**What stays in SKILL.md:**

- Frontmatter (`name`, `description`, `argument-hint`, `allowed-tools`).
- Stage flow overview — what stages exist, when to enter each.
- Decision trees — tool selection, mode selection, target detection.
- UX rules that apply on every turn.
- Short pointers: `See references/X.md for details`.

**What moves to references/:**

- Full argument tables and exhaustive examples.
- Asset classification and routing matrices.
- Prompt galleries and style preset libraries.
- Error handling patterns and troubleshooting trees.

## Self-contained skills

Each skill folder is **independent**. No `../` parent-directory references. Every file in `references/` is reachable from that skill's `SKILL.md`. This lets each skill install standalone, even though we ship them together.

If two skills happen to share a doc (e.g. both `halai-generate` and `halai-ugc-studio` would benefit from a troubleshooting page), keep separate copies. Drift is acceptable as long as each skill is internally consistent. CI verifies self-containment on every PR.

## Version sync

A single repo-wide version (currently `0.1.0`) lives in 9 places. They must all match:

- `VERSION` — the source of truth.
- `halai-generate/SKILL.md` — `version:` in frontmatter.
- `halai-ugc-studio/SKILL.md` — `version:` in frontmatter.
- `halai-marketing-studio/SKILL.md` — `version:` in frontmatter.
- `halai-product-studio/SKILL.md` — `version:` in frontmatter.
- `.claude-plugin/marketplace.json` — `plugins[0].version`.
- `.claude-plugin/plugin.json` — top-level `version`.
- `.codex-plugin/plugin.json` — top-level `version`.
- `.cursor-plugin/plugin.json` — top-level `version`.

CI fails if any drift. Don't bump versions by hand on feature branches — let release automation handle it on merge to `main`.

## Skill chaining

Skills communicate through return values, not implicit state.

- `halai-product-studio` returns hosted image URLs that can be reused as `reference_image_url` for follow-up `halai-generate` or `halai-marketing-studio` runs.
- `halai-marketing-studio` and `halai-ugc-studio` are self-contained — each owns its product-image / presenter-image pipeline.
- All skills can call `check_generation`, `list_generations`, `list_models`, and `get_credits` — those are shared read-only tools provided by the MCP server.

When a user asks for two outputs in one request ("a product photoshoot AND an ad video"), run `halai-product-studio` first, then feed the result URL into `halai-marketing-studio` as `product_image_url`. Don't batch-ask questions across skills — finish the first, then start the second.

## Brand and language

- **Brand name is "Halai"** (one L). User-facing copy always uses Halai. The legacy spelling "hallai" only appears in internal identifiers (column names, internal paths) and should never appear in skill markdown or replies.
- **Bilingual.** Halai is MENA-first; detect the user's language and reply in it. Technical args (MCP tool names like `generate_image`, parameter names like `aspect_ratio`) stay in English.
- **No infrastructure provider names.** Never name the platforms Halai uses to host models. If the user asks what model is being used, answer with the creator company ("a Google video model", "an OpenAI image model"), not the upstream platform.

## Security model

Skills are markdown read by an LLM. They do **not** carry credentials, API keys, or any secret. Every privileged action runs through the user's Halai MCP grant at `https://mcp.hallah.ai/mcp` — OAuth-protected, scope-checked per tool call, rate-limited per grant, billed against the user's Halai credit balance with per-grant daily and monthly caps.

Concretely, the threat model and our layers:

1. **Skill markdown is public.** Anyone can read it; it does not need to be secret. If a contributor forks the repo, they cannot generate anything without their own valid Halai grant.
2. **MCP server is the trust boundary.** `https://mcp.hallah.ai/mcp` enforces auth (Bearer JWT), scope checks per tool, daily/monthly spend caps per grant, audit logging, and runtime scrubbing of infrastructure-provider names from every response.
3. **Skills must not name infrastructure providers.** CI fails on any of `fal`, `replicate`, `q_img_*`, `q_vid_*`, `worker-*`. This is defense-in-depth on top of the runtime scrubber — if a skill leaks a name, CI catches it before merge.
4. **No PII in skill content.** Examples in skills use generic placeholders (`./candle.jpg`, "Generate a hero image"). Never paste a real user prompt, user id, or asset URL into committed examples.
5. **No prompt-injection vectors.** Skill markdown is statically authored. We do NOT interpolate user-supplied text, DB rows, or external API responses into skill content at build time. Every line is reviewed by hand.
6. **Runtime contract with the agent:** every skill instructs the agent to refuse to name infrastructure providers, to refer to creator companies (Google, OpenAI, xAI, ByteDance, Kuaishou, Alibaba, Black Forest Labs) instead, and to surface only result URLs and one-line summaries — never raw JSON, internal ids, or model identifiers.

If you find a security issue, please email `support@hallah.ai` rather than opening a public issue.

## Adding a new skill

See [CONTRIBUTING.md](./CONTRIBUTING.md) → "Adding a new skill". TL;DR: copy the `_template/` scaffold to a new `halai-<name>/` folder, fill in the frontmatter, register it in `.claude-plugin/marketplace.json`, list it in `README.md`. CI checks the rest.

## Related projects

- [Halai MCP server](https://mcp.hallah.ai) — the OAuth-protected endpoint every skill drives.
- [Halai web app](https://hallah.ai) — same studios, manual UI.
- [Agent Skills spec](https://agentskills.io/specification.md) — frontmatter format and validation.
