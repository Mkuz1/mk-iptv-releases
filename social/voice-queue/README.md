# Voice queue (Mac mini)

Reel voice-overs are made on the Mac mini (Mohamad, 19 Dec 2026), because cloud sessions can't download Piper voices and GitHub Actions may be off.

1. A cloud session adds `<name>.json` here: `{"voice": "the English voice-over text"}` (never Quran, hadith or dua), and pushes.
2. Every 3 minutes the Mac mini (`_mac/voice-queue.sh`, launchd `net.mkapps.voice-queue`) makes `<name>.voice.opus` with Piper and the CC0 voice Joe and pushes it here.
3. The session decodes it to `<name>.voice.wav` and mixes it with `VOICE_WAV_DIR=dir node scripts/reel/redo.cjs list.json out` (mkstaff).

Set up once on the Mac mini: `bash _mac/install.sh`.

## Cloud fallback (since 26 Dec 2026)
If the Mac mini has not answered within 10 minutes (it stopped answering after 25 Dec 10:04 UTC), make the voice in the cloud session instead, so no Reel goes out without a voice:

    pip install piper-tts
    curl -sL -o v.tgz https://github.com/rhasspy/piper/releases/download/v0.0.2/voice-en-us-lessac-medium.tar.gz && tar xzf v.tgz
    echo "<text>" | python3 -m piper -m en-us-lessac-medium.onnx -f <dir>/<name>.voice.wav --sentence-silence 0.3

Then mix as usual (VOICE_WAV_DIR=<dir>). Lessac (public domain) is a different voice from Joe; Joe's model is on Hugging Face, which cloud sessions can't reach.
