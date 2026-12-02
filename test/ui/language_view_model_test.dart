import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/app_strings.dart';
import 'package:queueless/data/repositories/settings_repository.dart';
import 'package:queueless/data/services/settings_service.dart';
import 'package:queueless/ui/shared/language_view_model.dart';
import 'package:queueless/ui/shared/appearance_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppStrings', () {
    test('translates static text and keeps English as the default', () {
      expect(const AppStrings(AppLanguage.english).text('Home'), 'Home');
      expect(const AppStrings(AppLanguage.filipino).text('Home'), 'Tahanan');
      expect(const AppStrings(AppLanguage.bisaya).text('Home'), 'Balay');
    });

    test('replaces values inside translated text', () {
      const strings = AppStrings(AppLanguage.filipino);
      expect(
        strings.text('Please go to the counter at Riverside Clinic.'),
        'Pumunta sa counter ng Riverside Clinic.',
      );
      expect(
        strings.text('Estimated wait: about 12 min'),
        'Tinatayang paghihintay: mga 12 minuto',
      );
    });
  });

  group('LanguageViewModel', () {
    late LanguageViewModel vm;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      vm = LanguageViewModel(SettingsRepository(SettingsService()));
      await Future<void>.delayed(Duration.zero);
    });

    tearDown(() => vm.dispose());

    test('loads English by default and saves a selected language', () async {
      expect(vm.loaded, isTrue);
      expect(vm.language, AppLanguage.english);

      await vm.setLanguage(AppLanguage.filipino);

      expect(vm.language, AppLanguage.filipino);
      expect(
        await SharedPreferences.getInstance().then(
          (preferences) => preferences.getString('app_language_code'),
        ),
        'fil',
      );
    });

    test(
      'restores the saved language when the view model is recreated',
      () async {
        await vm.setLanguage(AppLanguage.bisaya);

        final restored = LanguageViewModel(
          SettingsRepository(SettingsService()),
        );
        await Future<void>.delayed(Duration.zero);
        expect(restored.language, AppLanguage.bisaya);
        restored.dispose();
      },
    );
  });

  group('AppearanceViewModel', () {
    test('saves and restores the dark-mode choice', () async {
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsRepository(SettingsService());
      final vm = AppearanceViewModel(settings);
      await Future<void>.delayed(Duration.zero);

      expect(vm.loaded, isTrue);
      expect(vm.darkMode, isFalse);
      await vm.setDarkMode(true);
      expect(vm.darkMode, isTrue);
      expect(
        (await SharedPreferences.getInstance()).getBool('dark_mode'),
        isTrue,
      );

      final restored = AppearanceViewModel(settings);
      await Future<void>.delayed(Duration.zero);
      expect(restored.darkMode, isTrue);
      vm.dispose();
      restored.dispose();
    });
  });
}
