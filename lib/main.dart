import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'screens/profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/subject_screen.dart';
import 'screens/semester_screen.dart';
import 'data.dart';

class YearScreen extends StatelessWidget {
  final String semester;
  final String subject;

  YearScreen({required this.semester, required this.subject});

  @override
  Widget build(BuildContext context) {

    // 🔥 SAFE DATA FETCH
    final subjectData = appData[semester]?[subject];

    // ❌ Agar data nahi mila
    if (subjectData == null) {
      return Scaffold(
        appBar: AppBar(title: Text(subject)),
        body: Center(
          child: Text("Data not found"),
        ),
      );
    }

    final years = subjectData;

    return Scaffold(
      appBar: AppBar(title: Text(subject)),
      body: ListView(
        children: years.keys.map((year) {
          return ListTile(
            title: Text(year),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TypeScreen(   // ✅ FIX
                    semester: semester,
                    subject: subject,
                    year: year,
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
class TypeScreen extends StatelessWidget {
  final String semester;
  final String subject;
  final String year;

  TypeScreen({
    required this.semester,
    required this.subject,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {

    final types = appData[semester]![subject]![year]!;

    return Scaffold(
      appBar: AppBar(title: Text("$subject ($year)")),
      body: ListView(
        children: types.map((type) {
          return ListTile(
            title: Text(type),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PDFScreen(),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class PdfScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("PDF Viewer")),
      body: SfPdfViewer.asset('assets/pdf/file.pdf'),
    );
  }
}

class SemesterScreen extends StatelessWidget {
  const SemesterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    List<String> semesters = appData.keys.toList();

    return Scaffold(
      appBar: AppBar(title: Text("Semesters")),
      body: ListView.builder(
        itemCount: semesters.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(semesters[index]),
            trailing: Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SubjectScreen(semester: semesters[index]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme(bool value) {
    setState(() {
      isDark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: HomeScreen(), // 👈 yahi change hai
    );
  }
}

//////////////////////////////////////////////////////////////
// LOGIN
//////////////////////////////////////////////////////////////

class LoginScreen extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A3D62),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Login",
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email"),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Password"),
                ),
                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () async {
                    try {
                      await FirebaseAuth.instance.signInWithEmailAndPassword(
                        email: emailController.text.trim(),
                        password: passwordController.text.trim(),
                      );

                      // 🔥 PEHLE DATA SAVE KAR
                      SharedPreferences prefs = await SharedPreferences.getInstance();

                      prefs.setString(
                          'name', emailController.text.split('@')[0]);
                      prefs.setString('email', emailController.text);

                      // 🔥 FIR NAVIGATE KAR
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => HomeScreen()),
                      );

                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Login Failed ❌")),
                      );
                    }
                  },
                  child: Text("Login"),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SignupScreen()),
                    );
                  },
                  child: Text("Create Account"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////
// SIGNUP
//////////////////////////////////////////////////////////////

class SignupScreen extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Signup")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            SizedBox(height: 10),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password"),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );

                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Signup Failed ❌")),
                  );
                }
              },
              child: Text("Signup"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////
// HOME
//////////////////////////////////////////////////////////////

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  Set<String> favorites = {};

  List<Widget> screens() => [
    DashboardScreen(),
    ChatScreen(), // 👈 NEW
    FavoritesScreen(favorites: favorites),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens()[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        selectedItemColor: Color(0xFF0A3D62),
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: "AI Bot"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Fav"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////////
// DASHBOARD (PRO UI + ANIMATION)
//////////////////////////////////////////////////////////////

class DashboardScreen extends StatelessWidget {
  final List<Map<String, dynamic>> features = [
    {"title": "PYQ", "icon": Icons.book},
    {"title": "Notes", "icon": Icons.note},
    {"title": "Syllabus", "icon": Icons.menu_book},
    {"title": "Profile", "icon": Icons.person},
  ];

  @override
  Widget build(BuildContext context) {
    return 
    Scaffold(
      appBar: AppBar(
        title: Text(
          "ExamMate",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Color(0xFF0A3D62),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.notifications),
                Positioned(
                  right: 0,
                  child: CircleAvatar(
                    radius: 5,
                    backgroundColor: Colors.red,
                  ),
                )
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationScreen()),
              );
            },
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A3D62), Color(0xFF3C6382)],
          ),
        ),
        child: GridView.builder(
          padding: EdgeInsets.all(20),
          itemCount: features.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
          itemBuilder: (context, index) {
            return buildCard(
              context,
              features[index]["title"],
              features[index]["icon"],
            );
          },
        ),
      ),
    );
  }

  Widget buildCard(BuildContext context, String title, IconData icon) {
    return InkWell(
      onTap: () {
        if (title == "PYQ") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PYQScreen(favorites: {})),
          );
        } else if (title == "Notes") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NotesScreen()),
          );
        } else if (title == "Syllabus") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SemesterScreen(),
            ),
          );
        } else if (title == "Profile") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfileScreen()),
          );
        }
      },
      child: Container(
        margin: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFF0A3D62),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            SizedBox(height: 10),
            Text(title, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////
// OTHER SCREENS
//////////////////////////////////////////////////////////////

class NotesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes")),
      body: Center(child: Text("Notes coming soon 📚")),
    );
  }
}





//////////////////////////////////////////////////////////////
// PYQ + PDF
//////////////////////////////////////////////////////////////

class PYQScreen extends StatefulWidget {
  final Set<String> favorites;

  PYQScreen({required this.favorites});

  @override
  _PYQScreenState createState() => _PYQScreenState();
}

class _PYQScreenState extends State<PYQScreen> {

  String selectedCourse = "BSC IT";
  String selectedSem = "Semester 1";

  // 🔥 DATA
  Map<String, Map<String, List<String>>> coursesData = {
    "BSC IT": {
      "Semester 1": [
        "Fundamentals of Computer & IT",
        "Programming in C",
        "Basic Mathematics",
        "e-Governance",
        "Programming Paradigm & Internet Technology",
        "Computers and Ethics"
      ],
      "Semester 2": [
        "Operating System",
        "Data Structure using C",
        "Digital Electronics",
        "Cyber Security and Law",
        "Health Awareness & Hygiene",
        "The Art of Clean Code"
      ],
      "Semester 3": [
        "DBMS",
        "Web Designing (HTML, CSS, JavaScript)",
        "Computer Network",
        "Digital Marketing",
        "Numerical Aptitude",
        "Digital Empowerment"
      ],
      "Semester 4": [
        "Java Programming",
        "PHP Programming",
        "Introduction to IoT",
        "E-Commerce",
        "Reasoning Aptitude",
        "Challenges in Programming",
        "Communication skills"
      ],
      "Semester 5": [
        "Android Programming",
        "Python Programming",
        "Statistics",
        "Enterprise Resource Planning",
        "Cloud Computing"
      ],
      "Semester 6": [
        "C# and .NET Programming",
        "Software Engineering",
        "Big Data Analytics",
        "Management Information System",
        "Introduction to Logic"
      ],
    },
    "BSC CS": {
      "Semester 1": ["Subject 1", "Subject 2"],
      "Semester 2": ["Subject 3", "Subject 4"],
    },
    "BCA": {
      "Semester 1": ["Subject A", "Subject B"],
    }
  };

  List<String> filtered = [];

  @override
  Widget build(BuildContext context) {

    // 🔥 SAFE SUBJECT FETCH
    var subjects = coursesData[selectedCourse]?[selectedSem] ?? [];
    filtered = subjects;

    return Scaffold(
      appBar: AppBar(title: Text("PYQs")),
      body: Column(
        children: [

          // 🔽 COURSE DROPDOWN
          Padding(
            padding: EdgeInsets.all(10),
            child: DropdownButton<String>(
              value: selectedCourse,
              isExpanded: true,
              items: coursesData.keys.map((course) {
                return DropdownMenuItem(
                  value: course,
                  child: Text(course),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null && coursesData[value] != null && coursesData[value]!.isNotEmpty) {
                  setState(() {
                    selectedCourse = value;
                    selectedSem = coursesData[value]!.keys.first;
                  });
                }
              }
            ),
          ),

          // 🔽 SEMESTER DROPDOWN
          Padding(
            padding: EdgeInsets.all(10),
            child: DropdownButton<String>(
              value: coursesData[selectedCourse]!.containsKey(selectedSem)
                  ? selectedSem
                  : coursesData[selectedCourse]!.keys.first,
              isExpanded: true,
              items: coursesData[selectedCourse]!.keys.map((sem) {
                return DropdownMenuItem(
                  value: sem,
                  child: Text(sem),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedSem = value;
                  });
                }
              },
            ),
          ),

          // 📚 SUBJECT LIST
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                return ListTile(
                  title: Text(filtered[i]),

                  // ❤️ FAVORITE
                  trailing: IconButton(
                    icon: Icon(
                      widget.favorites.contains(filtered[i])
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      setState(() {
                        if (widget.favorites.contains(filtered[i])) {
                          widget.favorites.remove(filtered[i]);
                        } else {
                          widget.favorites.add(filtered[i]);
                        }
                      });
                    },
                  ),

                  // 📄 OPEN PDF
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => YearScreen(
                          semester: selectedSem,
                          subject: filtered[i],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
class FavoritesScreen extends StatelessWidget {
  final Set<String> favorites;

  FavoritesScreen({required this.favorites});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Favorites")),
      body: favorites.isEmpty
          ? Center(child: Text("No Favorites ❤️"))
          : ListView(
              children: favorites
                  .map((item) => ListTile(title: Text(item)))
                  .toList(),
            ),
    );
  }
}
class PDFScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("PDF")),
      body: SfPdfViewer.network(
        "https://www.africau.edu/images/default/sample.pdf",
      ),
    );
  }
}
class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  List<Map<String, dynamic>> messages = [];

  @override
    void initState() {
      super.initState();
      loadMessages();
    }

    void loadMessages() async {
      var snapshot = await FirebaseFirestore.instance
          .collection("chats")
          .orderBy("time")
          .get();

      setState(() {
        messages = snapshot.docs.map((doc) {
          return {
            "role": doc["role"],
            "text": doc["text"],
          };
        }).toList();
      });
    }

const String apiKey = String.fromEnvironment('API_KEY');

Future<String> getAIResponse(String question) async {
  try {
    final response = await http.post(
      Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
      headers: {
        "Authorization": "Bearer $apiKey",  // 🔥 IMPORTANT FIX
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "model": "llama-3.3-70b-versatile",
        "messages": [
          {"role": "user", "content": question}
        ]
      }),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      return data["choices"][0]["message"]["content"].toString();
    } else {
      return "❌ Error ${response.statusCode}";
    }
  } catch (e) {
    return "❌ Exception: $e";
  }
}

void sendMessage(String text) async {
  if (text.isEmpty) return;

  // user message add
  setState(() {
    messages.add({"role": "user", "text": text});
  });

  // 🔥 SAVE USER MESSAGE
  await FirebaseFirestore.instance.collection("chats").add({
    "text": text,
    "role": "user",
    "time": FieldValue.serverTimestamp(),
  });

  try {
    // API call
    String reply = await getAIResponse(text);

    // bot response add
    setState(() {
      messages.add({"role": "bot", "text": reply});
    });

    // 🔥 SAVE BOT MESSAGE
    await FirebaseFirestore.instance.collection("chats").add({
      "text": reply,
      "role": "bot",
      "time": FieldValue.serverTimestamp(),
    });

  } catch (e) {
    setState(() {
      messages.add({"role": "bot", "text": "❌ Error: $e"});
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("HelpDesk AI"),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: messages.map((msg) {
                bool isUser = msg["role"] == "user";

                return Container(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: 250),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green : Colors.grey[300],
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomLeft:
                            isUser ? Radius.circular(15) : Radius.circular(0),
                        bottomRight:
                            isUser ? Radius.circular(0) : Radius.circular(15),
                      ),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              }).toList(), // ⚠️ ye yahi hona chahiye
            ),
          ),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 10),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "Ask something...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.blue),
                  onPressed: () {
                    print("Button clicked");

                    if (controller.text.isNotEmpty) {
                      sendMessage(controller.text);
                      controller.clear();
                    }
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
class NotificationScreen extends StatelessWidget {
  final List<Map<String, String>> notifications = [
    {"title": "📄 New PYQ Added", "subtitle": "DBMS paper uploaded"},
    {"title": "📚 Notes Updated", "subtitle": "OS notes updated"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notifications 🔔")),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, i) {
          return ListTile(
            title: Text(notifications[i]["title"]!),
            subtitle: Text(notifications[i]["subtitle"]!),
          );
        },
      ),
    );
  }
}