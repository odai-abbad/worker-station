import 'package:flutter/material.dart';

class WorkerSchedulePage extends StatefulWidget {
  @override
  _WorkerSchedulePageState createState() => _WorkerSchedulePageState();
}

class _WorkerSchedulePageState extends State<WorkerSchedulePage> {
  List<Map<String, String>> scheduleItems = [];

  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _taskController = TextEditingController();

  void _showAddScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Schedule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _timeController,
                decoration: InputDecoration(labelText: 'Time (e.g., 10:00 AM)'),
              ),
              TextField(
                controller: _taskController,
                decoration: InputDecoration(labelText: 'Task description'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _timeController.clear();
                _taskController.clear();
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_timeController.text.isNotEmpty && _taskController.text.isNotEmpty) {
                  setState(() {
                    scheduleItems.add({
                      'time': _timeController.text,
                      'task': _taskController.text,
                    });
                  });
                  _timeController.clear();
                  _taskController.clear();
                  Navigator.of(context).pop();
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.blue.shade900),
        title: Text('My Schedule',
            style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: Colors.blue.shade900),
            onPressed: _showAddScheduleDialog,
          ),
        ],
      ),
      body: scheduleItems.isEmpty
          ? Center(child: Text("No schedule yet. Click + to add."))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: scheduleItems.length,
              itemBuilder: (context, index) {
                final item = scheduleItems[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    leading: Icon(Icons.schedule, color: Colors.blue.shade700),
                    title: Text(item['task']!, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item['time']!),
                    trailing: Icon(Icons.edit_calendar_outlined),
                    onLongPress: () {
                      
                      setState(() {
                        scheduleItems.removeAt(index);
                      });
                    },
                  ),
                );
              },
          ),
);
  }
}