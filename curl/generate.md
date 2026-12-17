# Meta Muse Video 2 cURL Examples

Set `POYO_API_KEY` first:

```bash
export POYO_API_KEY="YOUR_POYO_API_KEY_HERE"
```

## 1. Text-to-Video

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-text-to-video.json
```

## 2. Image-to-Video (Opening Frame)

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-image-to-video.json
```

## 3. Reference-to-Video (`@Image1`, `@Image2`, `@Audio1`)

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-reference-to-video.json
```

## 4. Video-to-Video Editing (`@Video1`)

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-video-to-video.json
```

## 5. Continue Video (`video_url`)

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/muse-video-2-continue-video.json
```

## 6. Poll Task Status

```bash
curl -X GET "https://api.poyo.ai/api/generate/status/<TASK_ID>" \
  -H "Authorization: Bearer $POYO_API_KEY"
```
