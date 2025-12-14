import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../sqldb.dart';

class AddGrammarScreen extends StatefulWidget {
  @override
  _AddGrammarScreenState createState() => _AddGrammarScreenState();
}

class _AddGrammarScreenState extends State<AddGrammarScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  File? _selectedImage;
  bool _isSaving = false;

 
  List<Map<String, dynamic>> _units = [];
  int? _selectedUnitId;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  void _loadUnits() async {
    final units =
        await SqlDb()
            .getAllUnits(); 
    setState(() {
      _units = units;
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _saveGrammar() async {
    setState(() => _isSaving = true);

    int? unitId = _selectedUnitId;
    String title = _titleController.text.trim();
    String content = _contentController.text.trim();

    if (unitId == null || title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all required fields')),
      );
      setState(() => _isSaving = false);
      return;
    }

    try {
      await SqlDb().addGrammar(unitId, title, content, _selectedImage?.path);

      
      _titleController.clear();
      _contentController.clear();
      setState(() {
        _selectedImage = null;
        _selectedUnitId = null;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Grammar saved successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF3E8FF),
      appBar: AppBar(
        title: Text('Add Grammar'),
        backgroundColor: Color.fromARGB(255, 139, 30, 228),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            
            Center(
              child: Container(
                width:200,
                child: DropdownButtonFormField<int>(
                  value: _selectedUnitId,
                  items:
                      _units.map((unit) {
                        return DropdownMenuItem<int>(
                          value: unit['u_id'] as int,
                          child: Text(unit['unit']?.toString() ?? "No Name"),
                        );
                      }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedUnitId = val;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Select Unit',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),

            _buildTextField(
              _titleController,
              'Title',
              TextInputType.text,
              Icons.title,
            ),
            SizedBox(height: 12),
            _buildTextField(
              _contentController,
              'Content',
              TextInputType.multiline,
              Icons.description,
              maxLines: 5,
            ),
            SizedBox(height: 12),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    _selectedImage != null
                        ? Image.file(_selectedImage!, fit: BoxFit.cover)
                        : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 40, color: Colors.grey),
                              SizedBox(height: 8),
                              Text("Tap to select image"),
                            ],
                          ),
                        ),
              ),
            ),

            SizedBox(height: 20),
            _isSaving
                ? CircularProgressIndicator()
                : ElevatedButton.icon(
                  icon: Icon(Icons.save),
                  label: Text('Save Grammar'),
                  onPressed: _saveGrammar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    TextInputType type,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
