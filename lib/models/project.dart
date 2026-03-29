import 'dart:math';

String generateId() {
  final now = DateTime.now().millisecondsSinceEpoch;
  final random = Random();
  final base36Time = now.toRadixString(36);
  final randomPart = List.generate(9, (_) => random.nextInt(36).toRadixString(36)).join();
  return '$base36Time$randomPart';
}

class Character {
  String name;
  String personality;
  String background;
  String strengths;
  String flaws;

  Character({
    this.name = '',
    this.personality = '',
    this.background = '',
    this.strengths = '',
    this.flaws = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'personality': personality,
        'background': background,
        'strengths': strengths,
        'flaws': flaws,
      };

  factory Character.fromJson(Map<String, dynamic> json) => Character(
        name: json['name'] ?? '',
        personality: json['personality'] ?? '',
        background: json['background'] ?? '',
        strengths: json['strengths'] ?? '',
        flaws: json['flaws'] ?? '',
      );

  Character copyWith({
    String? name,
    String? personality,
    String? background,
    String? strengths,
    String? flaws,
  }) =>
      Character(
        name: name ?? this.name,
        personality: personality ?? this.personality,
        background: background ?? this.background,
        strengths: strengths ?? this.strengths,
        flaws: flaws ?? this.flaws,
      );
}

class Chapter {
  final String id;
  final int number;
  String title;
  String content;
  final String createdAt;

  Chapter({
    String? id,
    required this.number,
    String? title,
    this.content = '',
    String? createdAt,
  })  : id = id ?? generateId(),
        title = title ?? 'Chapter $number',
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'title': title,
        'content': content,
        'createdAt': createdAt,
      };

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        id: json['id'],
        number: json['number'] ?? 1,
        title: json['title'],
        content: json['content'] ?? '',
        createdAt: json['createdAt'],
      );

  Chapter copyWith({String? title, String? content}) => Chapter(
        id: id,
        number: number,
        title: title ?? this.title,
        content: content ?? this.content,
        createdAt: createdAt,
      );
}

class Project {
  final String id;
  String title;
  String genre;
  List<Character> characters;
  String style;
  String tone;
  String length;
  List<Chapter> chapters;
  final String createdAt;
  String updatedAt;
  int wordCount;
  String status;

  Project({
    String? id,
    this.title = 'Untitled Story',
    this.genre = 'Fantasy',
    List<Character>? characters,
    this.style = 'Professional',
    this.tone = 'Dramatic',
    this.length = 'Short Story',
    List<Chapter>? chapters,
    String? createdAt,
    String? updatedAt,
    this.wordCount = 0,
    this.status = 'draft',
  })  : id = id ?? generateId(),
        characters = characters ?? [],
        chapters = chapters ?? [],
        createdAt = createdAt ?? DateTime.now().toIso8601String(),
        updatedAt = updatedAt ?? DateTime.now().toIso8601String();

  void recalculateWordCount() {
    wordCount = chapters.fold(0, (sum, ch) {
      final words = ch.content.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
      return sum + words;
    });
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'genre': genre,
        'characters': characters.map((c) => c.toJson()).toList(),
        'style': style,
        'tone': tone,
        'length': length,
        'chapters': chapters.map((c) => c.toJson()).toList(),
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'wordCount': wordCount,
        'status': status,
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'],
        title: json['title'] ?? 'Untitled Story',
        genre: json['genre'] ?? 'Fantasy',
        characters: (json['characters'] as List<dynamic>?)
                ?.map((c) => Character.fromJson(c))
                .toList() ??
            [],
        style: json['style'] ?? 'Professional',
        tone: json['tone'] ?? 'Dramatic',
        length: json['length'] ?? 'Short Story',
        chapters: (json['chapters'] as List<dynamic>?)
                ?.map((c) => Chapter.fromJson(c))
                .toList() ??
            [],
        createdAt: json['createdAt'],
        updatedAt: json['updatedAt'],
        wordCount: json['wordCount'] ?? 0,
        status: json['status'] ?? 'draft',
      );
}
