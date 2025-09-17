import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:worker_station/worker%20home/WorkerHomePage%20.dart';
import 'dart:io';

class WorkerProfileFormPage extends StatefulWidget {
  @override
  _WorkerProfileFormPageState createState() => _WorkerProfileFormPageState();
}

class _WorkerProfileFormPageState extends State<WorkerProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _availabilityDay;
  String? _availabilityTime;
  String? _selectedJob;

  String? _userName;
  String? _userEmail;
  String? _userPhone;
  String? _profileImageUrl;

  List<XFile> _workImages = [];
  final picker = ImagePicker();

  final List<String> _jobOptions = [
    'Cleaning',
    'Painting',
    'Plumber',
    'Gardener',
    'Health Care',
    'Private Teacher',
    'Electrician',
    'Builder',
    'Massage'
  ];

  final List<String> _availabilityDays = [
    'Weekdays',
    'Weekends',
    'Monday-Friday',
    'Saturday-Sunday'
  ];

  final List<String> _availabilityTimes = [
    'Morning (8AM - 12PM)',
    'Afternoon (12PM - 4PM)',
    'Evening (4PM - 8PM)',
    'Full Day'
  ];

  final List<String> _skillSuggestions = [
    'Plumbing', 'Wiring', 'Cleaning', 'Gardening',
    'Tutoring', 'Cooking', 'Painting', 'Massage'
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _userName = data['name'] ?? '';
          _userEmail = data['email'] ?? '';
          _userPhone = data['phone'] ?? '';
          _profileImageUrl = data['profile_image'];
        });
      }
    }
  }

  Future<void> _pickWorkImages() async {
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        _workImages = picked;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        List<String> workImageUrls = [];

        for (int i = 0; i < _workImages.length; i++) {
          final ref = FirebaseStorage.instance
              .ref()
              .child('worker_portfolio/${user.uid}/work_$i.jpg');
          await ref.putFile(File(_workImages[i].path));
          final url = await ref.getDownloadURL();
          workImageUrls.add(url);
        }

        await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
          'name': _userName,
          'email': _userEmail,
          'phone': _userPhone,
          'experience': _experienceController.text,
          'availability_day': _availabilityDay,
          'availability_time': _availabilityTime,
          'skills': _skillsController.text,
          'description': _descriptionController.text,
          'work_images': workImageUrls,
          'job': _selectedJob?.toLowerCase(),
          'profile_image': _profileImageUrl,
        }, SetOptions(merge: true));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Worker profile completed!')),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WorkerHomePage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(0xFF1565C0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text('Complete Worker Profile', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Color(0xFFE3F2FD),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage: _profileImageUrl != null
                            ? NetworkImage(_profileImageUrl!)
                            : AssetImage('images/default-profile-icon.jpg') as ImageProvider,
                        backgroundColor: Colors.grey.shade300,
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_userName ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(_userEmail ?? '', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                          Text(_userPhone ?? '', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  Text('Professional Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: _selectedJob,
                    decoration: InputDecoration(
                      labelText: 'Select Job Category',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _jobOptions.map((job) => DropdownMenuItem(value: job, child: Text(job))).toList(),
                    onChanged: (val) => setState(() => _selectedJob = val),
                    validator: (val) => val == null ? 'Please select a job category' : null,
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _experienceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Years of Experience',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Enter years of experience' : null,
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _skillsController,
                    decoration: InputDecoration(
                      labelText: 'Key Skills (comma separated)',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Enter key skills' : null,
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _availabilityDay,
                    decoration: InputDecoration(
                      labelText: 'Availability Days',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _availabilityDays.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
                    onChanged: (val) => setState(() => _availabilityDay = val),
                    validator: (val) => val == null ? 'Please select availability days' : null,
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _availabilityTime,
                    decoration: InputDecoration(
                      labelText: 'Availability Time',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _availabilityTimes.map((time) => DropdownMenuItem(value: time, child: Text(time))).toList(),
                    onChanged: (val) => setState(() => _availabilityTime = val),
                    validator: (val) => val == null ? 'Please select availability time' : null,
                  ),
                  SizedBox(height: 16),
                  _buildTextField(_descriptionController, 'About Yourself', maxLines: 4),
                  SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _pickWorkImages,
                    icon: Icon(Icons.photo_library_outlined),
                    label: Text("Upload Work Images"),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                  if (_workImages.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: _workImages.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) => ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_workImages[index].path),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 20),
                  FilledButton(
                    onPressed: _saveProfile,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Finish & Go to Dashboard'),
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