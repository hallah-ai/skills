# Halai Skills — Cookbook

Real workflows that combine the skills end-to-end. Each recipe is what you say to the agent + what the agent does + tips.

---

## Recipe 1 — Hero product shot to ad campaign

**What it does:** One product photo → 3 studio variants on different backgrounds → 1 picked → reused as the source for a 9:16 marketing video. From a flat product shot to a publishable ad in one session.

**Why this is powerful:** Replaces the photographer + the editor for paid-social iteration. The product stays consistent across every output because the marketing step uses the studio-shot URL as `reference_image_url`.

**What you say:**

```
I have a photo of my candle [./candle.jpg]. Give me 3 studio shots
on different surfaces — wood, marble, concrete — then turn the best
one into a 9:16 marketing video with the line "Burn slow, live slower."
```

**What the agent does:**

1. **Studio shots** (`halai-product-studio`):
   - Calls `generate_product_shot` with `product_image_url: <upload of ./candle.jpg>`, `scene_prompt: "studio photo on warm-toned aged oak, soft window light from the left"`, `count: 1`.
   - Repeats for marble and concrete (or asks once for the user's preferred surface ordering).
   - Waits via `check_generation` with `wait: true` after each.
   - Delivers 3 URLs as a bulleted list.

2. **User picks one** (the marble shot, say).

3. **Marketing video** (`halai-marketing-studio`):
   - Calls `generate_marketing_asset` with `product_image_url: <marble shot URL from step 1>`, `prompt: "warm cinematic ad, slow push-in, candle flame flickers, on-screen tagline: Burn slow, live slower"`, `output_type: "video"`.
   - Waits via `check_generation`.
   - Delivers the video URL.

**Tips:**

- Studio shots are cheaper than marketing video. Iterate on the product step until the source frame is right, then commit to the marketing step.
- For paid-social variants, ask for the same `prompt` with three different `aspect_ratio` values — `9:16` for TikTok / Reels, `1:1` for IG feed, `16:9` for YouTube pre-roll.
- The marketing tool can also produce stills (`output_type: "image"`); useful for static banners and email headers.

---

## Recipe 2 — UGC ad from a presenter selfie

**What it does:** Upload a presenter photo and a short script → get back a vertical UGC clip of the presenter saying the line.

**Why this is powerful:** Solves the "we need a face on camera" problem without booking talent or recording. Same selfie can be reused across an entire campaign for consistent presenter identity.

**What you say:**

```
Here's a photo of me [./me.jpg]. Make a 9:16 UGC clip where I say:
"This is the only candle I've used for the last six months —
seriously, every other one feels gimmicky now."
```

**What the agent does:**

1. **UGC composition** (`halai-ugc-studio`):
   - Calls `generate_ugc_video` with `script: "..."`, `presenter_image_url: <upload of ./me.jpg>`, `aspect_ratio: "9:16"`.
   - Waits via `check_generation` with `wait: true` (the default timeout of 90s is usually enough; long jobs may need a second `wait` call).
   - Delivers the video URL.

2. **Optional second variant.** If the user asks for a product on screen ("hold the candle while saying it"), the agent runs the same tool with `product_image_url` set.

**Tips:**

- Keep scripts short — ~150 words per minute is natural pace. A 15-second UGC clip is ~35 words.
- Match script tone to the presenter photo's energy. A studio-lit, formal selfie won't sell a casual, off-the-cuff hook.
- Reuse the same presenter image across multiple scripts to build a consistent personal-brand thread.

---

## Recipe 3 — Image-to-video for moodboards and pitches

**What it does:** Generate a still concept → animate it. Useful for pitch decks, mood films, and "what if the brand looked like X" boards.

**Why this is powerful:** The first image takes seconds and locks the look. The animate step turns a static idea into something the client can react to emotionally.

**What you say:**

```
Generate a quiet-luxury image of a Saudi coffee cup on dark stone with
golden-hour light, then animate it as a 5-second slow push-in.
```

**What the agent does:**

1. **Still image** (`halai-generate`):
   - Calls `generate_image` with `prompt: "..."`, `aspect_ratio: "16:9"`, `count: 1`.
   - Waits, delivers the URL.

2. **Animate the still** (`halai-generate`):
   - Calls `generate_video` with `prompt: "slow push-in, 5 seconds, ambient steam motion"`, `reference_image_url: <URL from step 1>`, `aspect_ratio: "16:9"`, `duration_seconds: 5`.
   - Waits, delivers the URL.

**Tips:**

- Image-to-video preserves composition way better than text-only video generation. Always do the still first if look-and-feel matters.
- Bilingual prompts work — describe in Arabic if that captures the cultural detail better; Halai handles it.
- For longer multi-shot pieces, generate several stills first, then animate each as a separate 5–10s clip and stitch externally.

---

## Quick reference — which recipe for what

| Goal | Recipe | Skills used |
|---|---|---|
| Brand campaign from a product photo | #1 Hero → Ad | `halai-product-studio` → `halai-marketing-studio` |
| Presenter UGC from a selfie + a script | #2 UGC | `halai-ugc-studio` |
| Pitch board: still concept → animated | #3 Image-to-Video | `halai-generate` twice |

## Patterns these recipes share

1. **Studio-quality first frame, then animate.** Image steps are cheap; video steps are expensive. Iterate on the still, commit on the motion.
2. **Reuse URLs across skills.** Every `generate_*` call returns a hosted URL that any other skill can accept as a `reference_image_url` or `product_image_url`. Chain ruthlessly.
3. **One wait call, not a poll loop.** `check_generation` with `wait: true` is the only correct way to wait. Polling burns tokens and serves no purpose.
4. **Stay specific.** Vague prompts → mediocre output. Reference an aesthetic, a time of day, a camera move. Halai's models reward intent.
