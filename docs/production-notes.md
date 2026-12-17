# Meta Muse Video 2 API production notes

## Confirmed contract

- Endpoint: `POST /api/generate/submit`
- Unified Model ID: `muse-video-2` (auto-routes across Text-to-Video, Image-to-Video, Reference-to-Video, Video-to-Video, and Continue-Video based on `input` media fields)
- Authentication: `Authorization: Bearer <POYO_API_KEY>`
- Status: `GET /api/generate/status/{task_id}`
- Output: `720p` 24 fps H.264 MP4 with synchronized native AAC audio

## Input limits

| Field | Requirement | Constraint |
| --- | --- | --- |
| `prompt` | required | Non-empty scene description. Supports case-sensitive 1-based tags (`@Image1`–`@Image20`, `@Video1`–`@Video5`, `@Audio1`–`@Audio5`) and double-quoted dialogue (`"..."`). |
| `duration` | optional | Integer seconds, `4`–`30`; default `5`. For `video_url`, sets the length of the newly generated continuation segment. |
| `resolution` | optional | `720p` (default). |
| `aspect_ratio` | optional | `16:9`, `9:16`, `1:1`, `4:3`, `3:4`, or `21:9`. Defaults to `16:9` for T2V/R2V; omit for I2V/V2V/Continue to match the closest supported ratio of the input media. |
| `image_urls` | I2V only | Exactly `1` public HTTP/HTTPS opening-frame image URL. |
| `reference_image_urls` | R2V / V2V / Continue | `1`–`20` public HTTP/HTTPS image URLs mapped sequentially to `@Image1`–`@Image20`. |
| `reference_audio_urls` | R2V / V2V / Continue | `1`–`5` public HTTP/HTTPS audio URLs mapped sequentially to `@Audio1`–`@Audio5` (first `30`s used each). |
| `reference_video_urls` | V2V only | `1`–`5` public HTTP/HTTPS source video URLs mapped to `@Video1`–`@Video5` (each `>= 4`s, `<= 30`s combined). |
| `video_url` | Continue only | Single public HTTP/HTTPS source video URL (`>= 4`s; clips over `30`s use the final `30`s as context). |

All media URLs must be publicly accessible HTTP or HTTPS links. Keep model parameters inside `input` and `callback_url` at the top level.

## Billing rules

- Rate: **14.4 credits/s (`$0.072/s`)** at `720p` (1 credit = `$0.005`), 10% below Meta's `$0.08/s` official rate.
- **T2V / I2V / R2V**: `14.4 × duration` (up to 20 reference images and 5 audio clips included at no extra cost).
- **V2V (`reference_video_urls`)**: `14.4 × (input_video_seconds + duration)`.
- **Continue (`video_url`)**: `14.4 × (min(input_video_seconds, 30) + duration)`.
- Failed tasks refund automatically (`credits_amount: 0`).

## Operational checklist

- Keep `POYO_API_KEY` in a server-side secret manager; never expose it in client code.
- Validate `duration` (`4`–`30`), `aspect_ratio`, and reference array bounds before submitting.
- Persist `data.task_id` immediately after submission; according to Meta's docs, renders typically take 1–4 minutes depending on duration and references.
- Use 5-second polling only during development; configure top-level `callback_url` webhooks in production.
- Make webhook handlers idempotent and copy finished MP4 links to your own durable storage promptly.

## Failure handling

Treat non-2xx HTTP responses and any API `code` other than `200` as errors; some validation errors return HTTP 200 with `code: 400`. Preserve the HTTP status, API `code`, and a redacted response body for debugging.

Schema: [PoYo API documentation](https://docs.poyo.ai/api-manual/video-series/muse-video-2?utm_source=github&utm_medium=social&utm_campaign=muse-video-2-launch)
