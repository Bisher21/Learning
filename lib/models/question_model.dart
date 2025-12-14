class Question {
  final String id;
  final String title;
  final Map<String, bool>? options; 
  final String? correctAnswer; 
  final String type;
  final List<Map<String, String>>? matchingPairs; 

 Question({
    required this.id,
    required this.title,
    this.options,
    this.correctAnswer,
    required this.type,
    this.matchingPairs,
  });

  @override
  String toString() {
    return 'Question(id: $id, title: $title, type: $type, options: $options, correctAnswer: $correctAnswer, matchingPairs: $matchingPairs)';
  }
}
