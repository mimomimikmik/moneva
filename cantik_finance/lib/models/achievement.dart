class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final String category; // 'transaction', 'income', 'streak', 'pet', 'special'
  final int xpReward;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    this.xpReward = 50,
  });
}
