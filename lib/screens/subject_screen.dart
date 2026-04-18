import 'package:flutter/material.dart';
import 'pdf_screen.dart';

class SubjectScreen extends StatelessWidget {
  final String semester;

  SubjectScreen({super.key, required this.semester});

  final Map<String, Map<String, List<int>>> syllabusPages = {
    "sem1": {
      "Fundamental of Computer & IT": [2, 4],
      "Programming in C": [5, 6],
      "Basic Mathematics": [7, 8],
      "e-Governance": [9, 10],
      "Programming Paradigm & Internet": [11, 12],
      "Environmental Studies 1": [13, 16],
      "Computers and Ethics": [17, 19],
    },
    "sem2": {
      "Operating System": [25, 26],
      "Data Structure using C": [27, 28],
      "Digital Electronics": [29, 30],
      "Cyber Security & Law": [31, 33],
      "Health Awareness": [34, 35],
      "Communication Skill": [36, 37],
      "Clean Code": [38, 40],
    },
    "sem3": {
      "DBMS": [47, 48],
      "Web Designing": [49, 51],
      "Computer Network": [52, 54],
      "Digital Marketing": [55, 57],
      "Numerical Aptitude": [58, 59],
      "Environmental Studies II": [60, 64],
      "Digital Empowerment": [65, 67],
    },
    "sem4": {
      "JAVA Programming": [72, 73],
      "PHP Programming": [74, 75],
      "IoT": [76, 78],
      "e Commerce": [79, 80],
      "Reasoning Aptitude": [81, 82],
      "Challenges in Programming": [83, 84],
    },
    "sem5": {
      "Android Programming": [91, 92],
      "Python Programming": [93, 94],
      "Statistics": [95, 96],
      "ERP": [97, 98],
      "Mobile Computing": [99, 100],
      "Cloud Computing": [101, 103],
      "Computer Graphics": [104, 105],
    },
    "sem6": {
      "C# & .NET": [113, 114],
      "Software Engineering": [115, 117],
      "Big Data": [118, 119],
      "MIS": [120, 121],
      "Operation Research": [122, 123],
      "Graph Theory": [124, 126],
      "Logic": [126, 127],
    },
  };

 @override
    Widget build(BuildContext context) {

      final key = semester.toLowerCase().replaceAll("semester ", "sem");
      final Map<String, List<int>> subjects =
          syllabusPages[key] ?? {};

      return Scaffold(
        appBar: AppBar(title: Text("Subjects")),
        body: ListView(
          children: subjects.entries.map((entry) {

            final pages = entry.value; // 🔥 important

            return ListTile(
              title: Text(entry.key),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfScreen(
                      pdfPath: "assets/pdfs/full_syllabus.pdf",
                      startPage: pages[0],
                      endPage: pages[1],
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
      );
    }
}