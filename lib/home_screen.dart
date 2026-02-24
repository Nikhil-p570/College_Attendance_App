import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'student_model.dart';

import 'package:share_plus/share_plus.dart'; // Add this import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // We'll use a local list to manage state updates
  late List<Student> _students;

  @override
  void initState() {
    super.initState();
    _students = studentsList;
  }

  void _toggleSelection(int index) {
    setState(() {
      _students[index].isSelected = !_students[index].isSelected;
    });
  }

  void _inverseSelection() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Inverse"),
          content: const Text("Are sure you want to inverse the selection? All unchecked will become checked and vice versa."),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                setState(() {
                  for (var student in _students) {
                    student.isSelected = !student.isSelected;
                  }
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _removeSelection() {
    setState(() {
      for (var student in _students) {
        student.isSelected = false;
      }
    });
  }

  void _copySelection() {
    String selectedText = _getSelectedStudentsText();
    Clipboard.setData(ClipboardData(text: selectedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Selected list copied to clipboard!')),
    );
  }

  void _shareSelection() {
    String selectedText = _getSelectedStudentsText();
    if (selectedText == "No students selected") {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students selected to share!')),
      );
      return;
    }
    Share.share(selectedText);
  }

  String _getSelectedStudentsText() {
    List<Student> selected = _students.where((s) => s.isSelected).toList();
    if (selected.isEmpty) return "No students selected";
    
    StringBuffer buffer = StringBuffer();
    for (var student in selected) {
      buffer.writeln('${student.rollNumber}\t${student.fullName}');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IT B Student List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount: _students.length,
              itemBuilder: (context, index) {
                final student = _students[index];
                return CheckboxListTile(
                  value: student.isSelected,
                  title: Text(student.rollNumber),
                  subtitle: Text(student.fullName),
                  onChanged: (bool? value) {
                    _toggleSelection(index);
                  },
                );
              },
            ),
          ),
          const Divider(thickness: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _inverseSelection,
                  child: const Text('Inverse Selection'),
                ),
                ElevatedButton(
                  onPressed: _removeSelection,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: const Text('Remove Selection'),
                ),
              ],
            ),
          ),
          const Divider(thickness: 2),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Selected Students:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      tooltip: 'Share List',
                      onPressed: _shareSelection,
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      tooltip: 'Copy List',
                      onPressed: _copySelection,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                border: Border(top: BorderSide(color: Colors.grey.shade400)),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  _getSelectedStudentsText(),
                  style: const TextStyle(fontFamily: 'Monospace'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
