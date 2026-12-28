#!/usr/bin/env python3
"""Voice-over gate for Reels and Shorts.

Usage: python3 social/qa/check_voice.py video.mp4 [more.mp4 ...]
Exit code 0 = every file has a voice-over, 1 = at least one has none.

How it works: speech makes the loudness of the 150-900 Hz band rise and
fall 2.5-8 times a second (syllables). Room sound, birdsong and taps do not (birdsong sits above 900 Hz; the wider 300-3400 Hz band let it pass).
The score is that syllable-rate modulation divided by the 15-40 Hz
modulation. Checked on every Reel since 1 Dec 2026: silent Reels score
about 1.0-1.1, voiced Reels 6-10. A file passes at 3 or more.
Needs ffmpeg and numpy.
"""
import subprocess
import sys

import numpy as np

THRESHOLD = 3.0


def score(path):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "1", "-ar", "16000",
         "-af", "highpass=f=150,highpass=f=150,lowpass=f=900,lowpass=f=900", "-f", "s16le", "-"],
        capture_output=True).stdout
    x = np.frombuffer(raw, np.int16).astype(np.float32)
    hop = 160  # 10 ms
    n = len(x) // hop
    if n < 300:  # no audio track, or under 3 s
        return 0.0
    e = np.sqrt((x[:n * hop].reshape(n, hop) ** 2).mean(1)) + 1e-3
    le = np.log(e)
    le = le - np.convolve(le, np.ones(100) / 100, "same")
    spec = np.abs(np.fft.rfft(le * np.hanning(len(le))))
    f = np.fft.rfftfreq(len(le), 0.01)
    band = spec[(f >= 2.5) & (f <= 8)].mean()
    ref = spec[(f > 15) & (f < 40)].mean()
    return float(band / ref)


def main(paths):
    ok = True
    for p in paths:
        s = score(p)
        verdict = "PASS" if s >= THRESHOLD else "FAIL no voice-over"
        ok &= s >= THRESHOLD
        print(f"{s:6.2f}  {verdict}  {p}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
