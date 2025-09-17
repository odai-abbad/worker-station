import 'package:flutter/material.dart';

class JobFieldSelectionPage extends StatelessWidget {
  final String selectedField;

  JobFieldSelectionPage({required this.selectedField});

  final List<String> jobFields = [
    "Plumbing",
    "Electrician",
    "Cleaning",
    "Babysitting",
    "Painting",
    "Carpentry",
    "Gardening",
    "IT Support",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Select Job Field")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: jobFields.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, 
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) {
            final field = jobFields[index];
            final isSelected = field == selectedField;

            return GestureDetector(
              onTap: () {
                Navigator.pop(context, field);
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: isSelected
                      ? BorderSide(color: Colors.blue, width: 2)
                      : BorderSide.none,
                ),
                color: isSelected ? Colors.blue.shade50 : Colors.white,
                child: Center(
                  child: Text(
                    field,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.blue.shade700 : Colors.black87,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
