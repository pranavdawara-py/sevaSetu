import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'ngodetailscreen.dart';
import 'activity_history_screen.dart';
import '../utils/location_service.dart';
import '../utils/distance_utils.dart';

class NgoListController {
  String currentUsername = "";
  String? currentUserId;
  String currentUserType = "Viewer";
  Position? userPosition;
  
  List<String> selectedCategories = ['All'];
  final List<String> categories = ['All',
    'Health',
    'Education',
    'Food',
    'Shelter',
    'Environment',
    'differently-abled',
    'elderly Care',
    'Crisis',
    'emergency relief',
    'community development'
  ];

  String get currentUserRole {
    if (currentUsername == "Guest") {
      return "Viewer";
    }
    return currentUserType;
  }

  Future<void> fetchLocation() async {
    userPosition = await LocationService.getCurrentLocation();
  }

  Stream<List<Map<String, dynamic>>> getNgosStream() {
    return FirebaseFirestore.instance.collection('ngos').snapshots().map((snapshot) {
      var ngos = snapshot.docs.map((doc) {
        final data = doc.data();
        final ngoLocation = data['location'];
        double dist = DistanceUtils.calculateDistance(userPosition, ngoLocation);

        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unknown NGO',
          'services': data['services'] ?? [],
          'distanceValue': dist,
          'distance': dist >= 0 ? "$dist km away" : "Location unavailable",
          'aim': data['aim'] ?? '',
          'description': data['description'] ?? '',
          'establishedYear': data['establishmentYear'] ?? 0,
          'email': data['email'] ?? '',
          'mobileno': data['mobileno']?.toString() ?? '',
          'address': data['address'] ?? '',
          'location': ngoLocation,
        };
      }).toList();

      // Sort NGOs: Nearest first
      ngos.sort((a, b) {
        double d1 = a['distanceValue'] as double;
        double d2 = b['distanceValue'] as double;
        
        // Push unavailable locations to bottom
        if (d1 < 0) return 1;
        if (d2 < 0) return -1;
        
        return d1.compareTo(d2);
      });

      return ngos;
    });
  }

  List<Map<String, dynamic>> getFilteredNgos(List<Map<String, dynamic>> allNgos, String query) {
    return allNgos.where((ngo) {
      final matchesSearch = ngo['name']!.toLowerCase().contains(query.toLowerCase());
      if (selectedCategories.contains('All')) return matchesSearch;

      List<dynamic> ngoServices = ngo['services'] is List ? ngo['services'] : [];
      
      bool matchesAllSelected = selectedCategories.every((cat) => 
        ngoServices.any((s) => s.toString().toLowerCase() == cat.toLowerCase())
      );

      return matchesAllSelected && matchesSearch;
    }).toList();
  }

  void updateCategory(String category, Function refreshUI) {
    if (category == 'All') {
      selectedCategories = ['All'];
    } else {
      selectedCategories.remove('All');
      if (selectedCategories.contains(category)) {
        selectedCategories.remove(category);
        if (selectedCategories.isEmpty) selectedCategories = ['All'];
      } else {
        selectedCategories.add(category);
      }
    }
    refreshUI();
  }

  void navigateToDetails(BuildContext context, Map<String, dynamic> ngo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NgoDetailScreen(
          ngoId: ngo['id'],
          ngoName: ngo['name']!,
          category: (ngo['services'] is List && (ngo['services'] as List).isNotEmpty) 
              ? (ngo['services'] as List).join(", ") 
              : "General",
          userRole: currentUserRole,
          aim: ngo['aim'],
          description: ngo['description'],
          establishedYear: ngo['establishedYear'],
          email: ngo['email'],
          mobileno: ngo['mobileno'],
          address: ngo['address'],
          location: ngo['location'],
          distance: ngo['distance'],
        ),
      ),
    );
  }

  void showProfilePopup(BuildContext context) {
    if (currentUsername == "Guest") {
      Navigator.pushNamed(context, '/login');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("User Profile"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(currentUsername, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Role: ${currentUserType.toUpperCase()}"),
              leading: const CircleAvatar(child: Icon(Icons.person)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Colors.green),
              title: const Text("My Applications"),
              onTap: () {
                Navigator.pop(context);
                if (currentUserId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ActivityHistoryScreen(userId: currentUserId!),
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
