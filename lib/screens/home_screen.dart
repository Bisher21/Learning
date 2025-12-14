import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../widgets/result_box.dart';
import '../sqldb.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  final int unitId;
  final String studentEmail;


  const HomeScreen({
    Key? key,
    required this.unitId,
    required this.studentEmail,
   
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SqlDb db = SqlDb();
  List<Question> _questions = [];
  int index = 0;
  int score = 0;
  bool isAnswered = false;
  TextEditingController _shortAnswerController = TextEditingController();
  Map<String, String?> _studentMatches = {};
  List<String> _shuffledRights = []; 
  String _shortAnswerText = '';


  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    try {
      final qData = await db.readData(
          'SELECT * FROM questions WHERE Q_unit = ?', [widget.unitId]);
      final optData = await db.readData(
          'SELECT * FROM choices WHERE Q_unit = ?', [widget.unitId]);
      final matchData = await db.readData(
          'SELECT * FROM matching_pairs WHERE question_id IN (SELECT id FROM questions WHERE Q_unit = ?)',
          [widget.unitId]);

      List<Question> loadedQuestions = qData.map((q) {
        final type = q['type'] as String;
        Map<String, bool>? opts;
        List<Map<String, String>>? pairs;

        if (type == 'multiple' || type == 'True/False') {
          final those = optData.where((o) => o['Q_id'] == q['id']);
          opts = {
            for (var o in those)
              o['choices_text'] as String: (o['is_correct'] == 1)
          };
        } else if (type == 'matching') {
          final those = matchData.where((m) => m['question_id'] == q['id']);
          pairs = those
              .map((m) => {
                    'left': m['left_item'] as String,
                    'right': m['right_item'] as String,
                  })
              .toList();
        
        }

        return Question(
          id: q['id'].toString(),
          title: q['question_text'] as String,
          type: type,
          options: opts,
          correctAnswer: q['correct_answer'] as String?,
          matchingPairs: pairs,
        );
      }).toList();

      loadedQuestions.shuffle(Random());
      setState(() => _questions = loadedQuestions);

      _prepareMatchingOptions();
    } catch (e) {
      print("Error fetching questions: $e");
    }
  }

  void _prepareMatchingOptions() {
    final pairs = _questions.isNotEmpty ? _questions[index].matchingPairs : null;
    if (pairs != null) {
      _studentMatches.clear();
      for (var p in pairs) {
        _studentMatches[p['left']!] = null;
      }
      _shuffledRights = pairs.map((p) => p['right']!).toList()..shuffle();
    }
  }

  void _submitMatching() {
    final pairs = _questions[index].matchingPairs!;
    int correctCount = 0;
    for (var pair in pairs) {
      if (_studentMatches[pair['left']] == pair['right']) correctCount++;
    }
    if (correctCount == pairs.length) score++;
    setState(() => isAnswered = true);
  }

  void _next() async {
    if (index < _questions.length - 1) {
      setState(() {
        index++;
        isAnswered = false;
        _shortAnswerController.clear();
        _shortAnswerText = '';

      });
     
      _prepareMatchingOptions();
    } else {
      await db.saveStudentScore(widget.studentEmail, widget.unitId, score);


  

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ResultBox(
          result: score,
          questionLength: _questions.length,
          onPressed: () {
            Navigator.pop(context);
            setState(() {
              index = 0;
              score = 0;
              isAnswered = false;
              _shortAnswerText = '';
              _prepareMatchingOptions();
            });
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Quiz')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final q = _questions[index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz App'),
        backgroundColor: Color.fromARGB(255, 139, 30, 228),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Score: $score'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question ${index + 1}/${_questions.length}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(q.title, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),

            if (q.type == 'multiple' || q.type == 'True/False') ...[
              ...q.options!.entries.map((e) => ListTile(
                    title: Text(e.key),
                    tileColor: isAnswered
                        ? (e.value ? Colors.green[100] : Colors.red[100])
                        : null,
                    onTap: isAnswered
                        ? null
                        : () {
                            if (e.value) score++;
                            setState(() => isAnswered = true);
                          },
                  )),
            ] else if (q.type == 'short') ...[
                TextField(
    controller: _shortAnswerController,
    onChanged: (val) {
      setState(() {
        //     
        _shortAnswerText = val.trim();
      });
    },
  ),
  SizedBox(height: 10),
  ElevatedButton(
    onPressed: (isAnswered || _shortAnswerText.isEmpty)
        ? null
        : () {
            if (_shortAnswerText.toLowerCase() ==
                q.correctAnswer!.toLowerCase()) {
              score++;
            }
            setState(() => isAnswered = true);
          },
    child: Text('Submit'),
  ),

            ] else if (q.type == 'matching') ...[
              Expanded(
                child: ListView(
                  children: q.matchingPairs!.map((pair) {
                    final left = pair['left']!;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text(left)),
                          SizedBox(width: 16),
                          Expanded(
                            child: DropdownButton<String?>(
                              isExpanded: true,
                              hint: Text('Match'),
                              value: _studentMatches[left],
                              items: _shuffledRights
                                  .map((r) => DropdownMenuItem(
                                      value: r, child: Text(r)))
                                  .toList(),
                              onChanged: isAnswered
                                  ? null
                                  : (val) {
                                      setState(() {
                                        _studentMatches[left] = val;
                                      });
                                    },
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              ElevatedButton(
                onPressed: (isAnswered ||
                        _studentMatches.values.any((v) => v == null))
                    ? null
                    : _submitMatching,
                child: Text('Submit Matching'),
              ),
            ],

            if (isAnswered)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(index < _questions.length - 1 ? 'Next' : 'Finish'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
