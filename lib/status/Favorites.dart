import 'package:flutter/material.dart';

class FavoritesPage extends StatelessWidget {
  final List<Map<String, String>> favoriteAccounts = [
    {
      'name': 'John Doe',
      'image': 'https://via.placeholder.com/150',
      'category': 'Plumber'
    },
    {
      'name': 'Sarah Ali',
      'image': 'https://via.placeholder.com/150',
      'category': 'Babysitter'
    },
  ];

  final List<Map<String, String>> favoriteServices = [
    {
      'title': 'Fix Kitchen Sink',
      'image': 'assets/sink.jpg',
      'price': '\$50'
    },
    {
      'title': 'Paint Living Room',
      'image': 'assets/paint.jpg',
      'price': '\$80'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Favorites'),
        backgroundColor: Colors.blue.shade900,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Favorite Accounts",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900)),
            SizedBox(height: 10),
            Column(
              children: favoriteAccounts.map((account) {
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(account['image']!),
                      radius: 25,
                    ),
                    title: Text(account['name']!,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(account['category']!),
                    onTap: () {
                      // Navigate to account profile
                    },
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            Text("Favorite Services",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900)),
            SizedBox(height: 10),
            Column(
              children: favoriteServices.map((service) {
                return InkWell(
                  onTap: () {
                    // Navigate to service detail
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(service['image']!,
                            width: 50, height: 50, fit: BoxFit.cover),
                      ),
                      title: Text(service['title']!,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(service['price']!),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
