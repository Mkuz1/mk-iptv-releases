# Reel queue (Mac mini): posts with the cartoon Richard

Since 28 Dec 2026 (Mohamad) the official cartoon Richard is in every post of every app. In Mushaf and Islamic Azkar he wears the white kandura and ghutra (approved 28 Dec 2026), picked from the app name, so always give the real app name; he never recites Quran, hadith or dua. He is drawn on the Mac mini, free, with no credits.

1. Push `<name>.json` here (small letters, digits, `-`), with any screenshots next to it. A screenshot or icon is `"github:REPO/path.png"` or the file name of a picture in this folder.
2. Within about 3 to 6 minutes the Mac mini pushes back `<name>.mp4` (finished Reel: voice, captions, natural sound) or `<name>-1.jpg`, `<name>-2.jpg` (photo post, 1080x1350). If it fails: `<name>.error.txt`; delete that file to try again.

Reel:

    { "format": "9x16", "lang": "en", "voice": { "engine": "elevenlabs", "lang": "en", "sample": "voice-b" }, "sound": { "app": "mk-pdf" },
      "app": { "name": "MK PDF", "icon": "github:REPO/icon.png", "url": "mkpdf.pages.dev" },
      "scenes": [ { "type": "host", "say": "Hook line, Richard alone" },
                  { "type": "phone", "shot": "screen.png", "say": "One line about this screen", "tap": { "x": 0.5, "y": 0.4 } },
                  { "type": "outro", "title": "Free", "cta": "Try it today", "seconds": 2.6 } ] }

`lang` is the caption language; when it differs from the voice, add `"caption"` to each scene. `tap` (optional) is where he points.

Photo post:

    { "lang": "en", "app": { "name": "MK PDF", "icon": "github:REPO/icon.png", "url": "mkpdf.pages.dev" },
      "slides": [ { "title": "Headline", "text": "One short line", "shot": "screen.png", "pose": "point" } ] }

Poses: `point`, `open`, `wave`, `stand`. Real app screens and true facts only; never Quran, hadith or dua in his lines; no "Presented by Richard" or "Made with AI" in a Reel.
