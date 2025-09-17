import 'package:flutter/material.dart';
import 'package:worker_station/home_main/Workerliste.dart'; 

class AllCategoriesPage extends StatelessWidget {
  final List<Map<String, String>> categories = [
    {'image': 'images/clean.jpg', 'label': 'Cleaning'},
    {'image': 'images/paint.jpg', 'label': 'Painting'},
    {'image': 'images/bumper.jpg', 'label': 'Plumber'},
    {'image': 'images/Garden.jpg', 'label': 'Gardener'},
    {'image': 'images/helth.jpeg', 'label': 'Health Care'},
    {'image': 'images/tech.jpg', 'label': 'Private Teacher'},
    {'image': 'images/elect.jpeg', 'label': 'Electrician'},
    {'image': 'images/const.jpeg', 'label': 'Builder'},
    {'image': 'images/massage.png', 'label': 'Massage'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Text("Categories", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            Spacer(),
            IconButton(
              icon: Icon(Icons.notifications, color: Colors.black),
              onPressed: () {},
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final label = categories[index]['label']!;
            final image = categories[index]['image']!;
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectClientPage(category: label.toLowerCase()),
                  ),
                );
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.image_not_supported, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black.withOpacity(0.4),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
