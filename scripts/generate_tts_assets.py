#!/usr/bin/env python3
"""
LittleSpark - Google Cloud TTS Batch Asset Generator
Generates high-quality human-like audio (.mp3) files using Google Cloud Text-to-Speech API
and stores them into `assets/audio/tts_cache/` for instant offline and zero-latency playback.

Usage:
  python3 scripts/generate_tts_assets.py --key="YOUR_GOOGLE_CLOUD_API_KEY"
  OR (if .env is set):
  python3 scripts/generate_tts_assets.py
"""

import os
import re
import json
import base64
import argparse
import urllib.request
import urllib.error

# Target output directory
OUTPUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio", "tts_cache")

# Voices configuration
VOICE_EN = "en-US-Neural2-F"     # Warm, crystal clear human female
VOICE_HI = "hi-IN-Neural2-A"     # Natural Hindi female

PHRASES = [
    # 🔤 Alphabets (A to Z phonics)
    {"text": "A is for Apple", "lang": "en-US", "voice": VOICE_EN},
    {"text": "B is for Ball", "lang": "en-US", "voice": VOICE_EN},
    {"text": "C is for Cat", "lang": "en-US", "voice": VOICE_EN},
    {"text": "D is for Dog", "lang": "en-US", "voice": VOICE_EN},
    {"text": "E is for Elephant", "lang": "en-US", "voice": VOICE_EN},
    {"text": "F is for Fish", "lang": "en-US", "voice": VOICE_EN},
    {"text": "G is for Giraffe", "lang": "en-US", "voice": VOICE_EN},
    {"text": "H is for Horse", "lang": "en-US", "voice": VOICE_EN},
    {"text": "I is for Ice Cream", "lang": "en-US", "voice": VOICE_EN},
    {"text": "J is for Juice", "lang": "en-US", "voice": VOICE_EN},
    {"text": "K is for Kangaroo", "lang": "en-US", "voice": VOICE_EN},
    {"text": "L is for Lion", "lang": "en-US", "voice": VOICE_EN},
    {"text": "M is for Monkey", "lang": "en-US", "voice": VOICE_EN},
    {"text": "N is for Nest", "lang": "en-US", "voice": VOICE_EN},
    {"text": "O is for Owl", "lang": "en-US", "voice": VOICE_EN},
    {"text": "P is for Panda", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Q is for Queen", "lang": "en-US", "voice": VOICE_EN},
    {"text": "R is for Rabbit", "lang": "en-US", "voice": VOICE_EN},
    {"text": "S is for Star", "lang": "en-US", "voice": VOICE_EN},
    {"text": "T is for Tiger", "lang": "en-US", "voice": VOICE_EN},
    {"text": "U is for Umbrella", "lang": "en-US", "voice": VOICE_EN},
    {"text": "V is for Violin", "lang": "en-US", "voice": VOICE_EN},
    {"text": "W is for Watch", "lang": "en-US", "voice": VOICE_EN},
    {"text": "X is for Xylophone", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Y is for Yacht", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Z is for Zebra", "lang": "en-US", "voice": VOICE_EN},

    # 🔢 Numbers (1 to 20)
    {"text": "Number 1", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 2", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 3", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 4", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 5", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 6", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 7", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 8", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 9", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 10", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 11", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 12", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 13", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 14", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 15", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 16", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 17", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 18", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 19", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Number 20", "lang": "en-US", "voice": VOICE_EN},

    # 🎉 Celebrations & Praises
    {"text": "Great job!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Awesome!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Super star!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "You did it!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Try again!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Keep going!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Wonderful!", "lang": "en-US", "voice": VOICE_EN},
    {"text": "Fantastic!", "lang": "en-US", "voice": VOICE_EN},

    # 🇮🇳 Hindi Praises & Key Words
    {"text": "बहुत बढ़िया!", "lang": "hi-IN", "voice": VOICE_HI},
    {"text": "शानदार!", "lang": "hi-IN", "voice": VOICE_HI},
    {"text": "फिर से कोशिश करो!", "lang": "hi-IN", "voice": VOICE_HI},
    {"text": "शाबाश प्यारे बच्चे!", "lang": "hi-IN", "voice": VOICE_HI},
]

def sanitize_to_filename(text: str) -> str:
    cleaned = re.sub(r'[^a-zA-Z0-9\u0900-\u097F]+', '_', text.strip().lower())
    return re.sub(r'^_+|_+$', '', cleaned) + ".mp3"

def get_api_key(cli_key: str = None) -> str:
    if cli_key and cli_key.strip() and not cli_key.startswith("your_"):
        return cli_key.strip()

    env_path = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".env")
    if os.path.exists(env_path):
        with open(env_path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line.startswith("GOOGLE_CLOUD_TTS_API_KEY="):
                    val = line.split("=", 1)[1].strip().strip('"').strip("'")
                    if val and not val.startswith("your_"):
                        return val
    return ""

def generate_audio(api_key: str, text: str, lang: str, voice: str, output_path: str):
    url = f"https://texttospeech.googleapis.com/v1/text:synthesize?key={api_key}"
    payload = {
        "input": {"text": text},
        "voice": {"languageCode": lang, "name": voice},
        "audioConfig": {
            "audioEncoding": "MP3",
            "speakingRate": 0.95,
            "pitch": 0.0,
            "effectsProfileId": ["small-bluetooth-speaker-class-device"]
        }
    }
    
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST"
    )

    with urllib.request.urlopen(req) as resp:
        if resp.status == 200:
            result = json.loads(resp.read().decode("utf-8"))
            audio_base64 = result.get("audioContent", "")
            if audio_base64:
                with open(output_path, "wb") as out_f:
                    out_f.write(base64.b64decode(audio_base64))
                return True
    return False

def main():
    parser = argparse.ArgumentParser(description="Google Cloud TTS Asset Pre-generator")
    parser.add_argument("--key", help="Google Cloud API Key", default=None)
    args = parser.parse_args()

    api_key = get_api_key(args.key)
    if not api_key:
        print("\n❌ Error: Google Cloud TTS API Key not found!")
        print("Please add your key in .env or run with: python3 scripts/generate_tts_assets.py --key=\"AIzaSy...\"\n")
        return

    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"\n🚀 Generating {len(PHRASES)} human TTS audio files into: {OUTPUT_DIR}")
    print(f"🎙️ Using voices: {VOICE_EN} (English) and {VOICE_HI} (Hindi)\n")

    success_count = 0
    for idx, item in enumerate(PHRASES, 1):
        filename = sanitize_to_filename(item["text"])
        filepath = os.path.join(OUTPUT_DIR, filename)

        if os.path.exists(filepath):
            print(f"[{idx}/{len(PHRASES)}] ⚡ Skipped (already exists): {filename}")
            success_count += 1
            continue

        try:
            ok = generate_audio(api_key, item["text"], item["lang"], item["voice"], filepath)
            if ok:
                print(f"[{idx}/{len(PHRASES)}] ✅ Generated: {filename} ('{item['text']}')")
                success_count += 1
            else:
                print(f"[{idx}/{len(PHRASES)}] ❌ Failed: {item['text']}")
        except urllib.error.HTTPError as e:
            err_msg = e.read().decode('utf-8')
            print(f"[{idx}/{len(PHRASES)}] ❌ HTTP Error ({e.code}): {err_msg}")
        except Exception as e:
            print(f"[{idx}/{len(PHRASES)}] ❌ Error: {e}")

    print(f"\n✨ Done! Successfully generated {success_count}/{len(PHRASES)} assets.\n")

if __name__ == "__main__":
    main()
