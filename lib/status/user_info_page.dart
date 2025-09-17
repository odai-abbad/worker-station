import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:worker_station/status/fialds.dart';

class UserInfoPage extends StatefulWidget {
  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  bool isEditing = false;
  final _formKey = GlobalKey<FormState>();

  String name = "";
  String email = "";
  String phone = "";
  String address = "";
  String jobField = "";
  String? profileImage;

  bool isLoading = true;
  File? _newProfileImage;

  final Color primaryColor = Colors.blue.shade900;
  final Color primaryLightColor = Colors.blue.shade800;
  final Color cardBackgroundColor = Color(0xFFF0F4FF); // لون خلفية البطاقات

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

Future<void> _fetchUserData() async {
  User? user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (userDoc.exists) {
      final data = userDoc.data() as Map<String, dynamic>;

      setState(() {
        name = data['name'] ?? '';
        email = data['email'] ?? user.email ?? '';
        phone = data['phone'] ?? '';
        address = data['location'] ?? '';
        jobField = data['job'] ?? '';
        profileImage = data['profile_image'];
        isLoading = false;
      });
    } else {
      // وثيقة المستخدم مش موجودة، املأ القيم من Firebase Auth
      setState(() {
        name = '';
        email = user.email ?? '';
        phone = '';
        address = '';
        jobField = '';
        profileImage = null;
        isLoading = false;
      });
    }
  }
}

  Future<void> _pickProfileImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _newProfileImage = File(picked.path);
      });
    }
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      try {
        User? user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'name': name,
            'email': email,
            'phone': phone,
            'location': address,
            'job': jobField,
            'profile_image': _newProfileImage?.path ?? profileImage,
          }, SetOptions(merge: true));

          setState(() {
            isEditing = false;
            if (_newProfileImage != null) {
              profileImage = _newProfileImage!.path;
            }
            _newProfileImage = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Information saved successfully"),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              backgroundColor: primaryColor,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Profile Information",
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit_outlined),
            onPressed: () => setState(() => isEditing = !isEditing),
            tooltip: isEditing ? 'Cancel' : 'Edit',
            color: primaryColor,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Picture Section
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryColor.withOpacity(0.3),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              )
                            ],
                          ),
                          child: ClipOval(
                            child: _newProfileImage != null
                                ? Image.file(_newProfileImage!, fit: BoxFit.cover)
                                : profileImage != null
                                    ? Image.file(File(profileImage!), fit: BoxFit.cover)
                                    : Image.asset(
                                        "images/default-profile-icon.jpg",
                                        fit: BoxFit.cover,
                                      ),
                          ),
                        ),
                        if (isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickProfileImage,
                              child: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 30),

                    _buildInfoCard(
                      icon: Icons.person_outline,
                      title: "Full Name",
                      value: name,
                      isEditing: isEditing,
                      onChanged: (val) => name = val,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Please enter name" : null,
                    ),

                    SizedBox(height: 16),

                    _buildInfoCard(
                      icon: Icons.email_outlined,
                      title: "Email",
                      value: email,
                      isEditing: isEditing,
                      onChanged: (val) => email = val,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Please enter email" : null,
                    ),

                    SizedBox(height: 16),

                    _buildInfoCard(
                      icon: Icons.phone_android_outlined,
                      title: "Phone Number",
                      value: phone,
                      isEditing: isEditing,
                      onChanged: (val) => phone = val,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Please enter phone" : null,
                    ),

                    SizedBox(height: 16),

                    _buildInfoCard(
                      icon: Icons.location_on_outlined,
                      title: "Address",
                      value: address,
                      isEditing: isEditing,
                      onChanged: (val) => address = val,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Please enter address" : null,
                    ),

                    SizedBox(height: 16),


                    if (isEditing) ...[
                      SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            shadowColor: primaryColor.withOpacity(0.4),
                          ),
                          child: Text(
                            "SAVE CHANGES",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required bool isEditing,
    required Function(String) onChanged,
    required String? Function(String?) validator,
  }) {
    return Card(
      color: cardBackgroundColor,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            isEditing
                ? TextFormField(
                    initialValue: value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: primaryColor),
                      ),
                    ),
                    validator: validator,
                    onChanged: onChanged,
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}