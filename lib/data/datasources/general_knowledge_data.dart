class GKTopic {
  final String id;
  final String title;
  final String emoji;
  final String description;
  final List<GKItem> items;

  const GKTopic({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.items,
  });
}

class GKItem {
  final String name;
  final String emoji;
  final String fact;
  final String quizQuestion;
  final List<String> quizOptions;
  final int correctIndex;

  const GKItem({
    required this.name,
    required this.emoji,
    required this.fact,
    required this.quizQuestion,
    required this.quizOptions,
    required this.correctIndex,
  });
}

class GeneralKnowledgeData {
  static const List<GKTopic> topics = [
    GKTopic(
      id: 'vehicles',
      title: 'Cool Vehicles',
      emoji: '🚗',
      description: 'Machines that take us places!',
      items: [
        GKItem(
          name: 'Airplane',
          emoji: '✈️',
          fact: 'Airplanes fly high up in the sky above the clouds!',
          quizQuestion: 'Where does an airplane travel?',
          quizOptions: ['In the sky', 'Under the water', 'On train tracks'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Fire Truck',
          emoji: '🚒',
          fact: 'Fire trucks have loud sirens and big ladders to put out fires!',
          quizQuestion: 'Who rides in a fire truck?',
          quizOptions: ['Firefighters', 'Chefs', 'Astronauts'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Submarine',
          emoji: '🚢',
          fact: 'Submarines dive deep under the ocean water!',
          quizQuestion: 'Where can a submarine dive?',
          quizOptions: ['Deep in the ocean', 'Into space', 'In the desert'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Rocket',
          emoji: '🚀',
          fact: 'Rockets blast off all the way into outer space!',
          quizQuestion: 'What takes astronauts to the moon?',
          quizOptions: ['Rocket', 'Bicycle', 'Scooter'],
          correctIndex: 0,
        ),
      ],
    ),
    GKTopic(
      id: 'helpers',
      title: 'Community Helpers',
      emoji: '👮',
      description: 'Super people who help our neighborhood!',
      items: [
        GKItem(
          name: 'Doctor',
          emoji: '👩‍⚕️',
          fact: 'Doctors help us stay healthy and give medicine when we feel sick.',
          quizQuestion: 'Who helps you feel better when you are sick?',
          quizOptions: ['Doctor', 'Pilot', 'Baker'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Teacher',
          emoji: '👨‍🏫',
          fact: 'Teachers help children learn reading, math, art, and science!',
          quizQuestion: 'Who teaches children in school?',
          quizOptions: ['Teacher', 'Lifeguard', 'Mechanic'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Chef',
          emoji: '🧑‍🍳',
          fact: 'Chefs prepare delicious, nutritious food in kitchens.',
          quizQuestion: 'Who cooks delicious meals?',
          quizOptions: ['Chef', 'Police Officer', 'Astronaut'],
          correctIndex: 0,
        ),
      ],
    ),
    GKTopic(
      id: 'nature',
      title: 'Nature & Seasons',
      emoji: '🌈',
      description: 'The wonders of planet Earth!',
      items: [
        GKItem(
          name: 'Rainbow',
          emoji: '🌈',
          fact: 'A rainbow has 7 vibrant colors after rain and sunshine meet!',
          quizQuestion: 'How many colors are in a rainbow?',
          quizOptions: ['7 colors', '2 colors', '100 colors'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Snowflake',
          emoji: '❄️',
          fact: 'Every single snowflake has a unique crystal shape in winter!',
          quizQuestion: 'In which season do we see snow?',
          quizOptions: ['Winter', 'Summer', 'Spring'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Sun',
          emoji: '☀️',
          fact: 'The sun gives Earth warm light and helps trees and flowers grow!',
          quizQuestion: 'What gives Earth daylight and warmth?',
          quizOptions: ['The Sun', 'A Flashlight', 'The Moon'],
          correctIndex: 0,
        ),
      ],
    ),
    GKTopic(
      id: 'dinosaurs',
      title: 'Dino Kingdom',
      emoji: '🦖',
      description: 'Mighty creatures from ancient times!',
      items: [
        GKItem(
          name: 'T-Rex',
          emoji: '🦖',
          fact: 'Tyrannosaurus Rex had huge teeth and was as tall as a building!',
          quizQuestion: 'Which dino had tiny arms and giant teeth?',
          quizOptions: ['T-Rex', 'Stegosaurus', 'Pterodactyl'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Brachiosaurus',
          emoji: '🦕',
          fact: 'Brachiosaurus had a super long neck to eat leaves high in trees!',
          quizQuestion: 'Why did Brachiosaurus have a long neck?',
          quizOptions: ['To eat high tree leaves', 'To swim', 'To hide in holes'],
          correctIndex: 0,
        ),
      ],
    ),
    GKTopic(
      id: 'festivals',
      title: 'Happy Festivals',
      emoji: '🎉',
      description: 'Joyful celebrations from around the world!',
      items: [
        GKItem(
          name: 'Diwali',
          emoji: '🪔',
          fact: 'Diwali is the festival of lights with glowing diyas and sweets!',
          quizQuestion: 'What do we light on Diwali?',
          quizOptions: ['Diyas (lamps)', 'Ice cubes', 'Books'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Holi',
          emoji: '🎨',
          fact: 'Holi is the festival of vibrant colors and spring happiness!',
          quizQuestion: 'What do people celebrate with on Holi?',
          quizOptions: ['Colorful powders & water', 'Blankets', 'Hammers'],
          correctIndex: 0,
        ),
        GKItem(
          name: 'Christmas',
          emoji: '🎄',
          fact: 'Christmas celebrates love with twinkling trees and gifts!',
          quizQuestion: 'What special tree is decorated in December?',
          quizOptions: ['Christmas Tree', 'Cactus', 'Banana Tree'],
          correctIndex: 0,
        ),
      ],
    ),
  ];
}
