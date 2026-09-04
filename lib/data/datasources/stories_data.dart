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
    StoryModel(
      id: 'story_crow_hindi',
      title: "प्यासा कौवा 🐦",
      coverEmoji: '🐦',
      themeDescription: 'चतुर कौवे ने घड़े में कंकड़ डालकर पानी कैसे पिया!',
      colorHex: 0xFFF59E0B,
      scenes: [
        StoryScene(
          title: "बहुत तेज़ प्यास",
          narration: "एक बार एक कौवा बहुत प्यासा था। वह पानी की तलाश में इधर-उधर उड़ रहा था।",
          illustrationEmoji: '🐦☀️',
          interactiveEmojis: ['🐦', '☀️', '🌳'],
        ),
        StoryScene(
          title: "पानी का घड़ा",
          narration: "उसने एक घड़ा देखा जिसमें बहुत थोड़ा पानी था। कौवे की चोंच पानी तक नहीं पहुँच पा रही थी। उसने पास पड़े छोटे कंकड़ घड़े में डाले।",
          illustrationEmoji: '🏺🪨',
          interactiveEmojis: ['🏺', '🪨', '🐦'],
          questionPrompt: "कौवे ने पानी ऊपर लाने के लिए क्या डाला?",
          questionOptions: ["🪨 कंकड़ (Stones)", "🍃 पत्ते (Leaves)", "🌸 फूल (Flowers)"],
          correctOptionIndex: 0,
        ),
        StoryScene(
          title: "ठंडा-मीठा पानी",
          narration: "पानी ऊपर आ गया! कौवे ने जी भर कर पानी पिया और खुशी से उड़ गया।",
          illustrationEmoji: '🎉🐦💧',
          interactiveEmojis: ['🐦', '💧', '✨'],
        ),
      ],
    ),
    StoryModel(
      id: 'story_hare_tortoise_hindi',
      title: "खरगोश और कछुआ 🐢",
      coverEmoji: '🐢',
      themeDescription: 'धैर्य और लगातार मेहनत से कछुए ने दौड़ कैसे जीती!',
      colorHex: 0xFF10B981,
      scenes: [
        StoryScene(
          title: "जंगल की दौड़",
          narration: "खरगोश को अपनी तेज़ चाल पर बहुत घमंड था। उसने कछुए को दौड़ की चुनौती दी।",
          illustrationEmoji: '🐇🐢🏁',
          interactiveEmojis: ['🐇', '🐢', '🌳'],
        ),
        StoryScene(
          title: "पेड़ की छाँव",
          narration: "खरगोश बहुत आगे निकल गया और पेड़ के नीचे सो गया। कछुआ धीरे-धीरे बिना रुके चलता रहा।",
          illustrationEmoji: '🌳🐇💤',
          interactiveEmojis: ['🐇', '💤', '🐢'],
          questionPrompt: "दौड़ के बीच में कौन सो गया?",
          questionOptions: ["🐇 खरगोश (Hare)", "🐢 कछुआ (Tortoise)", "🦊 लोमड़ी (Fox)"],
          correctOptionIndex: 0,
        ),
        StoryScene(
          title: "कछुए की जीत",
          narration: "जब खरगोश जागा तो कछुआ जीत चुका था! सबने कछुए के लिए तालियाँ बजाईं।",
          illustrationEmoji: '🏆🐢🎉',
          interactiveEmojis: ['🏆', '🐢', '🎉'],
        ),
      ],
    ),
  ];
}
