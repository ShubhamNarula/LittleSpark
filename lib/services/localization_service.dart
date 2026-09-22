import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

class LocalizationService extends Translations {
  static const localeEn = Locale('en', 'US');
  static const localeHi = Locale('hi', 'IN');
  static const localePa = Locale('pa', 'IN');

  static final supportedLocales = [localeEn, localeHi, localePa];

  static Locale get currentLocale {
    final box = Hive.box('settings');
    final code = box.get('language_code', defaultValue: 'en') as String;
    switch (code) {
      case 'hi':
        return localeHi;
      case 'pa':
        return localePa;
      default:
        return localeEn;
    }
  }

  static void changeLocale(String langCode) {
    Locale target;
    switch (langCode) {
      case 'hi':
        target = localeHi;
        break;
      case 'pa':
        target = localePa;
        break;
      default:
        target = localeEn;
    }
    Hive.box('settings').put('language_code', langCode);
    Get.updateLocale(target);
  }

  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': {
      'app_name': 'LittleSpark',
      'home': 'Home',
      'learn': 'Learn',
      'play': 'Play',
      'create': 'Create',
      'adventure': 'Adventure',
      'rewards': 'Rewards',
      'parent_zone': 'Parent Zone',
      'continue_learning': 'Continue Learning',
      'todays_adventure': "Today's Adventure",
      'daily_challenge': 'Daily Challenge',
      'recommended': 'Recommended For You',
      'alphabet_academy': 'Alphabet Academy',
      'phonics_academy': 'Phonics Academy',
      'word_builder': 'Word Builder',
      'numbers_100': 'Numbers 1–100',
      'math_arena': 'Math Arena',
      'colors_shapes': 'Colors & Shapes',
      'animal_world': 'Animal World',
      'fruits_veggies': 'Fruits & Veggies',
      'vocabulary_world': 'Vocabulary World',
      'general_knowledge': 'My World (GK)',
      'life_skills': 'Life Skills',
      'time_world': 'Time World',
      'money_world': 'Money World',
      'opposites': 'Opposites',
      'logic_patterns': 'Logic & Patterns',
      'learning_walls': 'Learning Walls',
      'art_studio': 'Art Studio',
      'my_art_gallery': 'My Art Gallery',
      'worksheet_center': 'Worksheets',
      'star_mall': 'Star Mall',
      'screen_time': 'Screen Time',
      'well_done': 'Well Done!',
      'try_again': 'Try Again!',
      'stars': 'Stars',
      'coins': 'Coins',
      'level': 'Level',
      'streak': 'Day Streak',
    },
    'hi_IN': {
      'app_name': 'लिटिलस्पार्क',
      'home': 'होम',
      'learn': 'सीखें',
      'play': 'खेलें',
      'create': 'बनाएं',
      'adventure': 'सफ़र',
      'rewards': 'इनाम',
      'parent_zone': 'अभिभावक क्षेत्र',
      'continue_learning': 'सीखना जारी रखें',
      'todays_adventure': 'आज का रोमांच',
      'daily_challenge': 'दैनिक चुनौती',
      'recommended': 'आपके लिए सुझाव',
      'alphabet_academy': 'वर्णमाला अकादमी',
      'phonics_academy': 'ध्वनि विज्ञान',
      'word_builder': 'शब्द निर्माता',
      'numbers_100': 'संख्याएँ १-१००',
      'math_arena': 'गणित का मैदान',
      'colors_shapes': 'रंग और आकार',
      'animal_world': 'जानवरों की दुनिया',
      'fruits_veggies': 'फल और सब्जियां',
      'vocabulary_world': 'शब्दावली',
      'general_knowledge': 'मेरी दुनिया (सामान्य ज्ञान)',
      'life_skills': 'जीवन कौशल',
      'time_world': 'समय की दुनिया',
      'money_world': 'पैसों की समझ',
      'opposites': 'विलोम शब्द',
      'logic_patterns': 'तर्क और पैटर्न',
      'learning_walls': 'सीखने की दीवारें',
      'art_studio': 'कला स्टूडियो',
      'my_art_gallery': 'मेरी कला गैलरी',
      'worksheet_center': 'वर्कशीट्स',
      'star_mall': 'स्टार मॉल',
      'screen_time': 'स्क्रीन समय',
      'well_done': 'शाबाश!',
      'try_again': 'फिर कोशिश करो!',
      'stars': 'सितारे',
      'coins': 'सिक्के',
      'level': 'स्तर',
      'streak': 'दिनों का सिलसिला',
    },
    'pa_IN': {
      'app_name': 'ਲਿਟਲਸਪਾਰਕ',
      'home': 'ਘਰ',
      'learn': 'ਸਿੱਖੋ',
      'play': 'ਖੇਡੋ',
      'create': 'ਬਣਾਓ',
      'adventure': 'ਸਫਰ',
      'rewards': 'ਇਨਾਮ',
      'parent_zone': 'ਮਾਪੇ ਜ਼ੋਨ',
      'continue_learning': 'ਸਿੱਖਣਾ ਜਾਰੀ ਰੱਖੋ',
      'todays_adventure': 'ਅੱਜ ਦਾ ਸਫਰ',
      'daily_challenge': 'ਰੋਜ਼ਾਨਾ ਚੁਣੌਤੀ',
      'recommended': 'ਤੁਹਾਡੇ ਲਈ ਖਾਸ',
      'alphabet_academy': 'ਵਰਣਮਾਲਾ ਅਕੈਡਮੀ',
      'phonics_academy': 'ਧੁਨੀ ਵਿਗਿਆਨ',
      'word_builder': 'ਸ਼ਬਦ ਬਣਾਓ',
      'numbers_100': 'ਗਿਣਤੀ ੧–੧੦੦',
      'math_arena': 'ਹਿਸਾਬ ਦਾ ਮੈਦਾਨ',
      'colors_shapes': 'ਰੰਗ ਅਤੇ ਆਕਾਰ',
      'animal_world': 'ਜਾਨਵਰਾਂ ਦੀ ਦੁਨੀਆ',
      'fruits_veggies': 'ਫਲ ਅਤੇ ਸਬਜ਼ੀਆਂ',
      'vocabulary_world': 'ਸ਼ਬਦਾਵਲੀ',
      'general_knowledge': 'ਮੇਰੀ ਦੁਨੀਆ',
      'life_skills': 'ਜੀਵਨ ਹੁਨਰ',
      'time_world': 'ਸਮੇਂ ਦੀ ਦੁਨੀਆ',
      'money_world': 'ਪੈਸਿਆਂ ਦੀ ਸਮਝ',
      'opposites': 'ਵਿਰੋਧੀ ਸ਼ਬਦ',
      'logic_patterns': 'ਤਰਕ ਅਤੇ ਪੈਟਰਨ',
      'learning_walls': 'ਸਿੱਖਣ ਦੀਆਂ ਕੰਧਾਂ',
      'art_studio': 'ਕਲਾ ਸਟੂਡੀਓ',
      'my_art_gallery': 'ਮੇਰੀ ਆਰਟ ਗੈਲਰੀ',
      'worksheet_center': 'ਵਰਕਸ਼ੀਟਾਂ',
      'star_mall': 'ਸਟਾਰ ਮਾਲ',
      'screen_time': 'ਸਕ੍ਰੀਨ ਸਮਾਂ',
      'well_done': 'ਬਹੁਤ ਵਧੀਆ!',
      'try_again': 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ!',
      'stars': 'ਤਾਰੇ',
      'coins': 'ਸਿੱਕੇ',
      'level': 'ਪੱਧਰ',
      'streak': 'ਦਿਨਾਂ ਦਾ ਸਿਲਸਿਲਾ',
    },
  };
}
