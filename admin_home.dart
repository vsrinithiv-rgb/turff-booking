import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';

class AddTurfScreen extends StatefulWidget {
  @override
  _AddTurfScreenState createState() => _AddTurfScreenState();
}

class _AddTurfScreenState extends State<AddTurfScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  String selectedCategory = "Cricket";
  bool isAvailable = true;
  bool isLoading = false;
  File? _image;

  final picker = ImagePicker();
  final List<String> categories = [
    "Cricket", "Football", "Badminton", "Tennis", "Basketball", "Hockey", "Others"
  ];

  // Pick Image
  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Upload Turf
  Future<void> addTurf() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    var request = http.MultipartRequest('POST', Uri.parse(addTurfUrl));
    request.headers["Authorization"] = "Bearer $token";

    request.fields["name"] = nameController.text;
    request.fields["description"] = descriptionController.text;
    request.fields["price_per_hour"] = priceController.text;
    request.fields["location"] = locationController.text;
    request.fields["category"] = selectedCategory;
    request.fields["is_available"] = isAvailable.toString();

    // Attach image if selected
    if (_image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    }

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();

    setState(() {
      isLoading = false;
    });

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Turf added successfully!"),
      ));
    } else {
      print("Response Code: ${response.statusCode}");
      print("Response Body: $responseBody");

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error: Failed to add turf"),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Turf")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: _image == null
                      ? Center(child: Text("Tap to select image"))
                      : Image.file(_image!, fit: BoxFit.cover),
                ),
              ),
              SizedBox(height: 10),
              buildTextField("Turf Name", nameController),
              buildTextField("Description", descriptionController, maxLines: 3),
              buildTextField("Price per Hour", priceController, isNumber: true),
              buildTextField("Location", locationController),
              DropdownButtonFormField(
                value: selectedCategory,
                items: categories.map((String category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value.toString();
                  });
                },
                decoration: InputDecoration(labelText: "Category"),
              ),
              SwitchListTile(
                title: Text("Available"),
                value: isAvailable,
                onChanged: (value) {
                  setState(() {
                    isAvailable = value;
                  });
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : addTurf,
                child: isLoading
                    ? CircularProgressIndicator()
                    : Text("Add Turf"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to create a text field
  Widget buildTextField(String label, TextEditingController controller,
      {bool isNumber = false, int maxLines = 1}) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        validator: (value) => value!.isEmpty ? "Enter $label" : null,
      ),
    );
  }
}
