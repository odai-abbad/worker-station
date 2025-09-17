import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmergencyBookingPage extends StatefulWidget {
  @override
  _EmergencyBookingPageState createState() => _EmergencyBookingPageState();
}

class _EmergencyBookingPageState extends State<EmergencyBookingPage> {
  final _descriptionController = TextEditingController();
  String? selectedCategory;
  File? _imageFile;
  bool _loading = false;

  final List<String> _categories = [
    'Cleaning',
    'Painting',
    'Plumber',
    'Gardener',
    'Electrician',
    'Health Care',
    'Massage',
    'Private Teacher',
    'Construction',
  ];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _submitEmergencyRequest() async {
    if (_descriptionController.text.isEmpty || selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _loading = true);

    String? imageUrl;
    if (_imageFile != null) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('emergency_images/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(_imageFile!);
      imageUrl = await ref.getDownloadURL();
    }

    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('emergency_requests').add({
      'description': _descriptionController.text,
      'category': selectedCategory,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': user?.uid,
      'userEmail': user?.email ?? '',
      'imageUrl': imageUrl,
    });

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Emergency request sent successfully!')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Urgent Help'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Describe your emergency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'What is the issue?',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: InputDecoration(
                labelText: "Select Category",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: _categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: (val) => setState(() => selectedCategory = val),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.upload),
              label: Text('Upload Image (Optional)'),
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            if (_imageFile != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Image.file(_imageFile!, height: 180),
              ),
            SizedBox(height: 20),
            _loading
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _submitEmergencyRequest,
                    icon: Icon(Icons.send),
                    label: Text('Send Request'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  SizedBox(height: 265),
                    ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(" Impotant Note"),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Worker Station',
                applicationIcon: Icon(Icons.build),
                children: [
                  Text("This service is considered urgent and emergency , resulting additional Fee")
                ],
              );
            },
            )
          ],
        ),
      ),
    );
  }
}
