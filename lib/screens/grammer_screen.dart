import 'package:flutter/material.dart';
import '../sqldb.dart';
import 'dart:io';

class GrammarScreen extends StatefulWidget {
  final int unitId;

  const GrammarScreen({Key? key, required this.unitId}) : super(key: key);

  @override
  _GrammarScreenState createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  final SqlDb db = SqlDb();

  Future<List<Map<String, dynamic>>> _fetchGrammars() async {
    final allGrammars = await db.getAllGrammars();
    return allGrammars
        .where((grammar) => grammar['unit_id'] == widget.unitId)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          'Grammar List - Unit ${widget.unitId}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _fetchGrammars(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator());

            if (!snapshot.hasData || snapshot.data!.isEmpty)
              return Center(
                child: Text(
                  'No grammar entries found for this unit.',
                  style: TextStyle(fontSize: 16),
                ),
              );

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final grammar = snapshot.data![index];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 6,
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      tilePadding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      childrenPadding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      leading: Icon(Icons.menu_book, color: Colors.deepPurple),
                      title: Text(
                        grammar['title'] ?? 'No Title',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      subtitle: Text(
                        'Unit: ${grammar['unit_id'] ?? 'Unknown'}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      children: [
                        Divider(),
                        Text(
                          "Content:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          grammar['content'] ?? '',
                          style: TextStyle(fontSize: 14),
                        ),
                        SizedBox(height: 10),
                        if (grammar['image_path'] != null &&
                            grammar['image_path'].toString().isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(grammar['image_path']),
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
