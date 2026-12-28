# Social QA gate

Every video (Reel, Short, re-upload) must pass `check_voice.py` before it is
scheduled anywhere, including re-uploads of older Reels:

    python3 social/qa/check_voice.py path/to/reel.mp4

FAIL means no voice-over: do not post it. Add the voice first (reel-queue or
voice-queue), then check again. Added 28 Dec 2026 after the silent 19 Dec MK
Cards Reel was re-uploaded to Facebook.
