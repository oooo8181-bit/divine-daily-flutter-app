class God {
  const God({
    required this.id,
    required this.name,
    required this.religion,
    required this.emoji,
    required this.mantra,
    required this.prompt,
    required this.storyPrompt,
    required this.imageQuery,
    required this.audio,
  });

  final String id;
  final String name;
  final String religion;
  final String emoji;
  final String mantra;
  final String prompt;
  final String storyPrompt;
  final String imageQuery;
  final String audio;

  factory God.fromJson(String id, Map<String, dynamic> json) {
    return God(
      id: id,
      name: json['name'] as String,
      religion: json['religion'] as String,
      emoji: json['emoji'] as String,
      mantra: json['mantra'] as String,
      prompt: json['prompt'] as String,
      storyPrompt: json['storyPrompt'] as String,
      imageQuery: json['imageQuery'] as String,
      audio: json['audio'] as String,
    );
  }
}
