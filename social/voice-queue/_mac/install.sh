#!/bin/bash
# One-time setup on the Mac mini: Piper + voice Joe (CC0), a clone of the queue, and the launchd job (every 3 min).
set -e
BASE="$HOME/MKVideo/voice-queue"; mkdir -p "$BASE/voices" "$HOME/MKVideo/logs"
export PATH="$HOME/MKVideo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
[ -x "$BASE/.venv/bin/python" ] || python3 -m venv "$BASE/.venv"
"$BASE/.venv/bin/pip" install -q --upgrade pip piper-tts==1.9.0
[ -f "$BASE/voices/en_US-joe-medium.onnx" ] || "$BASE/.venv/bin/python" -m piper.download_voices --data-dir "$BASE/voices" en_US-joe-medium
[ -d "$BASE/mk-iptv-releases/.git" ] || git clone -q --depth 1 --branch claude/project-thread-t7uqul https://github.com/Mkuz1/mk-iptv-releases.git "$BASE/mk-iptv-releases"
P="$HOME/Library/LaunchAgents/net.mkapps.voice-queue.plist"
cat > "$P" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>net.mkapps.voice-queue</string>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$BASE/mk-iptv-releases/social/voice-queue/_mac/voice-queue.sh</string></array>
<key>StartInterval</key><integer>180</integer>
<key>RunAtLoad</key><true/>
<key>StandardOutPath</key><string>$HOME/MKVideo/logs/voice-queue.log</string>
<key>StandardErrorPath</key><string>$HOME/MKVideo/logs/voice-queue.log</string>
</dict></plist>
PL
launchctl bootout "gui/$(id -u)/net.mkapps.voice-queue" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$P"
echo "voice queue installed"
