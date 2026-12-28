#!/bin/bash
# MK Apps voice queue, run on the Mac mini every 3 minutes by launchd (net.mkapps.voice-queue).
# Cloud sessions can't download Piper voices, so they put a job here: social/voice-queue/<name>.json with a "voice"
# text. This makes <name>.voice.opus with Piper (free, offline) and the CC0 voice Joe, the same settings as
# mkstaff scripts/reel/ambience.cjs (length scale 0.88, 0.18 s between sentences), and pushes it back.
# The cloud session then mixes it into the Reel (VOICE_WAV_DIR, scripts/reel/redo.cjs). Logs: ~/MKVideo/logs/voice-queue.log
set -u
BASE="$HOME/MKVideo/voice-queue"
REPO="$BASE/mk-iptv-releases"
BRANCH="claude/project-thread-t7uqul"
PY="$BASE/.venv/bin/python"
VOICE="$BASE/voices/en_US-joe-medium.onnx"
export PATH="$HOME/MKVideo/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
ts() { date -u +%Y-%m-%dT%H:%M:%S; }
cd "$REPO" || { echo "$(ts) no repo at $REPO"; exit 1; }
git fetch -q --depth 1 origin "$BRANCH" || { echo "$(ts) fetch failed"; exit 1; }
git checkout -q -B "$BRANCH" FETCH_HEAD
Q=social/voice-queue
made=()
for job in "$Q"/*.json; do
  [ -e "$job" ] || continue
  name=$(basename "$job" .json)
  case "$name" in *[!a-z0-9-]*) echo "$(ts) skip bad name $name"; continue;; esac
  [ -e "$Q/$name.voice.opus" ] && continue
  text=$("$PY" -c 'import json,sys; print(" ".join(str(json.load(open(sys.argv[1]))["voice"]).split())[:600])' "$job") || continue
  [ -n "$text" ] || continue
  wav="$BASE/tmp-$name.wav"
  if printf '%s' "$text" | "$PY" -m piper -m "$VOICE" -f "$wav" --length-scale 0.88 --sentence-silence 0.18 >/dev/null 2>>"$HOME/MKVideo/logs/voice-queue.err" \
     && ffmpeg -hide_banner -loglevel error -y -i "$wav" -c:a libopus -b:a 64k "$Q/$name.voice.opus"; then
    made+=("$Q/$name.voice.opus"); echo "$(ts) made $name"
  else
    echo "$(ts) FAILED $name (see voice-queue.err)"
  fi
  rm -f "$wav"
done
if [ ${#made[@]} -gt 0 ]; then
  git add "${made[@]}" && git commit -q -m "Voice-overs made on the Mac mini: ${#made[@]}" && git push -q origin "HEAD:$BRANCH" && echo "$(ts) pushed ${#made[@]}"
fi

# Reels and photo posts with the cartoon Richard (Mohamad, 28 Dec 2026): jobs in social/reel-queue/, see its README.
RQ=social/reel-queue
MAKE="$HOME/MKVideo/mk-publish/video/runner/reel-queue.mjs"
export PATH="$HOME/.local/bin:$PATH"
if [ -d "$RQ" ] && [ -f "$MAKE" ]; then
  out=$(node "$MAKE" "$RQ") || echo "$(ts) reel queue failed"
  if [ -n "$out" ]; then
    echo "$(ts) reel queue made: $(echo "$out" | tr '\n' ' ')"
    git add "$RQ" && git commit -q -m "Cartoon Richard posts made on the Mac mini" && git push -q origin "HEAD:$BRANCH" && echo "$(ts) reel queue pushed"
  fi
fi
