# Arab Tili Pro (Flutter)

Arab tilini noldan o'rgatadigan, Duolingo uslubidagi mobil ilova.

## Asosiy funksiyalar

- `Unit -> Lesson -> Challenge` oqimi
- Darslar lock/unlock tizimi
- `XP`, `Streak`, `Hearts` mexanikasi
- Har bir dars yakunida natija va bonus XP
- Arabcha matn uchun audio talaffuz (`flutter_tts`)
- Progress lokal saqlash (`shared_preferences`)
- iOS va Android uchun bir xil Flutter kod bazasi

## Loyiha tuzilmasi

- `lib/models/` - model klasslar (`LearningUnit`, `Lesson`, `LessonChallenge`)
- `lib/data/arabic_course_data.dart` - kurs kontenti (unit va darslar)
- `lib/state/app_state.dart` - global holat, progress va saqlash
- `lib/services/arabic_tts_service.dart` - arabcha ovoz chiqarish xizmati
- `lib/screens/` - UI ekranlar (`Dashboard`, `CoursePath`, `Lesson`, `Stats`)
- `lib/app.dart` - root app konfiguratsiyasi
- `lib/main.dart` - entrypoint

## Ishga tushirish

1. Agar `android/` va `ios/` papkalari yo'q bo'lsa:
   ```bash
   flutter create .
   ```
2. Paketlarni o'rnating:
   ```bash
   flutter pub get
   ```
3. Ilovani ishga tushiring:
   ```bash
   flutter run
   ```

## iOS Build (macOS)

1. Mac'da loyiha ildizida:
   ```bash
   flutter clean
   flutter pub get
   cd ios
   pod install
   cd ..
   ```
2. Xcode'da `ios/Runner.xcworkspace` ni oching.
3. `Signing & Capabilities` ichida:
   - `Bundle Identifier` ni unikal qiling
   - `Team` ni tanlang
4. Build:
   ```bash
   flutter build ios --release
   ```
   yoki App Store uchun:
   ```bash
   flutter build ipa --release
   ```

## Keyingi kengaytirishlar

- Backend va auth (`Firebase Auth + Firestore`)
- Real spaced repetition
- Leaderboard va daily quests
