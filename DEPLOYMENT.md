# Инструкции по развертыванию

## Предварительные требования

1. **Flutter SDK** версии 3.10.0 или выше
2. **Android Studio** или **VS Code** с расширением Flutter
3. **Git** для управления версиями
4. **Node.js** (для некоторых инструментов разработки)

## Установка

### 1. Клонирование репозитория
```bash
git clone <repository-url>
cd "5 букв"
```

### 2. Установка зависимостей
```bash
flutter pub get
```

### 3. Генерация кода
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 4. Запуск тестов
```bash
flutter test
```

## Запуск приложения

### Разработка
```bash
flutter run
```

### Использование скрипта
```bash
./run_app.sh
```

### Сборка для релиза

#### Android
```bash
flutter build apk --release
# или для App Bundle
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

## Конфигурация

### Переменные окружения
Создайте файл `.env` в корне проекта:
```env
API_BASE_URL=https://api.moneybox.app
FIREBASE_PROJECT_ID=your-project-id
APPODEAL_APP_KEY=your-appodeal-key
```

### Настройка Firebase
1. Создайте проект в [Firebase Console](https://console.firebase.google.com)
2. Добавьте приложение Android/iOS
3. Скачайте `google-services.json` (Android) и `GoogleService-Info.plist` (iOS)
4. Поместите файлы в соответствующие папки:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

### Настройка Appodeal
1. Зарегистрируйтесь на [Appodeal](https://www.appodeal.com)
2. Создайте приложение
3. Получите App Key
4. Добавьте ключ в конфигурацию

## Структура сборки

### Android
- **Debug**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Release**: `build/app/outputs/flutter-apk/app-release.apk`
- **App Bundle**: `build/app/outputs/bundle/release/app-release.aab`

### iOS
- **Debug**: `build/ios/iphoneos/Runner.app`
- **Release**: `build/ios/iphoneos/Runner.app`

## Мониторинг и аналитика

### Firebase Analytics
- События автоматически отправляются в Firebase
- Просмотр в [Firebase Console](https://console.firebase.google.com)

### Crashlytics
- Автоматический сбор crash-репортов
- Настройка в Firebase Console

## Обновление словарей

1. Обновите файлы в `assets/dictionaries/`
2. Увеличьте версию в `pubspec.yaml`
3. Пересоберите приложение

## Отладка

### Логи
```bash
flutter logs
```

### Профилирование
```bash
flutter run --profile
```

### Анализ производительности
```bash
flutter run --profile --trace-startup
```

## Безопасность

### Подписание приложения

#### Android
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

#### iOS
Настройте в Xcode:
1. Project Settings → Signing & Capabilities
2. Выберите Team и Provisioning Profile

### Обфускация кода
```bash
flutter build apk --obfuscate --split-debug-info=build/app/outputs/symbols
```

## CI/CD

### GitHub Actions
Создайте `.github/workflows/build.yml`:
```yaml
name: Build and Test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test
      - run: flutter build apk --release
```

### Fastlane
Создайте `fastlane/Fastfile` для автоматизации сборки и публикации.

## Мониторинг производительности

### Метрики
- Время запуска приложения
- Использование памяти
- FPS в игре
- Размер APK/IPA

### Инструменты
- Firebase Performance Monitoring
- Flutter Inspector
- Dart DevTools

## Поддержка

При возникновении проблем:
1. Проверьте логи: `flutter logs`
2. Очистите кэш: `flutter clean && flutter pub get`
3. Пересоберите: `flutter build apk --release`
4. Обратитесь к команде разработки

## Контакты

- **Команда разработки**: dev-team@moneybox.app
- **Техническая поддержка**: support@moneybox.app
- **Документация**: [docs.moneybox.app](https://docs.moneybox.app)
