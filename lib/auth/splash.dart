import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:worker_station/auth/startup.dart';
import 'package:worker_station/home_main/homepage.dart';
import 'package:worker_station/worker home/WorkerHomePage .dart';
class SplashDecider extends StatefulWidget {
  @override
  _SplashDeciderState createState() => _SplashDeciderState();
}

class _SplashDeciderState extends State<SplashDecider> {
  @override
  void initState() {
    super.initState();
    _navigateBasedOnUserType();
  }

  Future<void> _navigateBasedOnUserType() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final isWorker = doc.data()?['is_worker'] ?? false;
        if (isWorker) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => WorkerHomePage()));
        } else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Homepage()));
        }
      } else {
      
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => startup()));
      }
    } else {
     
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => startup()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
