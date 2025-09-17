import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/home_main/boking%20bage.dart';

class Worker {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String job;
  final String? imageUrl;

  Worker({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.job,
    this.imageUrl,
  });

  factory Worker.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Worker(
      id: doc.id,
      name: data['name'] ?? 'Unknown',
      location: data['location'] ?? 'Not specified',
      rating: (data['rating'] ?? 0).toDouble(),
      job: (data['job'] ?? '').toLowerCase(),
      imageUrl: data['imageUrl'],
    );
  }
}

class SelectClientPage extends StatelessWidget {
  final String category;

  SelectClientPage({required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Workers for $category")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('workers')
                  .where('job', isEqualTo: category.toLowerCase())
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                  return Center(child: Text("No workers found"));

                final workers = snapshot.data!.docs
                    .map((doc) => Worker.fromDocument(doc))
                    .toList();

                return ListView.builder(
                  itemCount: workers.length,
                  itemBuilder: (context, index) {
                    final worker = workers[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: worker.imageUrl != null
                              ? NetworkImage(worker.imageUrl!)
                              : null,
                          child: worker.imageUrl == null
                              ? Icon(Icons.person)
                              : null,
                        ),
                        title: Text(worker.name),
                        subtitle: Text(worker.location),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            5,
                            (i) => Icon(Icons.star,
                                color: i < worker.rating
                                    ? Colors.amber
                                    : Colors.grey,
                                size: 16),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ServiceBookingPage(
                                workerId: worker.id,
                                workerName: worker.name,
                                job: worker.job,
                                location: worker.location,
                              ),
                            ),
                          );
                        },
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
