import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:worker_station/home_main/comfortpage.dart';

class ServiceBookingPage extends StatefulWidget {
  final String workerId;
  final String workerName;
  final String job;
  final String location;

  ServiceBookingPage({
    required this.workerId,
    required this.workerName,
    required this.job,
    required this.location,
  });

  @override
  _ServiceBookingPageState createState() => _ServiceBookingPageState();
}

class _ServiceBookingPageState extends State<ServiceBookingPage> {
  final TextEditingController _noteController = TextEditingController();
  bool _isSending = false;
  LatLng? _pickedLocation;
  List<XFile> _images = [];

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _images = pickedFiles;
      });
    }
  }

  Future<void> _pickLocation() async {
    setState(() {
      _pickedLocation = LatLng(31.963158, 35.930359);
    });
  }

  Future<void> _prepareAndConfirmRequest() async {
  final currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("You must be logged in.")),
    );
    return;
  }

  final userName = currentUser.displayName ?? '';
  final userPhone = currentUser.phoneNumber ?? 'N/A';
  final estimatedCost = _images.length * 5.0 + 10;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ConfirmationPage(
        workerName: widget.workerName,
        job: widget.job,
        location: widget.location,
        userName: userName,
        phone: userPhone,
        customLocation: _pickedLocation,
        images: _images,
        note: _noteController.text.trim(),
        cost: estimatedCost,
        onConfirm: () async {
          Navigator.pop(context); 
          await _sendConfirmedRequest(currentUser.uid, userName);
        },
      ),
    ),
  );
}

Future<void> _sendConfirmedRequest(String userId, String userName) async {
  setState(() {
    _isSending = true;
  });

  try {
    await FirebaseFirestore.instance.collection('requests').add({
      'userId': userId,
      'workerId': widget.workerId,
      'userName': userName,
      'workerName': widget.workerName,
      'serviceType': widget.job,
      'location': widget.location,
      'note': _noteController.text.trim(),
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
      'customLocation': _pickedLocation != null
          ? {'lat': _pickedLocation!.latitude, 'lng': _pickedLocation!.longitude}
          : null,
      'imageCount': _images.length,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Request sent successfully!')),
    );
    Navigator.pop(context);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Failed to send request: ${e.toString()}')),
    );
  } finally {
    setState(() {
      _isSending = false;
    }
    );
  }
}

  Widget _buildCard(String title, String content, {IconData? icon}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: icon != null ? Icon(icon, color: Colors.blue.shade800) : null,
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(content),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request Service'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Worker: ${widget.workerName}",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            _buildCard("Job", widget.job, icon: Icons.work_outline),
            _buildCard("Worker Location", widget.location, icon: Icons.location_city),
            SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _pickLocation,
              icon: Icon(Icons.location_on_outlined),
              label: Text(_pickedLocation != null ? 'Location Selected' : 'Pick Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickImages,
              icon: Icon(Icons.photo_library_outlined),
              label: Text("Upload Images"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            if (_images.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _images
                      .map((img) => ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(img.path),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ))
                      .toList(),
                ),
              ),
            SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Add Note',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: _isSending ? null : _prepareAndConfirmRequest,
                icon: Icon(Icons.send),
                label: Text(_isSending ? 'Sending...' : 'Send Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
