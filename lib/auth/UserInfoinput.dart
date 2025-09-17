import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:worker_station/home_main/homepage.dart';
import 'package:worker_station/worker%20home/WorkerProfileFormPage.dart';
import 'dart:io';

class UserProfileInputPage extends StatefulWidget {
  @override
  _UserProfileInputPageState createState() => _UserProfileInputPageState();
}

class _UserProfileInputPageState extends State<UserProfileInputPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  XFile? _profileImage;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        _nameController.text = data['name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _locationController.text = data['location'] ?? '';
        _profileImageUrl = data['profile_image'];
        setState(() {});
      }
    }
  }

  Future<void> _submitUserData() async {
    if (_formKey.currentState!.validate()) {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String? profileImageUrl = _profileImageUrl;

        if (_profileImage != null) {
          try {
            final ref = FirebaseStorage.instance.ref().child('profile_images/users/${user.uid}.jpg');
            await ref.putFile(File(_profileImage!.path));
            profileImageUrl = await ref.getDownloadURL();
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('فشل في رفع صورة الملف الشخصي')),
            );
            return;
          }
        }

        try {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'name': _nameController.text,
            'phone': _phoneController.text,
            'location': _locationController.text,
            'email': user.email,
            'profile_image': profileImageUrl,
          }, SetOptions(merge: true));

          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => Homepage()));
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل في حفظ البيانات. حاول مجددًا.')),
          );
        }
      }
    }
  }

  Future<void> _pickProfileImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(0xFF1565C0);

    return Scaffold(
      appBar: AppBar(
        title: Text("Complete Your Profile", style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          color: Color(0xFFE3F2FD),
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: _profileImage != null
                            ? FileImage(File(_profileImage!.path))
                            : (_profileImageUrl != null && _profileImageUrl!.startsWith('http')
                                ? NetworkImage(_profileImageUrl!)
                                : AssetImage('images/default-profile-icon.jpg')) as ImageProvider,
                        backgroundColor: Colors.grey.shade300,
                      ),
                      Positioned(
                        child: CircleAvatar(
                          backgroundColor: primaryColor,
                          child: IconButton(
                            icon: Icon(Icons.camera_alt, color: Colors.white),
                            onPressed: _pickProfileImage,
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  _buildTextField(_nameController, 'Full Name'),
                  _buildTextField(_phoneController, 'Phone Number', keyboard: TextInputType.phone),
                  _buildTextField(_locationController, 'Location'),
                  SizedBox(height: 25),
                  ElevatedButton.icon(
                    onPressed: _submitUserData,
                    icon: Icon(Icons.check_circle),
                    label: Text("Submit as User"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text("OR", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => WorkerProfileFormPage()),
                      );
                    },
                    icon: Icon(Icons.engineering),
                    label: Text("I'm a Worker"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.orange.shade800,
                      side: BorderSide(color: Colors.orange.shade800),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }
}
