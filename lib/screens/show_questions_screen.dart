import 'package:flutter/material.dart';
import '../sqldb.dart';

class ShowQuestionsScreen extends StatefulWidget {
  @override
  _ShowQuestionsScreenState createState() => _ShowQuestionsScreenState();
}

class _ShowQuestionsScreenState extends State<ShowQuestionsScreen> {
  final SqlDb sqlDb = SqlDb();

  List<Map<String, dynamic>> questions = [];
  Map<int, List<Map<String, dynamic>>> choicesMap = {};
  Map<int, List<Map<String, dynamic>>> matchingMap = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchQuestions();
  }

  Future<void> fetchQuestions() async {
    setState(() => isLoading = true);

    final questionsRaw = await sqlDb.readData('SELECT * FROM questions', []);
    final allQuestions = questionsRaw.cast<Map<String, dynamic>>();

    Map<int, List<Map<String, dynamic>>> tempChoicesMap = {};
    Map<int, List<Map<String, dynamic>>> tempMatchingMap = {};

    for (var question in allQuestions) {
      final questionId = question['id'] as int;

      if (question['type'] == 'multiple') {
        final choicesRaw = await sqlDb.readData(
          'SELECT * FROM choices WHERE Q_id = ?',
          [questionId],
        );
        tempChoicesMap[questionId] = choicesRaw.cast<Map<String, dynamic>>();
      } else if (question['type'] == 'matching') {
        final matchesRaw = await sqlDb.readData(
          'SELECT * FROM matching_pairs WHERE question_id = ?',
          [questionId],
        );
        tempMatchingMap[questionId] = matchesRaw.cast<Map<String, dynamic>>();
      }
    }

    setState(() {
      questions = allQuestions;
      choicesMap = tempChoicesMap;
      matchingMap = tempMatchingMap;
      isLoading = false;
    });
  }

  Future<void> deleteQuestion(int questionId) async {
    await sqlDb.deleteData('DELETE FROM questions WHERE id = ?', [questionId]);
    await fetchQuestions();
  }
 void _deleteAllQuestions() async {
  await sqlDb.deleteAllQuestions();
  await fetchQuestions();  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("All questions deleted")),
  );
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Show Questions'),
        backgroundColor: Colors.deepPurple,
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : questions.isEmpty
              ? Center(
                child: Text(
                  'No questions added yet.',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              )
              : ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final question = questions[index];
                  return _buildQuestionCard(question);
                },
              ),
              
           floatingActionButton:FloatingActionButton.extended
           (onPressed: _deleteAllQuestions, 
           label: Text('Delete All Questions')) ,
              
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question) {
    final int questionId = question['id'];
    final String questionText = question['question_text'];
    final String questionType = question['type'];
    final String? correctAnswer = question['correct_answer'];

    final choices = choicesMap[questionId] ?? [];
    final matchingPairs = matchingMap[questionId] ?? [];

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q$questionId: $questionText',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            SizedBox(height: 12),

            if (questionType == 'multiple') ...[
              Text('Choices:', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              ...choices.map((choice) {
                final isCorrect = (choice['is_correct'] ?? 0) == 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        isCorrect ? Icons.check_circle : Icons.circle_outlined,
                        color: isCorrect ? Colors.green : Colors.grey,
                      ),
                      SizedBox(width: 8),
                      Expanded(child: Text(choice['choices_text'] ?? '')),
                    ],
                  ),
                );
              }).toList(),
            ] else if (questionType == 'short') ...[
              Text(
                'Answer:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                correctAnswer ?? 'No answer provided',
                style: TextStyle(fontSize: 16),
              ),
            ] else if (questionType == 'matching') ...[
              Text(
                'Matching Pairs:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              SizedBox(height: 8),
              ...matchingPairs.map((pair) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.link, color: Colors.blueAccent),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${pair['left_item']} ↔ ${pair['right_item']}',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ] else ...[
              Text(
                'Unknown question type',
                style: TextStyle(color: Colors.redAccent),
              ),
            ],

            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder:
                          (_) => AlertDialog(
                            title: Text('Confirm Deletion'),
                            content: Text(
                              'Are you sure you want to delete this question?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                    );

                    if (confirm == true) {
                      await deleteQuestion(questionId);
                    }
                  },
                  icon: Icon(Icons.delete, color: Colors.red),
                  label: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
