import '../models/story_model.dart';

class StoriesData {
  static final List<StoryModel> stories = [
    StoryModel(
      id: 'story_rabbit',
      title: "The Little Rabbit's Garden 🐰",
      coverEmoji: '🐰',
      themeDescription: 'Help Rabbit find juicy crunchy carrots and yummy apples!',
      colorHex: 0xFF22C55E,
      scenes: [
        StoryScene(
          title: "A Sunny Morning",
          narration: "One bright sunny morning, Little Rabbit woke up feeling very hungry! 'I want to find a delicious breakfast,' hopped Rabbit.",
          illustrationEmoji: '🐰☀️',
          interactiveEmojis: ['🐰', '🌻', '🦋', '☀️'],
        ),
        StoryScene(
          title: "The Apple Tree",
          narration: "Rabbit hopped over the green hill and found a big apple tree with shiny red apples on top!",
          illustrationEmoji: '🌳🍎',
          interactiveEmojis: ['🍎', '🌳', '🐿️'],
          questionPrompt: "What fruit did Little Rabbit find on the big tree?",
          questionOptions: ["🍎 Apple", "🍌 Banana", "🍇 Grapes"],
          correctOptionIndex: 0,
        ),
        StoryScene(
          title: "Sharing with Friends",
          narration: "Rabbit shared the juicy sweet apples with Butterfly and Squirrel. Everyone had full tummies and happy smiles!",
          illustrationEmoji: '🎉🐰🐿️',
          interactiveEmojis: ['🐰', '🐿️', '🦋', '🍎'],
        ),
      ],
    ),
    StoryModel(
      id: 'story_star',
      title: "The Lost Little Star ⭐",
      coverEmoji: '⭐',
      themeDescription: 'Fly with Rocket into space to help Little Star find the Moon!',
      colorHex: 0xFF8B5CF6,
      scenes: [
        StoryScene(
          title: "Deep In Space",
          narration: "High up in the velvet night sky, Little Star twinkled brightly. 'Oh no! Where is my best friend the Moon?' wondered Star.",
          illustrationEmoji: '🌌⭐',
          interactiveEmojis: ['⭐', '🪐', '✨'],
        ),
        StoryScene(
          title: "Rocket to the Rescue",
          narration: "A friendly space rocket zoomed past! 'Hop aboard, Little Star! Let's explore together and find the Moon!'",
          illustrationEmoji: '🚀✨',
          interactiveEmojis: ['🚀', '⭐', '☄️'],
          questionPrompt: "Who helped Little Star fly across the galaxy?",
          questionOptions: ["🚗 Car", "🚀 Rocket", "⛵ Boat"],
          correctOptionIndex: 1,
        ),
        StoryScene(
          title: "Moonlight Hug",
          narration: "They found the glowing silver Moon smiling warmly! 'Thank you, Rocket!' cheered Star as the galaxy danced with light.",
          illustrationEmoji: '🌙⭐🎉',
          interactiveEmojis: ['🌙', '⭐', '🚀', '🌟'],
        ),
      ],
    ),
    StoryModel(
      id: 'story_dino',
      title: "The Friendly Dinosaur 🦕",
      coverEmoji: '🦕',
      themeDescription: 'Join Dino on a big jungle adventure to discover new colors!',
      colorHex: 0xFF3B82F6,
      scenes: [
        StoryScene(
          title: "The Green Jungle",
          narration: "Dino loved walking through the giant green forest. Tall palm trees swayed in the gentle breeze.",
          illustrationEmoji: '🌴🦕',
          interactiveEmojis: ['🦕', '🌴', '🌿'],
        ),
        StoryScene(
          title: "The Sparkling River",
          narration: "Dino reached a sparkling blue river. 'Look at all the rainbow fish swimming!' splashed Dino happily.",
          illustrationEmoji: '🌊🐟',
          interactiveEmojis: ['🐟', '🌊', '🦕'],
          questionPrompt: "What did Dino discover swimming in the cool water?",
          questionOptions: ["🐟 Fish", "🦁 Lion", "🐶 Dog"],
          correctOptionIndex: 0,
        ),
        StoryScene(
          title: "Rainbow Sunset",
          narration: "The sky turned bright orange, purple and pink. Dino rested happily under the cozy warm stars.",
          illustrationEmoji: '🌅🦕💤',
          interactiveEmojis: ['🦕', '🌙', '⭐'],
        ),
      ],
    ),
  ];
}
