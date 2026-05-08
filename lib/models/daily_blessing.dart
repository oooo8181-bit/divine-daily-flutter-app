class DailyBlessing {
  const DailyBlessing({
    required this.title,
    required this.quoteHindi,
    required this.quoteEnglish,
    required this.story,
    required this.imageUrl,
    required this.generatedAt,
  });

  final String title;
  final String quoteHindi;
  final String quoteEnglish;
  final String story;
  final String imageUrl;
  final DateTime generatedAt;

  String get shareText {
    return '$title\n\n$quoteHindi\n$quoteEnglish\n\n$story\n\n- Divine Daily';
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'quoteHindi': quoteHindi,
      'quoteEnglish': quoteEnglish,
      'story': story,
      'imageUrl': imageUrl,
      'generatedAt': generatedAt.toIso8601String(),
    };
  }

  factory DailyBlessing.fromJson(Map<String, dynamic> json) {
    return DailyBlessing(
      title: json['title'] as String,
      quoteHindi: json['quoteHindi'] as String,
      quoteEnglish: json['quoteEnglish'] as String,
      story: json['story'] as String,
      imageUrl: json['imageUrl'] as String,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }
}
