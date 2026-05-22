# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] — 2026-05-22

### Added

- **`SCENARIOS.md`** — top-level routing playbook for agents. Maps common user requests ("create an ad", "fix this product image", "add Arabic text to image", "make a UGC video", "founder team update") to the right skill + tool + arguments. Includes tie-breaker rules for ambiguous requests, special-case routing (Arabic on-image text → marketing studio, always), multi-step workflow chains, and an explicit anti-patterns list.
- Cross-references from every `SKILL.md` → `SCENARIOS.md` so agents always know to consult it.
- README quick-reference table now calls out the Arabic-text and product-fix scenarios explicitly.

### Notes

- **Arabic typography rule:** when the user wants Arabic characters rendered on an image (Eid greeting, Ramadan creative, Saudi National Day poster, etc.), agents MUST route to `halai-marketing-studio` with `output_type: "image"`. Marketing studio internally uses a model family with the strongest on-image text rendering — including right-to-left Arabic.
- No breaking changes. All v0.1.0 tools and arguments remain identical.

## [0.1.0] — 2026-05-22

Initial public release. Four skills shipping today drive Halai's hosted MCP server at `https://mcp.hallah.ai/mcp`:

### Added

- **`halai-generate`** — image and video generation through `generate_image` and `generate_video` MCP tools. Supports references, image-to-video, aspect ratio control, audio toggle, and batch count.
- **`halai-ugc-studio`** — UGC-style presenter videos through `generate_ugc_video`. Script + presenter photo → vertical UGC clip with optional product context.
- **`halai-marketing-studio`** — branded marketing creative through `generate_marketing_asset`. Product photo + creative brief → image or video for paid social, hero banners, landing pages.
- **`halai-product-studio`** — studio-quality product photography through `generate_product_shot`. Product photo + scene brief → multiple variants (1–4) of professional product imagery.
- Bilingual (English + Arabic) skill content; MENA-first defaults.
- Brand-safe model catalog at `halai-generate/references/model-catalog.md` covering creators Google, OpenAI, xAI, ByteDance, Kuaishou, Alibaba, Black Forest Labs.
- Cross-agent install via `npx skills add`, Claude Code marketplace plugin, or the included `./setup` script.
- Plugin manifests for Claude Code (`.claude-plugin/`), Codex (`.codex-plugin/`), and Cursor (`.cursor-plugin/`).
- CI workflow validates frontmatter, version sync across 8 manifests, 300-line skill budget, forbidden infrastructure-provider tokens, and brand-name spelling.
- Extension scaffold at `_template/` so adding a fifth skill is a copy + rename.

### Security

- All four skills enforce the rule "never name an infrastructure provider" in their content; the underlying MCP server scrubs infrastructure names from every response at runtime as a defense-in-depth layer.
- CI fails if any skill markdown mentions `fal`, `replicate`, internal queue names (`q_img_*`, `q_vid_*`), or internal worker names (`worker-*`).
- No credentials, API keys, or secrets live in this repo. All authentication runs through the user's Halai OAuth grant at `https://mcp.hallah.ai`.
