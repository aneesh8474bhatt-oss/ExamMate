import 'package:flutter/material.dart';
import 'subject_screen.dart';

class SemesterScreen extends StatelessWidget {
  const SemesterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<String> semesters = [
      "sem1",
      "sem2",
      "sem3",
      "sem4",
      "sem5",
      "sem6",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Select Semester")),
      body: ListView.builder(
        itemCount: semesters.length,
        itemBuilder: (context, index) {
          String sem = semesters[index];

          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              title: Text("Semester ${index + 1}"),
              trailing: Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubjectScreen(semester: sem),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}