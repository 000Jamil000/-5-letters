import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _soundEnabled = true;
  bool _hapticEnabled = true;
  bool _colorBlindMode = false;
  bool _hardMode = false;
  String _selectedLanguage = 'ru';
  int _notificationHour = 19;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Настройки',
          style: AppTextStyles.headlineMedium,
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGameSettingsSection(),
          const SizedBox(height: 24),
          _buildAccessibilitySection(),
          const SizedBox(height: 24),
          _buildNotificationSection(),
          const SizedBox(height: 24),
          _buildLanguageSection(),
          const SizedBox(height: 24),
          _buildAboutSection(),
        ],
      ),
    );
  }

  Widget _buildGameSettingsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Игровые настройки',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Звуки'),
              subtitle: const Text('Включить звуковые эффекты'),
              value: _soundEnabled,
              onChanged: (value) {
                setState(() {
                  _soundEnabled = value;
                });
              },
              activeColor: AppColors.primary,
            ),
            SwitchListTile(
              title: const Text('Вибрация'),
              subtitle: const Text('Включить тактильную обратную связь'),
              value: _hapticEnabled,
              onChanged: (value) {
                setState(() {
                  _hapticEnabled = value;
                });
              },
              activeColor: AppColors.primary,
            ),
            SwitchListTile(
              title: const Text('Хард-мод'),
              subtitle: const Text('Все найденные буквы должны использоваться'),
              value: _hardMode,
              onChanged: (value) {
                setState(() {
                  _hardMode = value;
                });
              },
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessibilitySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Доступность',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Режим для дальтоников'),
              subtitle: const Text('Альтернативные индикаторы цветов'),
              value: _colorBlindMode,
              onChanged: (value) {
                setState(() {
                  _colorBlindMode = value;
                });
              },
              activeColor: AppColors.primary,
            ),
            ListTile(
              title: const Text('Увеличить шрифт'),
              subtitle: const Text('Сделать текст крупнее'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showFontSizeDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Уведомления',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Напоминание о слове дня'),
              subtitle: Text('Каждый день в $_notificationHour:00'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showTimePicker();
              },
            ),
            SwitchListTile(
              title: const Text('Push-уведомления'),
              subtitle: const Text('Получать напоминания'),
              value: true,
              onChanged: (value) {
                // TODO: Implement push notifications
              },
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Язык',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedLanguage,
              decoration: const InputDecoration(
                labelText: 'Язык словаря',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'ru',
                  child: Text('Русский'),
                ),
                DropdownMenuItem(
                  value: 'uk',
                  child: Text('Украинский'),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Text('English'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedLanguage = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'О приложении',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Версия'),
              subtitle: const Text('1.0.0'),
              leading: const Icon(Icons.info_outline),
            ),
            ListTile(
              title: const Text('Правила игры'),
              subtitle: const Text('Как играть в "5 букв"'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showRulesDialog();
              },
            ),
            ListTile(
              title: const Text('Обратная связь'),
              subtitle: const Text('Сообщить об ошибке'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showFeedbackDialog();
              },
            ),
            ListTile(
              title: const Text('Политика конфиденциальности'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showPrivacyDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Размер шрифта'),
        content: const Text('Функция будет добавлена в следующих версиях'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _showTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _notificationHour, minute: 0),
    ).then((time) {
      if (time != null) {
        setState(() {
          _notificationHour = time.hour;
        });
      }
    });
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Правила игры'),
        content: const SingleChildScrollView(
          child: Text(
            '🎯 Цель: Отгадайте слово из 5 букв за 6 попыток\n\n'
            '🟩 Зеленый - буква на правильном месте\n'
            '🟨 Желтый - буква есть в слове, но в другом месте\n'
            '⬛ Серый - буквы нет в слове\n\n'
            '💡 Подсказки:\n'
            '• Каждое слово должно существовать в словаре\n'
            '• Повторяющиеся буквы учитываются\n'
            '• Слово дня меняется в полночь\n'
            '• Одна игра в день для слова дня\n\n'
            '🏆 Награды:\n'
            '• Коины за победу\n'
            '• Бонусы за стрики\n'
            '• Подсказки за коины',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Обратная связь'),
        content: const Text(
          'Нашли ошибку или есть предложения?\n\n'
          'Напишите нам на:\n'
          'support@moneybox.app\n\n'
          'Мы обязательно ответим!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Политика конфиденциальности'),
        content: const SingleChildScrollView(
          child: Text(
            'Мы заботимся о вашей конфиденциальности.\n\n'
            'Собираемые данные:\n'
            '• Статистика игр (локально)\n'
            '• Настройки приложения\n'
            '• Анонимная аналитика\n\n'
            'Мы не передаем ваши личные данные третьим лицам.\n\n'
            'Полная политика доступна на сайте moneybox.app',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }
}
