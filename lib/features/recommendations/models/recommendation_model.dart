class RecommendationModel {
  final String category;
  final String text;
  final String source;
  final String icon;
  final String applicableTime; // 'sabah', 'ogle', 'ikindi', 'aksam', 'yatsi', 'all'
  final bool isForCompleted;

  const RecommendationModel({
    required this.category,
    required this.text,
    required this.source,
    required this.icon,
    this.applicableTime = 'all',
    this.isForCompleted = false,
  });
}
