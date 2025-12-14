import 'package:flutter/material.dart';
import '../sqldb.dart';

class AddQuestionScreen extends StatefulWidget {
  @override
  _AddQuestionScreenState createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final TextEditingController _questionController = TextEditingController();
  
  final TextEditingController _shortAnswerController = TextEditingController();

  String _selectedQuestionType = 'Multiple Choice';
  int _trueFalseCorrect = 0;

  List<TextEditingController> optionControllers = [];
  int correctOptionIndex = 0;

  List<Map<String, String>> matchingPairs = [
    {'left': '', 'right': ''},
  ];
  List<Map<String, dynamic>> _units = [];
  int? _selectedUnitId;

  @override
  void initState() {
    super.initState();
    optionControllers = [TextEditingController(), TextEditingController()];
    _loadUnits();
  }

  void _loadUnits() async {
    final units = await SqlDb().getAllUnits();
    setState(() {
      _units = units;
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
   
    _shortAnswerController.dispose();
    for (var controller in optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }



  void _addQuestion() async {
    String questionText = _questionController.text;
    int unitId = _selectedUnitId ?? 0;

    if (_selectedQuestionType == 'Multiple Choice') {
      List<String> options =
          optionControllers.map((c) => c.text.trim()).toList();
      await SqlDb().addQuestionAndOptions(
        questionText,
        unitId,
        options,
        correctOptionIndex,
      );
    } else if (_selectedQuestionType == 'True/False') {
      List<String> options = ['True', 'False'];
      await SqlDb().addQuestionAndOptions(
        questionText,
        unitId,
        options,
        _trueFalseCorrect,
      );
    } else if (_selectedQuestionType == 'Short Answer') {
      String correctAnswer = _shortAnswerController.text;
      await SqlDb().addShortAnswerQuestion(questionText, unitId, correctAnswer);
    } else if (_selectedQuestionType == 'Matching') {
      await SqlDb().addMatchingQuestion(
        questionText,
        unitId,
        matchingPairs
            .where(
              (pair) => pair['left']!.isNotEmpty && pair['right']!.isNotEmpty,
            )
            .toList(),
      );
    }

    _questionController.clear();
    
    _shortAnswerController.clear();
    for (var c in optionControllers) {
      c.clear();
    }
    setState(() {
      correctOptionIndex = 0;
      _trueFalseCorrect = 0;
      matchingPairs = [
        {'left': '', 'right': ''},
      ];
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Question added successfully!')));
  }

  Widget _buildInputField(
    String label, {
    TextEditingController? controller,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildMultipleChoiceOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Options',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: optionControllers.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: correctOptionIndex,
                      onChanged: (val) {
                        setState(() {
                          correctOptionIndex = val!;
                        });
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: optionControllers[index],
                        decoration: InputDecoration(
                          labelText: 'Option ${index + 1}',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.remove_circle, color: Colors.red),
                      onPressed: () {
                        if (optionControllers.length > 2) {
                          setState(() {
                            if (correctOptionIndex == index) {
                              correctOptionIndex = 0;
                            } else if (correctOptionIndex > index) {
                              correctOptionIndex--;
                            }
                            optionControllers.removeAt(index).dispose();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                optionControllers.add(TextEditingController());
              });
            },
            icon: Icon(Icons.add),
            label: Text("Add Option"),
          ),
        ),
      ],
    );
  }

  Widget _buildTrueFalseBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _trueFalseOptionBox(0, 'True', Colors.green),
        _trueFalseOptionBox(1, 'False', Colors.red),
      ],
    );
  }

  Widget _trueFalseOptionBox(int value, String label, Color color) {
    bool isSelected = _trueFalseCorrect == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _trueFalseCorrect = value;
        });
      },
      child: Container(
        width: 120,
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Question'),
        backgroundColor: Color.fromARGB(255, 139, 30, 228),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Center(
              child: Container(
                width:200,
                child: DropdownButtonFormField<String>(
                  value: _selectedQuestionType,
                  items:
                      ['Multiple Choice', 'True/False', 'Short Answer', 'Matching']
                          .map(
                            (type) =>
                                DropdownMenuItem(value: type, child: Text(type)),
                          )
                          .toList(),
                  onChanged:
                      (value) => setState(() => _selectedQuestionType = value!),
                  decoration: InputDecoration(
                    labelText: 'Select Question Type',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
           
             const SizedBox(height: 16),
            Center(
              child: Container(
                width:200,
                child: DropdownButtonFormField<int>(
                  value: _selectedUnitId,
                  items:
                      _units.map((unit) {
                        return DropdownMenuItem<int>(
                          value: unit['u_id'],
                          child: Text(unit['unit']),
                        );
                      }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedUnitId = val;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Select Unit',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
             const SizedBox(height: 16),
            _buildInputField('Question Text', controller: _questionController),

            if (_selectedQuestionType == 'Multiple Choice')
              _buildMultipleChoiceOptions(),
            if (_selectedQuestionType == 'True/False') ...[
              SizedBox(height: 16),
              _buildTrueFalseBoxes(),
            ],
            if (_selectedQuestionType == 'Short Answer')
              _buildInputField(
                'Correct Answer',
                controller: _shortAnswerController,
              ),
            if (_selectedQuestionType == 'Matching') ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Matching Pairs',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              ...matchingPairs.asMap().entries.map((entry) {
                int index = entry.key;
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(labelText: 'Left'),
                            onChanged:
                                (val) => matchingPairs[index]['left'] = val,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(labelText: 'Right'),
                            onChanged:
                                (val) => matchingPairs[index]['right'] = val,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              matchingPairs.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      matchingPairs.add({'left': '', 'right': ''});
                    });
                  },
                  icon: Icon(Icons.add),
                  label: Text("Add Pair"),
                ),
              ),
            ],
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addQuestion,
              icon: Icon(Icons.save),
              label: Text('Save Question'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
           
          ],
        ),
      ),
    );
  }
}
