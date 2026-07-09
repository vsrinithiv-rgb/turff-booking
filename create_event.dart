import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';
import 'package:turf_booking1/screens/turf_details1.dart';

class AllTurfScreen extends StatefulWidget {
  @override
  _AllTurfScreenState createState() => _AllTurfScreenState();
}

class _AllTurfScreenState extends State<AllTurfScreen> {
  late Future<List<Map<String, dynamic>>> turfFuture;
  @override
  void initState() {
    super.initState();
    turfFuture = fetchTurfs();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("All Turf")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: turfFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No turfs available"));
          }

          List<Map<String, dynamic>> turfs = snapshot.data!;

          return ListView.builder(
            itemCount: turfs.length,
            itemBuilder: (context, index) {
              var turf = turfs[index];

              return Card(
                margin: EdgeInsets.all(10),
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  contentPadding: EdgeInsets.all(8.0),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: turf["image"] != null && turf["image"].isNotEmpty
                        ? Image.network(
                            "$apiBaseUrl/media/${turf["image"]}",
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(Icons.image_not_supported, size: 80),
                          )
                        : Icon(Icons.image, size: 100, color: Colors.grey),
                  ),
                  title: Text(turf["name"],
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Location: ${turf["location"]}"),
                  trailing: Text("₹${turf["price_per_hour"]}/hour",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    print("$apiBaseUrl/media/${turf["image"]}");
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                TurfDetailsScreen(trufId: turf["id"])));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Future<List<Map<String, dynamic>>> fetchTurfs() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString("access_token");
  String role = prefs.getString("role")!;

  final response = await http.get(
    Uri.parse(turfListUrl),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    var responseData = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(responseData["turfs"]);
  } else {
    throw Exception("Failed to load turfs: ${response.body}");
  }
}
