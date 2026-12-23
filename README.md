# flutter-habit-pulse-app

![CI](https://github.com/ggscavazza/flutter-habit-pulse-app/actions/workflows/ci.yml/badge.svg)

## English
**Mid-level Flutter / Dart project** featuring an offline-first habit tracker with a pure Dart streak calculation engine (`lib/habit_streak.dart`), an interactive **Material 3 UI** (`lib/main.dart`), and both **unit + widget tests**.

### Features
- Pure Dart consecutive streak calculator (`currentStreak`, `longestStreak`, `completionRate`)
- Dark Material 3 dashboard with live summary cards (`Active Habits`, `Best Streak`, `Avg Rate`)
- Interactive today toggle recomputing streaks instantly
- Create & delete habits with input validation and SnackBar feedback
- Verified with `flutter test` (unit + widget coverage)

### Run Tests
```bash
flutter pub get
flutter test
```

### Run App
```bash
flutter run
```

---

## Português
**Projeto Flutter / Dart (Pleno)** com rastreador de hábitos offline-first, motor puro em Dart para cálculo de sequências (`lib/habit_streak.dart`), interface interativa em **Material 3** (`lib/main.dart`) e **testes unitários + de widget**.

### Funcionalidades
- Motor puro em Dart para streaks (`currentStreak`, `longestStreak`, `completionRate`)
- Dashboard Material 3 escuro com métricas ao vivo (`Active Habits`, `Best Streak`, `Avg Rate`)
- Toggle diário recalculando streaks instantaneamente
- Criação e remoção de hábitos com validação e feedback via SnackBar
- Verificado com `flutter test` (cobertura unitária + widget)

### Executar Testes
```bash
flutter pub get
flutter test
```

### Executar App
```bash
flutter run
```
