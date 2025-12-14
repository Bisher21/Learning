import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'add_question_screen.dart';
import 'show_questions_screen.dart';
import 'add_grammar_screen.dart';
import 'show_grammar_screen.dart';
import 'student_score_screen.dart';
import 'add_units_screen.dart';
import '../screens/loginscreen.dart';

class TeacherHomeScreen extends StatefulWidget {
  @override
  _TeacherHomeScreenState createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  bool showQuestionMenu = false;
  bool showGrammarMenu = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 139, 30, 228),
        title: Text("Teacher Dashboard", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LoginRegisterScreen()),
              ),
        ),
      ),
      body: Stack(
        children: [
        
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 139, 30, 228),
                  Color.fromARGB(255, 180, 95, 240),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
         
          Positioned(
            top: 40,
            left: 30,
            child: Opacity(
              opacity: 0.1,
              child: Icon(Icons.circle, size: 120, color: Colors.white),
            ),
          ),
          Positioned(
            bottom: 80,
            right: 40,
            child: Opacity(
              opacity: 0.1,
              child: Icon(Icons.star, size: 100, color: Colors.white),
            ),
          ),
          Positioned(
            top: 200,
            right: -30,
            child: Opacity(
              opacity: 0.08,
              child: Icon(Icons.square, size: 150, color: Colors.white),
            ),
          ),

        
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedTextKit(
                      animatedTexts: [
                        TypewriterAnimatedText(
                          'Hello Teacher',
                          textStyle: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          speed: Duration(milliseconds: 100),
                        ),
                        TypewriterAnimatedText(
                          'Ready to shape minds?',
                          textStyle: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          speed: Duration(milliseconds: 100),
                        ),
                        TypewriterAnimatedText(
                          'Inspire every lesson!',
                          textStyle: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          speed: Duration(milliseconds: 100),
                        ),
                      ],
                      repeatForever: true,
                      pause: Duration(milliseconds: 1000),
                      displayFullTextOnTap: true,
                      stopPauseOnTap: true,
                    ),
                    SizedBox(height: 40),

                    
                    buildMainButton("Questions", () {
                      setState(() {
                        showQuestionMenu = !showQuestionMenu;
                        showGrammarMenu = false;
                      });
                    }),
                    if (showQuestionMenu) ...[
                      buildSubButton("Add Question", () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddQuestionScreen(),
                          ),
                        );
                      }),
                      buildSubButton("Show Questions", () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ShowQuestionsScreen(),
                          ),
                        );
                      }),
                    ],

                    SizedBox(height: 20),

                    
                    buildMainButton("Grammar", () {
                      setState(() {
                        showGrammarMenu = !showGrammarMenu;
                        showQuestionMenu = false;
                      });
                    }),
                    if (showGrammarMenu) ...[
                      buildSubButton("Add Grammar", () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AddGrammarScreen()),
                        );
                      }),
                      buildSubButton("Show Grammar", () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ShowGrammarScreen(),
                          ),
                        );
                      }),
                    ],

                    SizedBox(height: 20),

                  
                    buildMainButton("Scores", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StudentScoresScreen(),
                        ),
                      );
                    }),

                    SizedBox(height: 20),

                    
                    buildMainButton("Units", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddUnitsScreen(), 
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMainButton(String text, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Color.fromARGB(255, 139, 30, 228),
          padding: EdgeInsets.symmetric(vertical: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget buildSubButton(String text, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple[100],
          foregroundColor: Colors.black,
          padding: EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        child: Text(text, style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
