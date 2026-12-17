# Meta Muse Video 2 API: cURL, Python, and Node.js Examples

[![Meta Muse Video 2 on PoYo](https://img.shields.io/badge/Try%20on%20PoYo-muse--video--2-8b5cf6)](https://poyo.ai/models/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch) [![API docs](https://img.shields.io/badge/API-docs-22d3ee)](https://docs.poyo.ai/api-manual/video-series/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch) [![Check](https://github.com/PoyoAPI/Muse-Video-2-API/actions/workflows/check.yml/badge.svg)](https://github.com/PoyoAPI/Muse-Video-2-API/actions/workflows/check.yml)

Runnable examples for Meta's **Meta Muse Video 2** model through PoYo's async REST API: generate, edit, and continue **4–30 second** `720p` 24 fps H.264 MP4 videos with **synchronized native AAC audio** (dialogue, lip-sync, foley, ambience, music) across **five automatically routed workflows** under a single model ID (`muse-video-2`) at **14.4 credits/s (`$0.072/s`)** — 10% below official pricing.

**Answer:** To call the Meta Muse Video 2 API, send a server-side request to `POST https://api.poyo.ai/api/generate/submit` with `model: "muse-video-2"` and a PoYo API key, then poll `GET https://api.poyo.ai/api/generate/status/{task_id}` (or set top-level `callback_url` for webhook delivery). The examples in this repository run with Python 3.9+, Node.js 22+, or cURL with zero third-party dependencies.

Last verified against the live PoYo schema and pricing on **December 17, 2026**.

## Meta Muse Video 2 at a glance

- **Unified Model ID:** `muse-video-2` — automatically routes by input media parameters across **Text-to-Video**, **Image-to-Video**, **Reference-to-Video**, **Video-to-Video Editing**, and **Continue Video**
- **Output:** `720p` 24 fps H.264 MP4, **4–30 whole seconds** (default `5`), across 6 aspect ratios (`16:9`, `9:16`, `1:1`, `4:3`, `3:4`, `21:9`)
- **Native Audio:** synchronized AAC spoken dialogue (enclose speech in double quotes), sound effects, ambience, and music in every render
- **Multimodal References:** up to **20 reference images** (`@Image1`–`@Image20`), **5 source videos** (`@Video1`–`@Video5`), and **5 audio clips** (`@Audio1`–`@Audio5`, first 30s used each) via case-sensitive 1-based prompt tags
- **Pricing:** `14.4 credits/s` (`$0.072/s`) at `720p` — 10% below Meta's `$0.08/s` official list rate, and ~18% off (`~$0.0655/s`) with the `$1,250` (+10% bonus) credit pack; up to 20 image and 5 audio references included
- **Benchmark (Artificial Analysis Video Arena v2.1, Dec 17, 2026):** #1 on AA-Video-T2V v2.1 (1260 Elo), #1 on AA-Video-T2V-Silent v2.1 (1248 Elo), #1 on AA-Video-I2V-Silent v2.1 (1184 Elo), and #3 on AA-Video-I2V v2.1 (1185 Elo)

## Quickstart

1. Create an API key in the [PoYo dashboard](https://poyo.ai/dashboard/api-key?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch).
2. Copy `.env.example` to `.env` and replace the placeholder, or export `POYO_API_KEY`.
3. Run one of the examples. Each submits the task and polls until `finished` or `failed`.

```dotenv
POYO_API_KEY=YOUR_POYO_API_KEY_HERE
POYO_BASE_URL=https://api.poyo.ai
```

### Python

```bash
python python/generate.py
python python/generate.py payloads/muse-video-2-reference-to-video.json
```

[`python/generate.py`](python/generate.py) uses only the Python standard library.

### Node.js

```bash
node node/index.mjs
node node/index.mjs payloads/muse-video-2-video-to-video.json
```

### cURL

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-text-to-video.json
```

All five workflow cURL commands and status polling are in [curl/generate.md](curl/generate.md).

## Example requests

Every file in [`payloads/`](payloads) is a complete request body using public media URLs, so it runs as-is.

| File | Workflow | Settings | Credits (USD) |
| --- | --- | --- | --- |
| [`muse-video-2-text-to-video.json`](payloads/muse-video-2-text-to-video.json) | Text-to-video | 720p, 5 s, 16:9 | 72.0 ($0.36) |
| [`muse-video-2-image-to-video.json`](payloads/muse-video-2-image-to-video.json) | Opening-frame I2V | 720p, 5 s, 1 image | 72.0 ($0.36) |
| [`muse-video-2-reference-to-video.json`](payloads/muse-video-2-reference-to-video.json) | Multimodal R2V | 720p, 6 s, 2 images + 1 audio | 86.4 ($0.432) |
| [`muse-video-2-video-to-video.json`](payloads/muse-video-2-video-to-video.json) | Video-to-video edit | 720p, 5 s input + 5 s output | 144.0 ($0.72) |
| [`muse-video-2-continue-video.json`](payloads/muse-video-2-continue-video.json) | Continue video | 720p, 5 s input + 5 s output | 144.0 ($0.72) |

## Request fields

Keep model parameters inside `input` and put `callback_url` at the top level of the request body.

| Field | Requirement | Meaning |
| --- | --- | --- |
| `prompt` | required | Scene description, camera motion, dialogue (in double quotes), and sound cues. Supports `@Image1`–`@Image20`, `@Video1`–`@Video5`, `@Audio1`–`@Audio5`. |
| `duration` | optional | Whole seconds from `4` to `30` (default `5`). For `video_url`, length of the newly generated segment. |
| `resolution` | optional | `720p` (default). |
| `aspect_ratio` | optional | `16:9`, `9:16`, `1:1`, `4:3`, `3:4`, or `21:9`. Defaults to `16:9` for T2V/R2V; omit for I2V/V2V/Continue to match input media proportions. |
| `image_urls` | I2V | Exactly `1` public opening-frame image URL. |
| `reference_image_urls` | R2V / V2V / Continue | `1`–`20` public image URLs mapped to `@Image1`–`@Image20`. |
| `reference_audio_urls` | R2V / V2V / Continue | `1`–`5` public audio URLs mapped to `@Audio1`–`@Audio5` (first 30s used each). |
| `reference_video_urls` | V2V | `1`–`5` public source video URLs mapped to `@Video1`–`@Video5` (each ≥4s, ≤30s combined). |
| `video_url` | Continue | Single public source video URL (≥4s; clips >30s use the final 30s as context). |

All media URLs must be public HTTP or HTTPS links; upload local files first with [File Management](https://docs.poyo.ai/api-manual/file-series/upload-url?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch).

## Pricing

Billing is `14.4 credits/s` (`$0.072/s`) at `720p` (1 credit = `$0.005`). Native audio and up to 20 image + 5 audio references are included.

| Tier | PoYo Pay-As-You-Go | $1,250 Top-Up (+10% Bonus) | Official List |
| --- | --- | --- | --- |
| `720p` output (all 5 modes) | 14.4 credits/s ($0.072/s) | ~$0.0655/s | $0.08/s |

### Cost examples (Pay-As-You-Go)

| Workflow | Formula | Example | Cost |
| --- | --- | --- | --- |
| Text / Image / Reference to Video | `14.4 × duration` | 5 s / 10 s / 30 s | 72 cr ($0.36) / 144 cr ($0.72) / 432 cr ($2.16) |
| Video-to-Video Editing | `14.4 × (input_s + duration)` | 5 s in + 5 s out | 144 cr ($0.72) |
| Continue Video | `14.4 × (min(input_s, 30) + duration)` | 5 s in + 5 s out / 30 s + 30 s | 144 cr ($0.72) / 864 cr ($4.32) |

Confirm current rates on the [model page](https://poyo.ai/models/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch) before a production rollout.

## Async production flow

```text
submit -> persist data.task_id -> poll during development -> receive callback_url webhook in production
```

Submission returns `status: "not_started"`. Treat `finished` and `failed` as terminal states; outputs are in `files`, failures carry `error_message`, and failed tasks refund automatically (`credits_amount: 0`). Copy finished videos to durable storage promptly.

## Common errors

Always check `code` in the JSON response body as well as the HTTP status: some validation errors return HTTP 200 with `code: 400`.

| `code` | Meaning and fix |
| --- | --- |
| 400 | Invalid field (e.g. `duration` outside 4–30, >20 `reference_image_urls`, >5 `reference_audio_urls`, or source video <4s). |
| 401 | Missing or invalid key: send `Authorization: Bearer <POYO_API_KEY>`. |
| 402 | Insufficient credits: top up in the [dashboard](https://poyo.ai/dashboard?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch). |
| 429 | Rate limit exceeded. Back off and retry. |
| 500, 502, 503 | Server or upstream error. Retry with backoff. |

See [error codes](https://docs.poyo.ai/api-manual/error-codes?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch) and [docs/production-notes.md](docs/production-notes.md).

## Links

- [Meta Muse Video 2 model page & Playground](https://poyo.ai/models/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
- [Meta Muse Video 2 API reference](https://docs.poyo.ai/api-manual/video-series/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
- [Meta Muse Video 2 API overview & launch hub](https://poyo.ai/hub/muse-video-2-api?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
- [Meta Muse Video 2 multimodal references & editing guide](https://poyo.ai/hub/muse-video-2-api-multimodal-references-editing?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
- [Meta Muse Video 2 API pricing breakdown](https://poyo.ai/hub/muse-video-2-api-pricing?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
