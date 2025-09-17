import 'package:flutter/material.dart';

class WorkerRequestsPage extends StatefulWidget {
  @override
  _WorkerRequestsPageState createState() => _WorkerRequestsPageState();
}

class _WorkerRequestsPageState extends State<WorkerRequestsPage> {
  final String? workerId = "mockWorker123";

  List<Map<String, dynamic>> mockRequests = [
    {
      'userName': 'Ali Ahmad',
      'serviceType': 'Plumbing',
      'location': 'Amman, Jordan',
      'note': 'Fix leaking sink in kitchen.',
      'status': 'pending',
      'timestamp': DateTime.now(),
    },
  ];

  void _showRequestDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Requests From ${mockRequests[index]['userName']}'),
          content: Text('Do you want to approve'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  mockRequests[index]['status'] = 'confirmed';
                });
                Navigator.of(context).pop();
              },
              child: Text('confirem', style: TextStyle(color: Colors.green)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  mockRequests[index]['status'] = 'rejected';
                });
                Navigator.of(context).pop();
              },
              child: Text('reject', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Job Requests"),
        backgroundColor: Colors.blue.shade800,
      ),
      body: workerId == null
          ? Center(child: Text("Not logged in"))
          : ListView.builder(
              itemCount: mockRequests.length,
              itemBuilder: (context, index) {
                final data = mockRequests[index];

                return GestureDetector(
                  onTap: () => _showRequestDialog(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Request from: ${data['userName']}",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                            SizedBox(height: 12),
                            _buildInfoCard("Service Type", data['serviceType'], Icons.miscellaneous_services),
                            _buildInfoCard("Location", data['location'], Icons.location_on),
                            _buildInfoCard("Note", data['note'], Icons.notes),
                            _buildInfoCard("Status", data['status'], Icons.info_outline),
                            _buildInfoCard(
                              "Requested At",
                              data['timestamp'].toString().substring(0, 16),
                              Icons.access_time,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.grey[100],
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(content.isNotEmpty ? content : 'N/A'),
      ),
    );
  }
}