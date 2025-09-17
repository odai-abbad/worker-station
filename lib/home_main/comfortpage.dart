import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ConfirmationPage extends StatelessWidget {
  final String workerName;
  final String job;
  final String location;
  final String userName;
  final String phone;
  final LatLng? customLocation;
  final List<XFile> images;
  final String note;
  final double cost;
  final VoidCallback onConfirm;

  const ConfirmationPage({
    required this.workerName,
    required this.job,
    required this.location,
    required this.userName,
    required this.phone,
    required this.customLocation,
    required this.images,
    required this.note,
    required this.cost,
    required this.onConfirm,
    super.key,
  });

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: ",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Confirm Request")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                Center(
                  child: Text(
                    "Worker Station",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(),
                _buildRow("Worker Name", workerName),
                _buildRow("Job", job),
                _buildRow("User Name", userName),
                _buildRow("Phone Number", phone),
                _buildRow("Service Location", location),
                if (customLocation != null)
                  _buildRow("Custom Location",
                      "${customLocation!.latitude}, ${customLocation!.longitude}"),
                _buildRow("Note", note.isNotEmpty ? note : "None"),
                _buildRow("Uploaded Images", images.length.toString()),
                const SizedBox(height: 12),
                Text(
                  "Attached Images:",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (images.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: images
                        .map((img) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(img.path),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ))
                        .toList(),
                  )
                else
                  const Text("No images uploaded."),
                const SizedBox(height: 20),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Estimated Cost:",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("JD ${cost.toStringAsFixed(2)}",
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "⚠ This is an initial estimated cost and may increase based on the job.",
                  style: TextStyle(color: Colors.orange.shade700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  "⚠ The cost will be deducted from your wallet balance.",
                  style: TextStyle(color: Colors.orange.shade700, fontSize: 13),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: const Text("Confirm & Send Request"),
                  onPressed: ()async {
  try {
    final requestDoc = FirebaseFirestore.instance.collection('requests').doc();

    List<String> imageUrls = [];

    // رفع الصور إلى Firebase Storage
    for (int i = 0; i < images.length; i++) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('requests/${requestDoc.id}/image_$i.jpg');

      await ref.putFile(File(images[i].path));
      String url = await ref.getDownloadURL();
      imageUrls.add(url);
    }

    await requestDoc.set({
      'id': requestDoc.id,
      'workerName': workerName,
      'workerId': 'PUT_WORKER_ID_HERE', 
      'job': job,
      'userName': userName,
      'userPhone': phone,
      'locationText': location,
      'customLat': customLocation?.latitude,
      'customLng': customLocation?.longitude,
      'note': note,
      'imageUrls': imageUrls,
      'cost': cost,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'pending', 
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request sent successfully!')),
    );

    Navigator.pop(context); 
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to send request: $e')),
    );
  }
},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}