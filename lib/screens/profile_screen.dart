import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = "";
  String userEmail = "";
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    


    setState(() {
      final user = FirebaseAuth.instance.currentUser;

      String userName = user?.email?.split('@')[0] ?? "User";
      String userEmail = user?.email ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [

          // 👤 PROFILE HEADER
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                SizedBox(height: 10),
                Text(
                  userName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(userEmail, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          SizedBox(height: 20),

          // 🔐 ACCOUNT SECTION
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.edit),
                  title: Text("Edit Profile"),
                  onTap: () {
                    TextEditingController nameController =
                        TextEditingController(text: userName);

                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text("Edit Profile"),
                          content: TextField(
                            controller: nameController,
                            decoration: InputDecoration(labelText: "Name"),
                          ),
                          actions: [
                            TextButton(
                              child: Text("Cancel"),
                              onPressed: () => Navigator.pop(context),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  userName = nameController.text;
                                });

                                Navigator.pop(context);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Profile updated")),
                                );
                              },
                              child: Text("Save"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),

                Divider(),

                // 🔐 CHANGE PASSWORD
                ListTile(
                  leading: Icon(Icons.lock),
                  title: Text("Change Password"),
                  onTap: () {
                    TextEditingController emailController =
                        TextEditingController();

                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text("Change Password"),
                          content: TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              hintText: "Enter your email",
                            ),
                          ),
                          actions: [
                            TextButton(
                              child: Text("Cancel"),
                              onPressed: () => Navigator.pop(context),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                try {
                                  await FirebaseAuth.instance
                                      .sendPasswordResetEmail(
                                    email: emailController.text.trim(),
                                  );

                                  Navigator.pop(context);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Reset link sent")),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Error: $e")),
                                  );
                                }
                              },
                              child: Text("Send Reset Link"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),

                Divider(),

                // 🔐 FORGOT PASSWORD
                ListTile(
                  leading: Icon(Icons.lock_reset),
                  title: Text("Forgot Password"),
                  onTap: () {
                    TextEditingController emailController =
                        TextEditingController();

                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text("Reset Password"),
                          content: TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              hintText: "Enter your email",
                            ),
                          ),
                          actions: [
                            TextButton(
                              child: Text("Cancel"),
                              onPressed: () => Navigator.pop(context),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                try {
                                  await FirebaseAuth.instance
                                      .sendPasswordResetEmail(
                                    email: emailController.text.trim(),
                                  );

                                  Navigator.pop(context);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            "Reset link sent to email")),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Error: $e")),
                                  );
                                }
                              },
                              child: Text("Send"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: 15),

          // ⚙️ SETTINGS
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.dark_mode),
                  title: Text("Dark Mode"),
                  trailing: Switch(
                    value: isDark,
                    onChanged: (val) {
                      setState(() {
                        isDark = val;
                      });
                      MyApp.of(context)?.toggleTheme(val);
                    },
                  ),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.notifications),
                  title: Text("Notifications"),
                  trailing: Switch(
                    value: true,
                    onChanged: (val) {},
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 15),

          // 📊 EXTRA
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.star),
                  title: Text("Rate App"),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.share),
                  title: Text("Share App"),
                  onTap: () {},
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // 🚪 LOGOUT
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}