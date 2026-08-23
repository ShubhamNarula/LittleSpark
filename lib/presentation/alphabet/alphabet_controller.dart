import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/letter_model.dart';
import '../../data/models/phonics_model.dart';
import '../../data/datasources/alphabet_data.dart';
import '../../data/datasources/phonics_data.dart';
import '../../services/progress_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/skill_mastery_service.dart';
import 'widgets/letter_detail_sheet.dart';

class AlphabetController extends GetxController {
  final ProgressService _progress = ProgressService.to;
  final KidVoiceService _voice = KidVoiceService.to;
  final SkillMasteryService _mastery = SkillMasteryService.to;

  RxSet<String> get visitedLetters => _progress.visitedLetters;

  final List<LetterModel> letters = AlphabetData.letters;
  final List<PhonicsModel> phonicsList = PhonicsData.letters;
  final RxString selectedLetter = ''.obs;

  PhonicsModel? getPhonicsFor(String letter) {
    return PhonicsData.getByLetter(letter);
  }

  double getMasteryFor(String letter) {
    final skill = _mastery.getMastery('letter_${letter.toLowerCase()}');
    return skill?.masteryPercent ?? 0.0;
  }

  void onLetterTap(LetterModel letter) {
    selectedLetter.value = letter.letter;
    
    final wasVisited = visitedLetters.contains(letter.letter);
    if (!wasVisited) {
      _progress.addVisitedLetter(letter.letter);
      _progress.addXP(15);
    }

    _mastery.recordAttempt(
      skillId: 'letter_${letter.letter.toLowerCase()}',
      category: 'alphabet',
      title: 'Letter ${letter.letter}',
      isCorrect: true,
    );
    
    showLetterDetail(letter);
  }

  void speakPhonicsNarration(PhonicsModel phonics) {
    _voice.speakPhonics(
      phonics.letter,
      phonics.word,
      customPhonicSound: phonics.phoneticSpelling,
    );
  }

  void speak(String text) {
    _voice.speak(text);
  }

  void showLetterDetail(LetterModel letter) {
    final phonics = getPhonicsFor(letter.letter) ??
        PhonicsModel(
          letter: letter.letter,
          uppercase: letter.letter.toUpperCase(),
          lowercase: letter.letter.toLowerCase(),
          phonicSound: '/${letter.letter.toLowerCase()}/',
          phoneticSpelling: letter.letter.toLowerCase(),
          word: letter.word,
          emoji: letter.emoji,
          funFact: letter.funFact,
          exampleSentence: '${letter.letter} is for ${letter.word}.',
          colorHex: letter.colorHex,
          quizOptions: [letter.word, 'Cat', 'Dog'],
          correctQuizIndex: 0,
        );

    Get.bottomSheet(
      LetterDetailSheet(letter: letter, phonics: phonics),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.55),
    );
  }

  @override
  void onClose() {
    _voice.stop();
    super.onClose();
  }
}
