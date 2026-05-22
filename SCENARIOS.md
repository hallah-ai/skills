# Halai Scenarios — Pick the right skill, every time

This is the routing playbook for agents. When a user asks for something, this file tells the agent exactly which Halai skill (and which tool, with which arguments) to use — instead of guessing.

Every SKILL.md links to this file. Treat it as the source of truth for "which tool for which job."

## How to use this file

- **Match user intent → pick the row in §1**.
- **When two skills could apply → read §2 to find the winner**.
- **For tricky cases (Arabic text, multi-language, chained workflows) → §3**.
- **Anti-patterns to avoid → §4**.

---

## 1. Quick lookup — user request → tool

### Images

| User says | Skill | Tool | Key args | Why |
|---|---|---|---|---|
| "Make me an image of …" | `halai-generate` | `generate_image` | `prompt`, `aspect_ratio` | General-purpose text-to-image |
| "Hero image / landing page banner" | `halai-generate` | `generate_image` | `aspect_ratio: "16:9"` | Landscape hero framing |
| "Vertical / Instagram Story image" | `halai-generate` | `generate_image` | `aspect_ratio: "9:16"` | Vertical poster |
| "Square image / IG feed" | `halai-generate` | `generate_image` | `aspect_ratio: "1:1"` | Default square |
| "Image in this style / like this photo" | `halai-generate` | `generate_image` | `prompt`, `reference_image_url` | Style transfer via reference |
| "Remix / restyle / change vibe of this image" | `halai-generate` | `generate_image` | `prompt`, `reference_image_url` | Image-to-image |
| "Concept art / illustration / character art" | `halai-generate` | `generate_image` | `prompt` | Halai picks an illustrative model internally |
| **"Image with text / headline / Arabic typography / Ramadan greeting / Saudi-themed poster with text"** | **`halai-marketing-studio`** | **`generate_marketing_asset`** | **`output_type: "image"`, `prompt` includes the text verbatim** | **GPT-Image-2 family handles on-image text — incl. Arabic — best. See §3.** |
| "Product photo on clean / studio / white background" | `halai-product-studio` | `generate_product_shot` | `product_image_url`, `scene_prompt: "seamless white background, soft front light"` | Mode-specific enhancer |
| "Product in lifestyle scene / kitchen / cafe / outdoor" | `halai-product-studio` | `generate_product_shot` | `scene_prompt: "in a sunlit kitchen…"`, `count: 3` | Lifestyle staging |
| "Pinterest pin / moodboard image of my product" | `halai-product-studio` | `generate_product_shot` | `scene_prompt: "vertical Pinterest pin, …"` | Halai picks vertical default |
| "Hero banner of my product / wide product header" | `halai-product-studio` | `generate_product_shot` | `scene_prompt: "wide hero banner, …"` | Landscape framing |
| **"Fix / improve / edit this product image"** | **`halai-product-studio`** | **`generate_product_shot`** | **`product_image_url: <user's photo>`, `scene_prompt` describing the fix** | **Studio enhancer handles background swaps, lighting fixes, scene rebuilds.** |
| "Ad creative / Meta ad image / paid social image" | `halai-marketing-studio` | `generate_marketing_asset` | `output_type: "image"`, `prompt` with hook/offer, `product_image_url` | Marketing prompt enhancer |
| "Branded image / image with my product and brand vibe" | `halai-marketing-studio` | `generate_marketing_asset` | `output_type: "image"`, `style` | Brand-aware composition |
| "Festive / Eid / Ramadan / Saudi National Day creative" | `halai-marketing-studio` | `generate_marketing_asset` | `output_type: "image"`, `style: "festive Ramadan"` (or similar) | Marketing studio handles cultural moments |

### Videos

| User says | Skill | Tool | Key args | Why |
|---|---|---|---|---|
| "Make a video of …" | `halai-generate` | `generate_video` | `prompt`, `aspect_ratio: "9:16"`, `duration_seconds: 6` | General text-to-video |
| "Animate this image / make this photo move" | `halai-generate` | `generate_video` | `prompt`, `reference_image_url` | Image-to-video |
| "Cinema-quality / cinematic clip / b-roll" | `halai-generate` | `generate_video` | `prompt`, `with_audio: false` (often) | Halai routes to cinematic model |
| **"UGC video / video of me talking / presenter saying a script / talking head"** | **`halai-ugc-studio`** | **`generate_ugc_video`** | **`script`, `presenter_image_url`, optional `product_image_url`** | **Halai's UGC pipeline composes presenter + lip-sync + delivery.** |
| "Founder talking to the team / weekly update video" | `halai-ugc-studio` | `generate_ugc_video` | `script` (~150 wpm pacing), `presenter_image_url` | Same UGC pipeline |
| **"Ad video / TikTok ad / TV-spot style ad / paid-social video"** | **`halai-marketing-studio`** | **`generate_marketing_asset`** | **`output_type: "video"`, `product_image_url`, `prompt` with hook** | **Marketing video pipeline.** |
| "Product reveal video / hero-shot video / product launch" | `halai-marketing-studio` | `generate_marketing_asset` | `output_type: "video"`, `style: "cinematic"` | Branded marketing video |
| "5-second silent loop / website hero loop" | `halai-generate` | `generate_video` | `duration_seconds: 5`, `with_audio: false` | Plain motion clip |
| "Video with audio / spoken voiceover / sound effects" | `halai-generate` | `generate_video` | `with_audio: true` | Audio-capable model |

### Account / status / discovery

| User says | Tool | Notes |
|---|---|---|
| "What's my Halai balance?" | `get_credits` | Returns balance + daily/monthly spend & caps |
| "Show me my recent generations" | `list_generations` | Last N items, filterable by status |
| "What models does Halai have?" | `list_models` | Live catalog with capabilities + cost; brand-safe |
| "What is Halai? What can it do?" | `resources/read uri="halai://about"` | Read the about doc, then answer |
| "Check on this job / is my video ready?" | `check_generation` | Use `wait: true` (default) — single blocking call |
| "Disconnect / revoke this connection" | (no MCP tool) | Direct user to `https://hallah.ai/settings/connected-apps` |

---

## 2. Tie-breakers — when two skills could apply

Pick by **specificity**. The more specific skill wins.

### "Image with text" → marketing studio, not generate

```
USER: "Make an Instagram post image with the text 'افتح كل يوم بقهوة المراعي' on it"
```

Wrong call: `generate_image` — most general models butcher on-image text, especially Arabic.

Right call: `halai-marketing-studio` → `generate_marketing_asset(output_type: "image", prompt: "Instagram post, warm coffee scene, headline in Arabic: افتح كل يوم بقهوة المراعي")`.

Why: marketing studio routes the image to OpenAI's GPT Image 2 family which has the strongest on-image text rendering — including Arabic, Roman, mixed scripts. See §3 for the full rule.

### "Product in a scene" → product studio, not generate

```
USER: "Make a photo of my candle on a wooden table by a window"
```

Wrong: `generate_image` with `reference_image_url: <candle>` — works, but composition + lighting consistency is hit-or-miss.

Right: `halai-product-studio` → `generate_product_shot(product_image_url, scene_prompt: "candle on warm oak table, soft window light, lifestyle composition")`.

Why: product studio runs a photography-specific prompt enhancer before submitting. Output is noticeably more professional.

### "Branded marketing image" → marketing studio, not product studio

```
USER: "Make an ad image for my product launch with a tagline"
```

Wrong: `halai-product-studio` — produces clean product shots but doesn't add the marketing layer (taglines, CTAs, brand mood).

Right: `halai-marketing-studio` → `generate_marketing_asset(output_type: "image", product_image_url, prompt: "product launch ad, mood: bold confidence, tagline: '...'")`.

Why: marketing studio's prompt enhancer assembles composition + typography + CTA placement. Product studio is for the product hero itself, marketing studio is for the ad around it.

### "Presenter saying a script" → UGC studio, not generate

```
USER: "Make a 15-second video of me explaining my product"
```

Wrong: `generate_video` with `reference_image_url: <selfie>` — produces motion but no lip-sync and no script-driven delivery.

Right: `halai-ugc-studio` → `generate_ugc_video(script, presenter_image_url, product_image_url?)`.

Why: UGC studio is a dedicated composition pipeline — presenter character, lip-sync to the script, optional product hold. Way better than generic video gen for talking-head use cases.

### "Animate a still" → generate, not marketing studio

```
USER: "Take this image I just made and turn it into a 5-second clip"
```

Wrong: `halai-marketing-studio video` — overkill, applies marketing-specific enhancement to a still that already has its look locked in.

Right: `halai-generate` → `generate_video(prompt: "gentle camera push-in, ambient motion", reference_image_url: <still URL>)`.

Why: when the look is already finalized, the simplest tool wins. Marketing studio is for assembling a video from a product photo + brief, not for animating an existing composition.

---

## 3. Special cases

### Arabic text on images — always marketing studio

When the user wants Arabic characters rendered on an image (a poster, Eid greeting card, Ramadan creative, a product flyer, a Saudi National Day banner, etc.), the agent MUST route to `halai-marketing-studio` with `output_type: "image"`. The user does not need to know the underlying reason; the agent just needs to make the right call.

**Why:** marketing studio routes Arabic-text image jobs to a model family (OpenAI's GPT Image 2 lineage) that ships the strongest on-image typography rendering, including right-to-left Arabic, Persian-style ligatures, and bilingual layouts. General `generate_image` may produce garbled or pseudo-Arabic glyphs on other models.

**Prompt shape:**
```
generate_marketing_asset(
    output_type: "image",
    product_image_url: <user's product or any reference image they uploaded>,
    prompt: "[describe the scene]. Add the Arabic headline: «[exact Arabic text the user wants]»",
    style: <optional cultural cue — "Ramadan luxury", "Saudi heritage", "minimal clean", etc.>
)
```

Include the exact Arabic text the user wants — verbatim, in the prompt — inside quote marks or guillemets so the model sees it as a literal string to render. Don't paraphrase. Don't translate.

**No product photo?** If the user only wants a typography poster (no product), `halai-marketing-studio` still works — pass any neutral reference image they uploaded, or omit `product_image_url` and let the marketing pipeline compose from prompt alone (Halai still routes to the same text-strong model). If the latter, prefer `halai-generate` only if the user explicitly says "no product, just typography" AND the model selection doesn't matter.

**Bilingual layouts (Arabic + English):** same rule — marketing studio. Note both languages in the prompt: `"... headline in Arabic and English. AR: «...» EN: «...»"`.

### Bilingual / RTL UX rules

- Detect the user's language from their first message. Reply in that language.
- Tool arguments (`prompt`, `aspect_ratio`, etc.) stay in English (they're parameter names).
- The values inside `prompt` can be Arabic, English, or mixed — Halai's underlying models handle both.
- Sample prompts in this file's examples lean English for clarity, but Arabic prompts work identically.

### Multi-step chained workflows

When the user describes a workflow that spans multiple skills, chain via the returned URLs.

**"Hero product shot, then ad video":**
1. `halai-product-studio.generate_product_shot(product_image_url, scene_prompt)` → wait → get URL `A`
2. `halai-marketing-studio.generate_marketing_asset(output_type: "video", product_image_url: A, prompt)` → wait → get URL `B`
3. Deliver: both URLs.

**"Train a Halai feel, then post on social":**
1. `halai-product-studio.generate_product_shot(...)` → URL `A`
2. `halai-marketing-studio.generate_marketing_asset(output_type: "image", product_image_url: A, prompt)` → URL `B`
3. `halai-marketing-studio.generate_marketing_asset(output_type: "video", product_image_url: A, prompt)` → URL `C`
4. Deliver all three for the user's IG / TikTok / Meta needs.

**"Image-to-video for pitch deck":**
1. `halai-generate.generate_image(prompt)` → URL `A`
2. `halai-generate.generate_video(prompt: "<motion description>", reference_image_url: A)` → URL `B`

### Multiple variants in one call

Both `halai-product-studio` (`generate_product_shot`) and `halai-generate` (`generate_image`) accept `count: 1–4`. Use this to give the user options in one tool call rather than making them re-prompt.

For more than 4 variants → call the tool again with a slightly altered scene/prompt rather than complaining.

### Reference images

Every tool that accepts a reference image accepts a public `https://` URL OR you can pre-upload via `upload_reference_image` first. The agent should:
- If the user gave a URL → pass directly.
- If the user attached a file → upload via `upload_reference_image`, then use the returned URL.
- If the user described an image they don't have → tell them to upload, OR generate a starter image with `halai-generate` first and pass that URL onward.

---

## 4. Anti-patterns — avoid these

- **❌ Using `halai-generate` for product shots when the user uploaded a product photo.** The product studio gives noticeably better composition and lighting. Always prefer it for product-centric jobs.
- **❌ Using `halai-generate` for images with Arabic / Roman text on them.** Route to marketing studio for typography work. See §3.
- **❌ Skipping `check_generation` and just returning the `asset_id`.** Always call `check_generation` with `wait: true` and return the resolved URL to the user. Never return raw IDs.
- **❌ Polling `check_generation` in a `while` loop.** `wait: true` already blocks server-side until terminal state (~90s). If it returns `timed_out: true`, call ONCE more — never spam.
- **❌ Naming the underlying hosting infrastructure or upstream model IDs in your reply.** Refer to capabilities ("a Halai image model") or creator company ("a Google image model") only. Never name the platforms Halai uses internally to host models, internal queue or worker identifiers, or specific provider/model id strings in the user-facing response.
- **❌ Generating without the user's prompt being clear.** If the user said "make me something" with no scene, ask ONE clarifying question. Don't fabricate a generic.
- **❌ Spending the user's credits on test runs without telling them.** Every generation costs credits. If you're iterating, mention the cost: "this will use ~30 credits."
- **❌ Generating dozens of variants when the user asked for one.** Respect `count` from the user's intent. If unsure, default to 1.
- **❌ Mixing UGC presenter videos with product marketing videos.** They use different aesthetics on purpose. Pick the right pipeline per intent.
- **❌ Returning the assembled / enhanced prompt back to the user.** The user asked for the result, not the prompt that produced it. Show URLs + a one-line summary.

---

## 5. Examples — end-to-end

### "Make a Ramadan greeting card with Arabic text"

```
USER: اعملي بطاقة تهنئة بشهر رمضان مع جملة «رمضان كريم» بخط ذهبي على خلفية فيروزية

AGENT:
→ recognize: image + Arabic text → marketing studio image
→ call: generate_marketing_asset(
      output_type: "image",
      prompt: "Ramadan greeting card, turquoise background with crescent and lantern motifs, Arabic headline in gold calligraphy: «رمضان كريم»",
      style: "Ramadan luxury, minimal, gold + turquoise palette"
   )
→ wait via check_generation
→ deliver: ✓ بطاقة تهنئة رمضانية جاهزة — [URL]
```

### "Fix this product photo — change the background to marble"

```
USER: I uploaded a photo of my serum bottle but the background is messy.
      Can you put it on a clean marble surface?

AGENT:
→ recognize: product image fix → product studio
→ upload_reference_image(<their photo>) → URL
→ call: generate_product_shot(
      product_image_url: <URL>,
      scene_prompt: "product on polished white marble surface, soft daylight from the left, clean editorial composition",
      count: 3
   )
→ wait via check_generation
→ deliver: 3 cleaned-up shots, here are the URLs.
```

### "Ad video for my coffee brand"

```
USER: I have a photo of my coffee bag. Make a 9:16 TikTok ad with the hook
      "Made for slow mornings."

AGENT:
→ recognize: branded video → marketing studio video
→ upload_reference_image(<coffee bag>) → URL
→ call: generate_marketing_asset(
      output_type: "video",
      product_image_url: <URL>,
      prompt: "warm cinematic morning scene, steam rising from a coffee cup, slow push-in on the bag, on-screen hook: «Made for slow mornings»",
      style: "warm, slow, intimate"
   )
→ wait via check_generation (may need a second wait — video jobs can exceed 90s)
→ deliver: ✓ 9:16 TikTok ad ready — [URL]
```

### "Founder video for the team"

```
USER: Here's a selfie. Make a 30-second clip of me saying:
      "Hey team — this week we shipped X and started Y. See you Friday."

AGENT:
→ recognize: presenter + script → UGC studio
→ upload_reference_image(<selfie>) → URL
→ call: generate_ugc_video(
      script: "Hey team — this week we shipped X and started Y. See you Friday.",
      presenter_image_url: <URL>,
      aspect_ratio: "16:9"
   )
→ wait via check_generation
→ deliver: ✓ 30-second team update ready — [URL]
```

---

## 6. When in doubt

- Call `resources/read uri="halai://about"` once to refresh capabilities.
- Call `list_models` if the user asks "what can Halai generate?".
- Call `get_credits` before kicking off an expensive job (large `count`, long video).
- Ask the user ONE clarifying question if intent is genuinely ambiguous. Pick a default and move otherwise.
