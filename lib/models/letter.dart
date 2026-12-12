class Example {
  final String word;
  final String image;
  final String audio;

  const Example({required this.word, required this.image, required this.audio});

  factory Example.fromJson(Map<String, dynamic> json) => Example(
        word: json['word'] as String,
        image: json['image'] as String,
        audio: json['audio'] as String,
      );
}

class Letter {
  final String id;
  final String char;
  final String type;
  final String audio;
  final List<Example> examples;

  const Letter({
    required this.id,
    required this.char,
    required this.type,
    required this.audio,
    required this.examples,
  });

  factory Letter.fromJson(Map<String, dynamic> json) => Letter(
        id: json['id'] as String,
        char: json['char'] as String,
        type: json['type'] as String,
        audio: json['audio'] as String,
        examples: (json['examples'] as List<dynamic>)
            .map((e) => Example.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  bool get isVowel => type == 'vowel';
}
