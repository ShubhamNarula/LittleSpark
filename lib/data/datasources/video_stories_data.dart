import '../models/video_story_model.dart';

class VideoStoriesData {
  static const List<VideoStoryModel> initialStories = [
    // 🐴 1. Lakdi Ki Kathi (Hindi Rhymes)
    VideoStoryModel(
      id: 'vs_lakdi_kathi',
      title: 'लकड़ी की काठी (Lakdi Ki Kathi)',
      category: 'hindi_rhymes',
      videoIds: ['tSFcimqJ7Xo', 'P2DhiA2ExiI', 'MKlM07RkGU0'],
      emoji: '🐴',
      description: 'लकड़ी की काठी, काठी पे घोड़ा, घोड़े की दुम पे जो मारा हथौड़ा! सबसे प्रसिद्ध बालगीत।',
      duration: '4:15',
      channel: 'Infobells Hindi',
      isDailyFeatured: true,
    ),

    // 🦚 2. Nani Teri Morni
    VideoStoryModel(
      id: 'vs_nani_teri_morni',
      title: 'नानी तेरी मोरनी को मोर ले गए',
      category: 'hindi_rhymes',
      videoIds: ['P2DhiA2ExiI', 'tSFcimqJ7Xo', 'MKlM07RkGU0'],
      emoji: '🦚',
      description: 'नानी तेरी मोरनी को मोर ले गए, बाकी जो बचा था काले चोर ले गए!',
      duration: '3:20',
      channel: 'Anitoons TV',
    ),

    // 🐘 3. Hathi Raja Kahan Chale
    VideoStoryModel(
      id: 'vs_hathi_raja',
      title: 'हाथी राजा कहाँ चले (Hathi Raja)',
      category: 'hindi_rhymes',
      videoIds: ['pKbfZMX09GU', 'kX8duQjehOM', 'tSFcimqJ7Xo'],
      emoji: '🐘',
      description: 'हाथी राजा बहुत बड़े, सूँड हिलाकर कहाँ चले? मेरे घर भी आओ ना, हलवा पूड़ी खाओ ना!',
      duration: '2:50',
      channel: 'Infobells Hindi',
    ),

    // 🥔 4. Aloo Kachaloo Beta
    VideoStoryModel(
      id: 'vs_aloo_kachaloo',
      title: 'आलू कचालू बेटा कहाँ गए थे',
      category: 'hindi_rhymes',
      videoIds: ['MKlM07RkGU0', 'tSFcimqJ7Xo', 'P2DhiA2ExiI'],
      emoji: '🥔',
      description: 'आलू कचालू बेटा कहाँ गए थे? बैंगन की टोकरी में सो रहे थे!',
      duration: '3:10',
      channel: 'Infobells Hindi',
    ),

    // 🌙 5. Chanda Mama Door Ke
    VideoStoryModel(
      id: 'vs_chanda_mama',
      title: 'चंदा मामा दूर के (Chanda Mama)',
      category: 'hindi_rhymes',
      videoIds: ['v8ZxNTm4EAE', 'yeNQUKznxuo', 'tSFcimqJ7Xo'],
      emoji: '🌙',
      description: 'चंदा मामा दूर के, पुए पकाए बूर के! आप खाएं थाली में, मुन्ने को दें प्याली में।',
      duration: '3:40',
      channel: 'Happy Bachpan',
    ),

    // 🐒 6. Bandar Mama Pahan Pajama
    VideoStoryModel(
      id: 'vs_bandar_mama',
      title: 'बन्दर मामा पहन पजामा',
      category: 'hindi_rhymes',
      videoIds: ['bYiw_C-etso', '6Vgz5FVk3Vk', 'tSFcimqJ7Xo'],
      emoji: '🐵',
      description: 'बन्दर मामा पहन पजामा दावत खाने आए! ढीला कुरता, टोपी, जूता पहन बहुत इतराए।',
      duration: '3:05',
      channel: 'Jugnu Kids Hindi',
    ),

    // 👕 7. Dhobi Aaya Dhobi Aaya
    VideoStoryModel(
      id: 'vs_dhobi_aaya',
      title: 'धोबी आया धोबी आया (Dhobi Aaya)',
      category: 'hindi_rhymes',
      videoIds: ['0FC3SvO8uzM', 'kQJ8JlzSjsU', 'tSFcimqJ7Xo'],
      emoji: '👕',
      description: 'धोबी आया धोबी आया, कितने कपड़े लाया? एक, दो, तीन... गिनती सीखो मज़ेदार गीत के साथ!',
      duration: '3:15',
      channel: 'Little Treehouse India',
    ),

    // 🌧️ 8. Barish Aayi Chham Chham Chham
    VideoStoryModel(
      id: 'vs_barish_aayi',
      title: 'बारिश आई छम छम छम',
      category: 'hindi_rhymes',
      videoIds: ['0FC3SvO8uzM', 'v8ZxNTm4EAE', 'tSFcimqJ7Xo'],
      emoji: '🌧️',
      description: 'बारिश आई छम छम छम, छाता लेकर निकले हम! पैर फिसला गिर गए हम, नीचे छाता ऊपर हम।',
      duration: '2:40',
      channel: 'Little Treehouse India',
    ),

    // 🦅 9. Animated Moral Story - The Thirsty Crow
    VideoStoryModel(
      id: 'vs_thirsty_crow',
      title: 'प्यासा कौवा (The Thirsty Crow Animated)',
      category: 'moral_stories',
      videoIds: ['P2DhiA2ExiI', 'tSFcimqJ7Xo', 'MKlM07RkGU0'],
      emoji: '🦅',
      description: 'कौवे ने घड़े में कंकड़ डालकर पानी ऊपर उठाया और अपनी प्यास बुझाई। जहां चाह, वहां राह!',
      duration: '4:12',
      channel: 'Panchatantra Stories',
    ),

    // 🐢 10. Hare and Tortoise
    VideoStoryModel(
      id: 'vs_hare_tortoise',
      title: 'खरगोश और कछुआ (Hare and Tortoise)',
      category: 'moral_stories',
      videoIds: ['tSFcimqJ7Xo', 'P2DhiA2ExiI', 'MKlM07RkGU0'],
      emoji: '🐢',
      description: 'धीमी और लगातार चाल से कछुए ने घमंडी खरगोश को दौड़ में हरा दिया। Slow and steady wins the race!',
      duration: '5:15',
      channel: 'Moral Tales for Kids',
    ),

    // 🦁 11. Lion and the Mouse (Moral Story)
    VideoStoryModel(
      id: 'vs_lion_mouse',
      title: 'शेर और चूहा (The Lion and The Mouse)',
      category: 'moral_stories',
      videoIds: ['pKbfZMX09GU', 'bYiw_C-etso', 'tSFcimqJ7Xo'],
      emoji: '🦁',
      description: 'छोटे से चूहे ने जंगल के राजा शेर की जान बचाई। कोई भी छोटा या कमजोर नहीं होता!',
      duration: '4:30',
      channel: 'Kids Kahaniyaan',
    ),

    // 🚌 12. The Wheels on the Bus (English)
    VideoStoryModel(
      id: 'vs_wheels_on_bus',
      title: 'The Wheels on the Bus Go Round and Round',
      category: 'english_rhymes',
      videoIds: ['e_04ZrNroTo', 'yCjJyiqpAuU', 'XqZsoesa55w'],
      emoji: '🚌',
      description: 'The wheels on the bus go round and round, all through the town! Colorful 3D animation.',
      duration: '3:50',
      channel: 'CoComelon',
    ),

    // 🦈 13. Baby Shark Dance
    VideoStoryModel(
      id: 'vs_baby_shark',
      title: 'Baby Shark Dance & Sing Along',
      category: 'english_rhymes',
      videoIds: ['XqZsoesa55w', 'e_04ZrNroTo', 'yCjJyiqpAuU'],
      emoji: '🦈',
      description: 'Baby shark, doo-doo, doo-doo! The world-famous sing-along ocean adventure.',
      duration: '2:16',
      channel: 'Pinkfong Kids',
    ),

    // ⭐ 14. Twinkle Twinkle Little Star
    VideoStoryModel(
      id: 'vs_twinkle_star',
      title: 'Twinkle Twinkle Little Star Magic',
      category: 'english_rhymes',
      videoIds: ['yCjJyiqpAuU', 'pUUHdLgPVkM', 'e_04ZrNroTo'],
      emoji: '⭐',
      description: 'How I wonder what you are! Up above the world so high, like a diamond in the sky.',
      duration: '3:00',
      channel: 'Super Simple Songs',
    ),

    // 🚜 15. Old MacDonald Had a Farm
    VideoStoryModel(
      id: 'vs_old_macdonald',
      title: 'Old MacDonald Had a Farm',
      category: 'english_rhymes',
      videoIds: ['_6HzoUcx3eo', 'yCjJyiqpAuU', 'e_04ZrNroTo'],
      emoji: '🚜',
      description: 'And on that farm he had some cows, E-I-E-I-O! Moo-moo here, moo-moo there.',
      duration: '3:25',
      channel: 'Super Simple Songs',
    ),

    // 👶 16. Johny Johny Yes Papa
    VideoStoryModel(
      id: 'vs_johny_johny',
      title: 'Johny Johny Yes Papa Fun Song',
      category: 'english_rhymes',
      videoIds: ['EA_fbT6oN2k', 'e_04ZrNroTo', 'yCjJyiqpAuU'],
      emoji: '👶',
      description: 'Eating sugar? No papa! Telling lies? No papa! Open your mouth, Ha! Ha! Ha!',
      duration: '2:40',
      channel: 'CVS 3D Rhymes',
    ),

    // 🐒 17. Five Little Monkeys
    VideoStoryModel(
      id: 'vs_five_monkeys',
      title: 'Five Little Monkeys Jumping on the Bed',
      category: 'english_rhymes',
      videoIds: ['b0NHrFNZWh0', 'e_04ZrNroTo', 'yCjJyiqpAuU'],
      emoji: '🐒',
      description: 'One fell off and bumped his head! Mama called the doctor and the doctor said...',
      duration: '2:40',
      channel: 'Little BoBo Nursery Rhymes',
    ),

    // 🦁 18. Going to the Zoo Animal Song
    VideoStoryModel(
      id: 'vs_zoo_song',
      title: "We're Going to the Zoo Animals Song",
      category: 'english_rhymes',
      videoIds: ['kQJ8JlzSjsU', '_6HzoUcx3eo', 'yCjJyiqpAuU'],
      emoji: '🦁',
      description: "Lions, tigers, elephants and monkeys! Let's go visit the happy animals at the zoo.",
      duration: '3:10',
      channel: 'Little Treehouse',
    ),
  ];
}

