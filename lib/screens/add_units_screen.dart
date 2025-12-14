import 'package:flutter/material.dart';
import '../sqldb.dart';

class AddUnitsScreen extends StatefulWidget {
  const AddUnitsScreen({Key? key}) : super(key: key);

  @override
  State<AddUnitsScreen> createState() => _AddUnitsScreenState();
}

class _AddUnitsScreenState extends State<AddUnitsScreen> {
  final SqlDb db = SqlDb();
  final TextEditingController _unitController = TextEditingController();

  List<Map<String, dynamic>> _units = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUnits();
  }

  Future<void> _fetchUnits() async {
    setState(() => _isLoading = true);
    final data = await db.getAllUnits();
    setState(() {
      _units = data;
      _isLoading = false;
    });
  }

  Future<void> _addUnit() async {
    final unitName = _unitController.text.trim();
    if (unitName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please enter unit name")));
      return;
    }
    await db.addUnit(unitName);
    _unitController.clear();
    await _fetchUnits();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Unit added successfully.")));
  }

  Future<void> _deleteUnit(int id) async {
    await db.deleteUnit(id);
    await _fetchUnits();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Unit deleted")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 139, 30, 228),
        title: const Text("Manage Units"),
      ),
      body: Column(
        children: [
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _unitController,
                    decoration: InputDecoration(
                      hintText: "Enter unit name",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: Icon(Icons.book, color: Colors.deepPurple),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addUnit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ),

          
          Expanded(
            child:
                _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _units.isEmpty
                    ? Center(
                      child: Text(
                        "No units added yet",
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _units.length,
                      itemBuilder: (context, index) {
                        final unit = _units[index];
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.deepPurple,
                              child: Icon(Icons.menu_book, color: Colors.white),
                            ),
                            title: Text(
                              unit['unit'],
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                _deleteUnit(unit['u_id']);
                              },
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
