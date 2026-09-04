# 🌟 LittleSpark (Rainbow Alphabet Adventure) — Project & Tech Overview

**LittleSpark** is a feature-packed, gamified educational Flutter application designed for toddlers and early learners (Ages 2–8). It combines phonics, early math, vocabulary, interactive voice recognition, tracing, mini-games, and a full RPG-style learning adventure with gamified rewards.

---

## 🛠️ Technology Stack

| Layer | Technology / Package | Purpose |
| :--- | :--- | :--- |
| **Framework** | **Flutter** (Dart `>=3.0.0 <4.0.0`) | Cross-platform mobile (iOS / Android), Web & Desktop UI |
| **State Management & Routing** | **GetX** (`^4.6.6`) | Reactive state (`Rx`, `Obx`), Dependency Injection (`Get.put`, `lazyPut`), and Named Route Navigation |
| **Local Database / Storage** | **Hive & Hive Flutter** (`^2.2.3`) | High-performance, lightweight NoSQL key-value database for offline storage (Progress, Mastery, Missions, Settings) |
| **Audio & Sound Effects** | **just_audio** (`^0.10.5`), **audio_session** | Background music, tap feedback, celebration sounds, audio cues |
| **Voice & Speech Services** | **flutter_tts** (`^4.0.2`), **speech_to_text** (`^7.4.0`) | Kid-friendly Text-to-Speech narration, real-time voice recognition & pronunciation scoring |
| **Animation & Visual FX** | **flutter_animate**, **animate_do**, **lottie**, **confetti**, **shimmer**, **flutter_svg** | Smooth physics-based micro-animations, Lottie vector animations, confetti explosions, and shimmer effects |
| **Typography & Theming** | **Google Fonts** (`FredokaOne`, `Nunito`), **Custom SVG/Vector graphics** | Kid-friendly rounded fonts, vibrant color palettes, dark mode styling |
| **Analytics & Notifications** | **Firebase Core**, **Firebase Analytics**, **Firebase Messaging** | Crash monitoring, user telemetry, and push notifications with offline fallback |
| **App Lifecycle & Updates** | **package_info_plus**, **url_launcher**, **permission_handler** | Version checking, force update prompt, and device permission management |

---

## 🏗️ Architecture & Project Structure

The project follows a clean, layered architecture separating **Core**, **Data**, **Presentation**, and **Services**:

```
lib/
├── main.dart                          # App entrypoint, Hive init, Firebase & global services registration
├── app.dart                           # GetMaterialApp setup, themes, and route definitions (AppRoutes)
├── core/
│   ├── constants/                     # Route definitions, asset paths, keys
│   ├── theme/                         # AppColors, AppTextStyles, AppTheme (custom dark vibrant aesthetic)
│   └── utils/                         # HapticUtil, math helpers, sound helpers
├── data/
│   ├── datasources/                   # Static learning content (alphabets, phonics, numbers, animals, fruits, etc.)
│   └── models/                        # Data models (PhonicsModel, AnimalModel, RewardModel, etc.)
├── services/                          # Business logic & hardware interaction services
│   ├── progress_service.dart          # XP, coins, stars, streak, and level tracking (Hive-backed)
│   ├── skill_mastery_service.dart     # Mastery calculation across learning domains
│   ├── kid_voice_service.dart         # Kid-tuned pitch, speed, and voice narration helper
│   ├── pronunciation_evaluation_service.dart # Speech scoring (Levenshtein & phonics matching)
│   ├── audio_service.dart             # Sound effects & background audio player
│   ├── tts_service.dart               # Text-to-Speech engine wrapper
│   ├── notification_service.dart      # Push notifications handler
│   ├── analytics_service.dart         # Firebase analytics wrapper
│   └── force_update_service.dart      # Version verification & update dialog
└── presentation/                      # UI Screens & Controllers (GetX)
    ├── splash/                        # Animated splash & bootstrap check
    ├── home/                          # Main dashboard & interactive learning map
    ├── alphabet/                      # 26 Letters flashcards + Letter Tracing screen
    ├── alphabet_find/                 # Letter discovery & search game
    ├── numbers/                       # 1-20 Number cards, Number Tracing & Early Math
    ├── numbers_find/                  # Number spotting game
    ├── colors_shapes/                 # Color identification, shapes & interactive coloring canvas
    ├── animals/                       # Animals encyclopedia with realistic sounds & facts
    ├── fruits/                        # Fruits & vegetables flashcards & quiz
    ├── vocabulary/                    # First Words, Body Parts & Space Explorer
    ├── learning_adventure/            # RPG-style adventure map, levels, quests, and Story Haven
    ├── voice/                         # Voice lab with pronunciation practice & mic testing
    ├── mini_games/                    # 11 interactive educational mini-games
    ├── rhymes/                        # Nursery rhymes with video/audio player
    ├── rewards/                       # Star store, badges, unlockable avatars & achievements
    └── profile/                       # Kid profile stats, parent dashboard, streaks & mastery overview
```

---

## 🎮 Features & Modules Breakdown

### 1. 🔤 Alphabet & Phonics
* **Interactive Alphabet Cards (A–Z)**: Visual flashcards with phonics, associated words, and native pronunciation.
* **Letter Tracing Canvas**: Touch-based drawing canvas with guide paths and stroke detection to practice writing uppercase and lowercase letters.
* **Alphabet Find**: Time-based visual scavenger hunt for hidden letters.

### 2. 🔢 Numbers & Early Math
* **Number Flashcards (1–20)**: Visual item counters and interactive counting feedback.
* **Number Tracing**: Stroke-by-stroke number handwriting practice.
* **Early Math Arena**: Visual addition, subtraction, comparison (`>`, `<`, `=`), and quantity puzzles.
* **Numbers Find**: Fast-paced number recognition game.

### 3. 🎨 Colors & Shapes
* **Color Palette Learning**: Exploration of primary, secondary, and rainbow colors.
* **Geometric & 3D Shapes**: Circle, square, triangle, polygon, star, etc.
* **Coloring Canvas Widget**: Interactive kid-friendly doodle pad with brush controls and color selection.

### 4. 🦁 Animals & 🍎 Fruits
* **Animals World**: Categorized by Mammals, Birds, Sea Creatures, and Insects with authentic sounds and voiceover facts.
* **Fruits & Veggies Hub**: Nutrition, colors, and spelling with flashcards.

### 5. 🗣️ Voice Lab & Pronunciation Coach
* **Real-time Speech Recognition**: Evaluates child pronunciation using the device microphone.
* **Phonics Matcher & Levenshtein Distance**: Calculates accuracy score and offers encouraging voice feedback ("Great job!", "Try again!").

### 6. 🗺️ Learning Adventure & Story Haven
* **Curated Story Haven**: Interactive audio-visual bedtime and learning stories.
* **Adventure RPG Map**: Progression nodes across multiple worlds (Alphabet Meadow, Number Jungle, Shape Galaxy).
* **Quests & Checkpoint Quizzes**: Boss questions that reward stars and unlock the next path.

### 7. 🕹️ Mini-Games Arcade (11 Games)
1. **Word Scramble**: Unscramble mixed-up letter tiles to spell the emoji clue with hints.
2. **Listen & Choose**: Sound-driven multiple choice listening quiz.
3. **Memory Match**: Card-flipping memory matching puzzle with multiple themes.
4. **Bubble Pop**: Floating letter/number bubbles that pop with celebratory physics.
5. **Color Catcher**: Falling color items caught in matching buckets.
6. **Pattern Logic**: Complete shape and sequence patterns.
7. **Pattern Match**: Match matching tiles and pairs.
8. **Shape Builder**: Geometric Tangram-like shape assembly.
9. **Math Wizard**: Rapid-fire math quiz challenges.
10. **Spin the Wheel**: Daily reward spinner for bonus coins and stars.
11. **Treasure Hunt**: Explore and tap hidden targets.

### 8. 🏆 Gamification & Parent Dashboard
* **Coins, XP & Stars**: Earned through tracing, quizzes, and mini-games.
* **Badges & Achievements**: 10+ unlockable milestones (Master Speller, Math Wizard, Daily Streak Champion).
* **Avatar & Companion Customization**: Unlock new companions with earned coins.
* **Skill Mastery Engine**: Tracks real-time mastery percentage in Alphabet, Math, Shapes, and Vocabulary.
* **Parental Controls**: Sound toggle, reset options, and offline mode.

---

## ⚡ Offline-First & Reliability
* **100% Offline Capable**: All core assets, audio, Hive database, TTS, and games run without internet connectivity.
* **Graceful Degradation**: If Firebase is uninitialized or offline, the app automatically falls back to local storage and offline services without crashing.
