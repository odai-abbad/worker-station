import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/auth/startup.dart';
import 'package:worker_station/home_main/homepage.dart';
import 'package:worker_station/worker%20home/WorkerHomePage%20.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Worker Station',
      debugShowCheckedModeBanner: false,
      home: FirebaseAuth.instance.currentUser == null
    ? startup()
    : FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Homepage(); // fallback if user not found
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final isWorker = userData['is_worker'] == true;

          return isWorker ? WorkerHomePage() : Homepage();
        },
      ),
    );
  }
}

