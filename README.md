# Chacha's Happy Buddy (Godot 4 Edition)

Rebuilt from scratch in **Godot 4.8** for toddlers (~3 years old) to tap and play on **iPad** and Web browsers!

- **Play online (GitHub Pages):** https://elvisvans.github.io/happy-buddy-godot/
- **Original HTML/JS version (unchanged):** https://github.com/elvisvans/happy-buddy

## Features
- **Choose Buddy (選夥伴):** 7 cute animal friends — Bunny, Cat, Dog, Axolotl, Baby Shark, Bear, and Pig (tap your buddy to say hello!).
- **Choose Topic (選主題):** 15 topics including All, Food, Feelings, Colors, Numbers 1–20 (with counting, addition, subtraction & clock visuals), Animals, Shapes & Patterns, Home, Playground, Clothes, Animal Treats, Body & Sky, Logic, ABC Phonics, and Read Words.
- **3 Game Modes (三種模式):**
  - **Daily Play (每日挑戰):** Configurable 5/10/15/20 questions with score bar, daily streak, and prize unlocks.
  - **Practice (自由練習):** Endless stress-free play with quick Friend / Topic / Level switching.
  - **Find It (找東西):** 9 illustrated rooms (Home, Playground, Kitchen, Closet, Street, Picnic, Weather, Classroom, Zoo) with gentle hints.
- **3 Difficulty Levels (三個難度):** Easy (2 choices / 4 room items), Medium (3 choices / 6 room items), and Advanced (4 choices + harder questions / 8 room items).
- **Sticker Book (貼紙簿):** 29 unlockable stickers across 3 books with full-screen viewer.
- **Song Book (歌曲庫):** 6 free background tracks + 8 unlockable songs with play/stop controls.
- **Bilingual ZH / EN (中文／英文切換):** One-tap switch between Traditional Chinese (`繁體中文`), English, and Bilingual (`中英雙語`), plus Simplified Chinese (`简体中文`), Mandarin / Cantonese voice selection, and Web Speech TTS.
- **iPad-Friendly UX:** Large rounded touch targets, warm pastel palette, forgiving hint animations, parent gate (1→2→3) for Settings & Reset, and single-threaded Godot Web export compatible with GitHub Pages & iPad Safari.

## Exporting Web Build
1. Open the project in **Godot 4.8** (GL Compatibility renderer).
2. Ensure Web export templates are installed.
3. Export the `Web` preset to `docs/index.html`, and copy `web/hb-bridge.js`, `assets/icons/apple-touch-icon.png`, `assets/music/*.mp3`, and `assets/unlock-music/*.mp3` into `docs/`.
