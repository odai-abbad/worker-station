import 'package:flutter/material.dart';

class WorkerOrdersPage extends StatelessWidget {
  const WorkerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> orders = [
      {
        'service': 'Plumbing',
        'description': 'Fix leaking pipe in kitchen.',
        'status': 'Pending'
      },
      {
        'service': 'Painting',
        'description': 'Paint two bedroom walls.',
        'status': 'Accepted'
      },
      {
        'service': 'Cleaning',
        'description': 'Deep clean apartment.',
        'status': 'Completed'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.blue.shade900,
      ),
      body: ListView.builder(
        itemCount: orders.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(Icons.build_circle, color: Colors.blue.shade700),
              title: Text(order['service']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(order['description']!),
              trailing: Chip(
                label: Text(order['status']!),
                backgroundColor: _getStatusColor(order['status']!),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange.shade200;
      case 'Accepted':
        return Colors.green.shade200;
      case 'Completed':
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade300;
    }
  }
}
