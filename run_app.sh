#!/bin/bash

# Скрипт для запуска игры "5 букв"

echo "🎮 Запуск игры '5 букв' для Moneybox..."

# Проверяем наличие Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter не найден. Установите Flutter SDK."
    exit 1
fi

# Проверяем версию Flutter
FLUTTER_VERSION=$(flutter --version | head -n 1 | cut -d' ' -f2)
echo "📱 Flutter версия: $FLUTTER_VERSION"

# Устанавливаем зависимости
echo "📦 Установка зависимостей..."
flutter pub get

# Генерируем код
echo "🔧 Генерация кода..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Запускаем тесты
echo "🧪 Запуск тестов..."
flutter test

# Запускаем приложение
echo "🚀 Запуск приложения..."
flutter run
