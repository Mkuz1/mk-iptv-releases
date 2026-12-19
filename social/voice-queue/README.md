# Voice queue (Mac mini)

Reel voice-overs are made on the Mac mini (Mohamad, 19 Dec 2026), because cloud sessions can't download Piper voices and GitHub Actions may be off.

1. A cloud session adds `<name>.json` here: `{"voice": "the English voice-over text"}` (never Quran, hadith or dua), and pushes.
2. Every 3 minutes the Mac mini (`_mac/voice-queue.sh`, launchd `net.mkapps.voice-queue`) makes `<name>.voice.opus` with Piper and the CC0 voice Joe and pushes it here.
3. The session decodes it to `<name>.voice.wav` and mixes it with `VOICE_WAV_DIR=dir node scripts/reel/redo.cjs list.json out` (mkstaff).

Set up once on the Mac mini: `bash _mac/install.sh`.
