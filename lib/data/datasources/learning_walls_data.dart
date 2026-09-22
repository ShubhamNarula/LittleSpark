class WallCollection {
  final String id;
  final String title;
  final String emoji;
  final List<String> items;
  final List<String> labels;

  const WallCollection({
    required this.id,
    required this.title,
    required this.emoji,
    required this.items,
    required this.labels,
  });
}

class LearningWallsData {
  static const List<WallCollection> walls = [
    WallCollection(
      id: 'alpha_wall',
      title: 'Alphabet Wall',
      emoji: '🔤',
      items: ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'],
      labels: ['Apple', 'Ball', 'Cat', 'Dog', 'Elephant', 'Fish', 'Grapes', 'Hat', 'Igloo', 'Jelly', 'Kite', 'Lion', 'Monkey', 'Nest', 'Owl', 'Penguin', 'Queen', 'Rainbow', 'Sun', 'Tiger', 'Umbrella', 'Van', 'Whale', 'Xylophone', 'Yo-yo', 'Zebra'],
    ),
    WallCollection(
      id: 'number_wall',
      title: 'Number Wall',
      emoji: '🔢',
      items: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20'],
      labels: ['One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen', 'Twenty'],
    ),
    WallCollection(
      id: 'animal_wall',
      title: 'Animal Wall',
      emoji: '🦁',
      items: ['🦁', '🐯', '🐘', '🦒', '🐒', '🐬', '🦉', '🐻', '🐼', '🦊', '🐸', '🐧'],
      labels: ['Lion', 'Tiger', 'Elephant', 'Giraffe', 'Monkey', 'Dolphin', 'Owl', 'Bear', 'Panda', 'Fox', 'Frog', 'Penguin'],
    ),
    WallCollection(
      id: 'color_wall',
      title: 'Color Wall',
      emoji: '🎨',
      items: ['🔴', '🟠', '🟡', '🟢', '🔵', '🟣', '🟤', '⚫', '⚪', '🌸'],
      labels: ['Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Purple', 'Brown', 'Black', 'White', 'Pink'],
    ),
    WallCollection(
      id: 'shape_wall',
      title: 'Shape Wall',
      emoji: '🔷',
      items: ['⚪', '⬛', '🔺', '🟡', '⭐', '❤️', '💎', '📦', '⚽', '🍦'],
      labels: ['Circle', 'Square', 'Triangle', 'Oval', 'Star', 'Heart', 'Diamond', 'Cube', 'Sphere', 'Cone'],
    ),
    WallCollection(
      id: 'fruit_wall',
      title: 'Fruit & Veggie Wall',
      emoji: '🍎',
      items: ['🍎', '🍌', '🍊', '🍇', '🍓', '🍉', '🍍', '🥕', '🥦', '🌽'],
      labels: ['Apple', 'Banana', 'Orange', 'Grapes', 'Strawberry', 'Watermelon', 'Pineapple', 'Carrot', 'Broccoli', 'Corn'],
    ),
    WallCollection(
      id: 'vocab_wall',
      title: 'Vocabulary Wall',
      emoji: '📚',
      items: ['🏠', '🏫', '🚗', '✈️', '🚲', '📖', '✏️', '🧸', '⚽', '🎒'],
      labels: ['Home', 'School', 'Car', 'Airplane', 'Bicycle', 'Book', 'Pencil', 'Teddy', 'Ball', 'Backpack'],
    ),
    WallCollection(
      id: 'space_wall',
      title: 'Space Wall',
      emoji: '🚀',
      items: ['☀️', '🌕', '🌍', '🪐', '⭐', '☄️', '🚀', '🧑‍🚀', '🛸', '🌌'],
      labels: ['Sun', 'Moon', 'Earth', 'Saturn', 'Star', 'Comet', 'Rocket', 'Astronaut', 'UFO', 'Galaxy'],
    ),
    WallCollection(
      id: 'opposite_wall',
      title: 'Opposite Wall',
      emoji: '↔️',
      items: ['🐘', '🐜', '☀️', '🍦', '🎈', '⚓', '🐆', '🐢', '😄', '😢'],
      labels: ['Big', 'Small', 'Hot', 'Cold', 'Up', 'Down', 'Fast', 'Slow', 'Happy', 'Sad'],
    ),
    WallCollection(
      id: 'weather_wall',
      title: 'Weather & Seasons Wall',
      emoji: '🌦️',
      items: ['☀️', '🌧️', '⛈️', '❄️', '🌈', '🌪️', '🌸', '🍂'],
      labels: ['Sunny', 'Rainy', 'Stormy', 'Snowy', 'Rainbow', 'Windy', 'Spring', 'Autumn'],
    ),
    WallCollection(
      id: 'vehicle_wall',
      title: 'Vehicle Wall',
      emoji: '🚒',
      items: ['🚗', '🚌', '🚒', '🚓', '🚑', '✈️', '🚢', '🚂', '🚁', '🚀'],
      labels: ['Car', 'Bus', 'Fire Truck', 'Police Car', 'Ambulance', 'Airplane', 'Ship', 'Train', 'Helicopter', 'Rocket'],
    ),
    WallCollection(
      id: 'festival_wall',
      title: 'Festival Wall',
      emoji: '🎉',
      items: ['🪔', '🎨', '🎄', '🎃', '🏮', '🎆', '🎂', '🎊'],
      labels: ['Diwali', 'Holi', 'Christmas', 'Halloween', 'Lantern Festival', 'New Year', 'Birthday', 'Carnival'],
    ),
  ];
}
