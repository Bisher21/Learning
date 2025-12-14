import 'package:flutter/material.dart';
import '../screens/grammer_screen.dart';
import '../screens/home_screen.dart';
import '../sqldb.dart';
import '../screens/loginscreen.dart';

class UnitsScreen extends StatefulWidget {
  final String studentEmail;

  const UnitsScreen({Key? key, required this.studentEmail})
    : super(key: key);

  @override
  _UnitsScreenState createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  final SqlDb db = SqlDb();
  List<Map<String, dynamic>> units = [];
  List<bool> unitLocked = [];

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    try {
      final fetchedUnits = await db.getAllUnits();     
      List<bool> lockStatus = List.generate(fetchedUnits.length, (i) => true);

      if (lockStatus.isNotEmpty) lockStatus[0] = false;    

      for (int i = 1; i < fetchedUnits.length; i++) {
        final previousUnitId = fetchedUnits[i - 1]['u_id'];
        final prevScore =
            await db.getStudentScore(widget.studentEmail, previousUnitId) ?? 0;
        final totalQuestions =
            await db.getUnitQuestionCount(previousUnitId) ?? 0;

      
        if (totalQuestions == 0 || prevScore < totalQuestions) {
          lockStatus[i] = true;  
        } else {
          lockStatus[i] = false;  
        }
      }

      setState(() {
        units = fetchedUnits;
        unitLocked = lockStatus;
      });
    } catch (e) {
      print("Error loading units: $e");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Unit', style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromARGB(255, 139, 30, 228),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LoginRegisterScreen()),
              ),
        ),
      ),
      body:
          units.isEmpty
              ? Center(child: Text("No units available."))
              : ListView.builder(
                itemCount: units.length,
                itemBuilder: (context, index) {
                  final unit = units[index];
                  final unitId = unit['u_id'];
                  final unitName = unit['unit'];
                  final isLocked = unitLocked[index];

                  return Card(
                    color:
                        isLocked
                            ? Colors.grey
                            : Color.fromARGB(255, 207, 131, 237),
                    margin: EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Text(
                            unitName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontFamily: 'Pacifico',
                            ),
                          ),
                          SizedBox(height: 10),
                          if (isLocked && index > 0)
                            Column(
                              children: [
                                Icon(Icons.lock, size: 40, color: Colors.white),
                                SizedBox(height: 8),
                                Text(
                                  'Complete "${units[index - 1]['unit']}" with perfect score to unlock',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => HomeScreen(
                                              unitId: unitId,
                                              studentEmail: widget.studentEmail,
                                           
                                            ),
                                      ),
                                    ).then((_) {
                                      _loadUnits();  
                                    });
                                  },
                                  child: Text('Start Quiz'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                GrammarScreen(unitId: unitId),
                                      ),
                                    );
                                  },
                                  child: Text('Review Grammar'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
