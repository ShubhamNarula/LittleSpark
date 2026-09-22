class LifeSkillLesson {
  final String title;
  final String emoji;
  final String tip;
  final String funFact;
  final String quiz;
  final List<String> options;
  final int correctIndex;

  const LifeSkillLesson({
    required this.title,
    required this.emoji,
    required this.tip,
    required this.funFact,
    required this.quiz,
    required this.options,
    required this.correctIndex,
  });
}

class LifeSkillsData {
  static const List<LifeSkillLesson> lessons = [
    LifeSkillLesson(
      title: 'Wash Your Hands',
      emoji: '🧼',
      tip: 'Wash hands with soap and water for 20 seconds before eating and after playing!',
      funFact: 'Singing Happy Birthday twice takes about 20 seconds!',
      quiz: 'When should you always wash your hands?',
      options: ['Before eating food', 'While sleeping', 'Never'],
      correctIndex: 0,
    ),
    LifeSkillLesson(
      title: 'Brush Twice a Day',
      emoji: '🪥',
      tip: 'Brush your teeth morning and night to keep your smile shining and clean!',
      funFact: 'Teeth are as hard as rocks and protect our mouth!',
      quiz: 'How many times each day should we brush?',
      options: ['Twice a day', 'Once a year', 'Only on weekends'],
      correctIndex: 0,
    ),
    LifeSkillLesson(
      title: 'Traffic Lights Safety',
      emoji: '🚦',
      tip: 'Red means STOP, Yellow means WAIT, and Green means GO safely across zebra crossings!',
      funFact: 'Always hold a grown-up’s hand when crossing any road.',
      quiz: 'What does the RED traffic light mean?',
      options: ['STOP', 'RUN FAST', 'DANCE'],
      correctIndex: 0,
    ),
    LifeSkillLesson(
      title: 'Eat Fresh Greens',
      emoji: '🥗',
      tip: 'Eating colorful veggies and crunchy fruits helps you grow tall and super strong!',
      funFact: 'Carrots have Vitamin A which is wonderful for your eyesight!',
      quiz: 'Which food makes your body strong and healthy?',
      options: ['Fresh vegetables', 'Too many candies', 'Empty boxes'],
      correctIndex: 0,
    ),
    LifeSkillLesson(
      title: 'Drink Plenty of Water',
      emoji: '💧',
      tip: 'Drinking pure fresh water keeps your mind energetic and hydrated all day!',
      funFact: 'More than half of our body is made of water!',
      quiz: 'What is the best drink when you are thirsty?',
      options: ['Pure water', 'Salty water', 'Muddy puddle'],
      correctIndex: 0,
    ),
    LifeSkillLesson(
      title: 'Tidy Up Your Toys',
      emoji: '🧸',
      tip: 'Putting toys back in their bin keeps our home safe, clean, and happy!',
      funFact: 'Tidying up is like a fun treasure organizing game!',
      quiz: 'Where do toys go after playtime finishes?',
      options: ['In the toy box', 'On the stairs', 'In the refrigerator'],
      correctIndex: 0,
    ),
  ];
}
