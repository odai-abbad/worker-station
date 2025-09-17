import 'package:flutter/material.dart';
import 'package:worker_station/auth/login.dart';
import 'package:worker_station/worker%20home/NewRequestsPage.dart';
import 'package:worker_station/worker%20home/worke%20eting.dart';
import 'package:worker_station/worker%20home/worker%20Wallet.dart';
import 'package:worker_station/worker%20home/worker%20schedule.dart';

class WorkerHomePage extends StatefulWidget {
  @override
  _WorkerHomePageState createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends State<WorkerHomePage> {
  int completedJobs = 0;
  int pendingJobs = 0;
  double rating = 4.5;

  String name = "Worker";
  String email = "worker@example.com";
  String? photo; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text('Worker Station',
            style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: Colors.blue.shade900),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: photo != null
                        ? NetworkImage(photo!)
                        : AssetImage("images/logo.png") as ImageProvider,
                  ),
                  SizedBox(height: 10),
                  Text(name,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(email, style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            _drawerItem(
              context,
              Icons.assignment,
              'My Requests',
              WorkerRequestsPage(),
              onTapExtra: () {
                setState(() {
                  pendingJobs++;
                });
              },
            ),
            _drawerItem(context, Icons.calendar_today, 'My Schedule', WorkerSchedulePage()),
            _drawerItem(context, Icons.wallet, 'Wallet', WorkerWalletPage()),
            _drawerItem(context, Icons.settings, 'Settings', WorkerSettingsPage()),
            _drawerItem(context, Icons.exit_to_app_rounded, 'Log out', login()),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('Welcome back!',
                style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's Tip",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Text("Stay responsive to job requests to build trust and ratings."),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text("Quick Overview",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900)),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoBox(Icons.assignment_turned_in, "$completedJobs", "Completed"),
                _infoBox(Icons.pending_actions, "$pendingJobs", "Pending"),
                _infoBox(Icons.star, "$rating", "Rating"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, Widget page,
      {VoidCallback? onTapExtra}) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade700),
      title: Text(title),
      onTap: () {
        if (onTapExtra != null) onTapExtra();
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }

  Widget _infoBox(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5)],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue.shade800),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}