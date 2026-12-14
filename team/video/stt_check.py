#!/usr/bin/env python3
"""ElevenLabs STT на звуке ролика: печатает слова с временем, сохраняет json. 
  python3 team/video/stt_check.py <ролик.mp4> <out.json>   (нужно право speech_to_text у ключа; 14.12 его нет — 401)"""
import json, subprocess, sys, uuid, urllib.request
src, out = sys.argv[1], sys.argv[2]
wav = out.replace(".json", ".mp3")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-vn", "-ac", "1", "-b:a", "128k", wav], check=True)
b = uuid.uuid4().hex
data = open(wav, "rb").read()
parts = []
for k, v in [("model_id", "scribe_v1"), ("language_code", "en"), ("timestamps_granularity", "word"), ("tag_audio_events", "true")]:
    parts.append(f"--{b}\r\nContent-Disposition: form-data; name=\"{k}\"\r\n\r\n{v}\r\n".encode())
parts.append(f"--{b}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a.mp3\"\r\nContent-Type: audio/mpeg\r\n\r\n".encode() + data + b"\r\n")
parts.append(f"--{b}--\r\n".encode())
req = urllib.request.Request("https://api.elevenlabs.io/v1/speech-to-text", data=b"".join(parts), method="POST",
    headers={"xi-api-key": "proxy-injects-real-key", "Content-Type": f"multipart/form-data; boundary={b}"})
with urllib.request.urlopen(req, timeout=180) as r:
    res = json.loads(r.read())
    print("headers:", {k: v for k, v in r.headers.items() if "cost" in k.lower() or "char" in k.lower()})
json.dump(res, open(out, "w"), indent=1)
print(res.get("text"))
line, t0 = [], None
for w in res["words"]:
    if w["type"] == "spacing": continue
    if t0 is None: t0 = w["start"]
    line.append(w["text"])
    if w["text"].endswith((".", "?", "!")) or w["type"] == "audio_event":
        print(f"{t0:6.2f}-{w['end']:6.2f}  {' '.join(line)}"); line, t0 = [], None
if line: print(f"{t0:6.2f}  {' '.join(line)}")
