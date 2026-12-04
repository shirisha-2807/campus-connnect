import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();


Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
   await Firebase.initializeApp();

  notificationsPlugin.show(
    0,
    message.notification?.title,
    message.notification?.body,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'campus_channel',
        'Campus Notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  await messaging.requestPermission();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await messaging.subscribeToTopic("campus_connect");

  String? token = await messaging.getToken();
  print("FCM TOKEN: $token");

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);

  await notificationsPlugin.initialize(initSettings);
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'campus_channel',
  'Campus Notifications',
  description: 'Campus Connect notifications',
  importance: Importance.high,
);

await notificationsPlugin
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
    ?.createNotificationChannel(channel);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    notificationsPlugin.show(
      0,
      message.notification?.title,
      message.notification?.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'campus_channel',
          'Campus Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  });

  runApp(const CampusConnect());
}

/* ================= SUBJECT MAP ================= */

const Map<String, Map<String, List<String>>> subjectMap = {
  "CSE": {
    "1-1": [
      "Matrices and Calculus",
      "Engineering Chemistry",
      "Programming for Problem Solving",
      "Basic Electrical Engineering"
    ],
    "1-2": [
      "Ordinary Differential Equations and Vector Calculus",
      "Applied Physics",
      "English for Skill Enhancement",
      "Electronic Devices and Circuits"
    ],
    "2-1": [
      "Digital Electronics",
      "Data Structures",
      "Computer Oriented Statistical Methods",
      "Computer Organization and Architecture",
      "Object Oriented Programming through Java"
    ],
    "2-2": [
      "Discrete Mathematics",
      "Business Economics & Financial Analysis",
      "Operating Systems",
      "Database Management Systems",
      "Software Engineering"
    ],
    "3-1": [
      "Natural Language Processing",
      "DevOps",
      "Design and Analysis of Algorithms",
      "Data Analytics",
      "Computer Networks"
    ],
    "3-2": [
      "Machine Learning",
      "Formal Languages and Automata Theory",
      "Artificial Intelligence",
      "Scripting Language",
      "Environmental Impact Assessment"
    ],
    "4-1": [
      "Cryptography and Network Security",
      "Compiler Design",
      "Cloud Computing",
      "Ad hoc & Sensor Networks"
    ],
    "4-2": [
      "Organizational Behavior",
      "Deep Learning"
    ],
  },
  "CSM": {
    "1-1": [
      "Matrices and Calculus",
      "Applied Physics",
      "Programming for Problem Solving",
      "English For Skill Enhancement"
    ],
    "1-2": [
      "Ordinary Differential Equations and Vector Calculus",
      "Engineering Chemistry",
      "Basic Electrical Engineering",
      "Electronic Devices and Circuits"
    ],
    "2-1": [
      "Software Engineering",
      "Operating Systems",
      "Mathematical and Statistical Foundations",
      "Computer Organization and Architecture",
      "Data Structures"
    ],
    "2-2": [
      "Discrete Mathematics",
      "Introduction to Artificial Intelligence",
      "Object Oriented Programming Through Java",
      "Database Management Systems",
      "Automata Theory and Compiler Design"
    ],
    "3-1": [
      "Machine Learning",
      "Design and Analysis of Algorithms",
      "Business Economics and Financial Analysis",
      "Computer Networks"
    ],
    "3-2": [
      "Knowledge Representation and Reasoning ",
      "Data Analytics ",
      "Natural Language Processing ",
      "Software Testing Methodologies",
      "Environmental Impact Assessment"
    ],
    "4-1": [
      "Deep Learning",
      "Natural Inspired Computing",
      "Professional Practice, Law & Ethics",
      "Cloud Computing"
    ],
    "4-2": [
      "Ad-hoc & Sensor Networks ",
      "Cognitive Computing"
    ]
  }
};

/* ================= APP ================= */

class CampusConnect extends StatelessWidget {
  const CampusConnect({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Connect',
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}

/* ================= LOGIN ================= */

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  String branch = "CSE";

  void login() {

  // 1️⃣ Check empty fields
  if (nameController.text.trim().isEmpty ||
      emailController.text.trim().isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please enter Name and Email"),
      ),
    );
    return;
  }

  // 2️⃣ Check valid email
  if (!emailController.text.contains("@gmail.com")) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Enter a valid email"),
      ),
    );
    return;
  }

  // 3️⃣ Admin login
  if (emailController.text.trim() ==
      "vupparapallishirisha@gmail.com") {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminDashboard(),
      ),
    );

  } else {

    // 4️⃣ Student login
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentDashboard(
          branch: branch,
        ),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.purpleAccent],
          ),
        ),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 25),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Campus Connect",
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple),
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField(
                  value: branch,
                  items: ["CSE", "CSM"]
                      .map((e) =>
                          DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      branch = val!;
                    });
                  },
                ),
                const SizedBox(height: 25),
                ElevatedButton(onPressed: login, child: const Text("Login"))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= STUDENT DASHBOARD ================= */

class StudentDashboard extends StatelessWidget {
  final String branch;

  const StudentDashboard({super.key, required this.branch});

  Widget dashboardCard(
      BuildContext context, String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.deepPurple, Colors.purpleAccent],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(width: 20),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        children: [
          dashboardCard(
              context,
              "Notes",
              Icons.menu_book,
              SemesterPage(collection: "notes", branch: branch)),
          dashboardCard(
              context,
              "Important Questions",
              Icons.question_answer,
              SemesterPage(collection: "imp_questions", branch: branch)),
          dashboardCard(
              context,
              "Notifications",
              Icons.notifications,
              const DirectListPage(collection: "notifications")),
          dashboardCard(
              context,
              "Notice",
              Icons.campaign,
              const DirectListPage(collection: "notice")),
        ],
      ),
    );
  }
}

/* ================= SEMESTER PAGE ================= */

class SemesterPage extends StatelessWidget {
  final String collection;
  final String branch;

  const SemesterPage(
      {super.key, required this.collection, required this.branch});

  @override
  Widget build(BuildContext context) {
    final semesters = subjectMap[branch]!.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Semester"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView.builder(
        itemCount: semesters.length,
        itemBuilder: (context, index) {
          final sem = semesters[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text("Semester $sem"),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubjectPage(
                        branch: branch,
                        semester: sem,
                        collection: collection),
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

/* ================= SUBJECT PAGE ================= */

class SubjectPage extends StatelessWidget {
  final String branch;
  final String semester;
  final String collection;

  const SubjectPage(
      {super.key,
      required this.branch,
      required this.semester,
      required this.collection});

  @override
  Widget build(BuildContext context) {
    final subjects = subjectMap[branch]![semester]!;

    return Scaffold(
      appBar: AppBar(
        title: Text("Semester $semester"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView.builder(
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(subject),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FileListPage(
                        branch: branch,
                        semester: semester,
                        subject: subject,
                        collection: collection),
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

/* ================= FILE LIST ================= */

class FileListPage extends StatelessWidget {
  final String branch;
  final String semester;
  final String subject;
  final String collection;

  const FileListPage(
      {super.key,
      required this.branch,
      required this.semester,
      required this.subject,
      required this.collection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subject),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection(collection)
            .where("semester", isEqualTo: semester)
            .where("branch", isEqualTo: branch)
            .where("subject", isEqualTo: subject)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No files uploaded"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data["title"]),
                  subtitle: Text(data["description"] ?? ""),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () async {
                    await launchUrl(Uri.parse(data["link"]));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/* ================= DIRECT LIST ================= */

class DirectListPage extends StatelessWidget {
  final String collection;

  const DirectListPage({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(collection.toUpperCase()),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection(collection).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data["title"]),
                  subtitle: Text(data["description"] ?? ""),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () async {
                    if (data.data().toString().contains("link")) {
                      await launchUrl(Uri.parse(data["link"]));
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/* ================= ADMIN ================= */

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Widget adminCard(
      BuildContext context, String title, IconData icon, String collection) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdminManagePage(collection: collection),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.deepPurple, Colors.purpleAccent],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(width: 20),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        children: [
          adminCard(context, "Upload Notes", Icons.menu_book, "notes"),
          adminCard(context, "Upload Important Questions",
              Icons.question_answer, "imp_questions"),
          adminCard(
              context, "Post Notification", Icons.notifications, "notifications"),
          adminCard(context, "Post Notice", Icons.campaign, "notice"),
        ],
      ),
    );
  }
}



class AdminManagePage extends StatelessWidget {
  final String collection;

  const AdminManagePage({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage ${collection.toUpperCase()}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection(collection)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data = doc.data();

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data["title"] ?? ""),
                  subtitle: Text(data["description"] ?? ""),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      /// EDIT
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditPage(
                                collection: collection,
                                docId: doc.id,
                                data: data,
                              ),
                            ),
                          );
                        },
                      ),

                      /// DELETE
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {

                          await FirebaseFirestore.instance
                              .collection(collection)
                              .doc(doc.id)
                              .delete();

                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
  
  

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
         onPressed: () {
            Navigator.push(
              context,
            MaterialPageRoute(
              builder: (_) => UploadPage(collection: collection),
           ),
         );
       },
      ),
    );
  }
}
class EditPage extends StatefulWidget {

  final String collection;
  final String docId;
  final Map data;

  const EditPage({
    super.key,
    required this.collection,
    required this.docId,
    required this.data,
  });

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final linkController = TextEditingController();

  @override
  void initState() {
    super.initState();

    titleController.text = widget.data["title"] ?? "";
    descriptionController.text = widget.data["description"] ?? "";
    linkController.text = widget.data["link"] ?? "";
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [

            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),

            TextField(
              controller: linkController,
              decoration: const InputDecoration(labelText: "Drive Link"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {

                await FirebaseFirestore.instance
                    .collection(widget.collection)
                    .doc(widget.docId)
                    .update({

                  "title": titleController.text,
                  "description": descriptionController.text,

                  if (linkController.text.isNotEmpty)
                    "link": linkController.text,

                });

                Navigator.pop(context);
              },
              child: const Text("Update"),
            )
          ],
        ),
      ),
    );
  }
}


/* ================= UPLOAD ================= */

class UploadPage extends StatefulWidget {
  final String collection;

  const UploadPage({super.key, required this.collection});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final titleController = TextEditingController();
  final linkController = TextEditingController();
  final descriptionController = TextEditingController();

  String branch = "CSE";
  String semester = "1-1";
  String subject = subjectMap["CSE"]!["1-1"]!.first;

  @override
  Widget build(BuildContext context) {
    final bool needsSubject =
        widget.collection == "notes" || widget.collection == "imp_questions";

    return Scaffold(
      appBar: AppBar(title: const Text("Upload")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            DropdownButtonFormField(
              value: branch,
               decoration: const InputDecoration(labelText: "Branch"),
               items: subjectMap.keys
                 .map((e) => DropdownMenuItem(
                       value: e,
                       child: Text(e),
                      ))
                 .toList(),
               onChanged: (val) {
                 setState(() {

                   branch = val!;

                  semester = subjectMap[branch]!.keys.first;

                  subject = subjectMap[branch]![semester]!.first;

                });
              },
            ),
            TextField(
              controller: linkController,
              decoration:
                  const InputDecoration(labelText: "Google Drive Link"),
            ),
            if (needsSubject) ...[
              DropdownButtonFormField(
                value: semester,
                items: subjectMap[branch]!
                    .keys
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    semester = val!;
                    subject = subjectMap[branch]![semester]!.first;
                  });
                },
              ),
              DropdownButtonFormField(
                value: subject,
                items: subjectMap[branch]![semester]!
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    subject = val!;
                  });
                },
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection(widget.collection)
                      .add({
                    "title": titleController.text,
                    "description": descriptionController.text,
                    "branch": branch,
                    if (linkController.text.isNotEmpty)
                      "link": linkController.text,

                    if (needsSubject)
                      "semester": semester,

                     if (needsSubject)
                       "subject": subject,
                  });

                  Navigator.pop(context);
                },
                child: const Text("Upload"))
          ],
        ),
      ),
    );
  }
}