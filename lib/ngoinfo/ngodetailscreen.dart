import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'application.dart';
import '../utils/distance_utils.dart';

class NgoDetailScreen extends StatelessWidget {
  final String ngoId;
  final String ngoName;
  final String category;
  final String userRole;
  final String aim;
  final String description;
  final int establishedYear;
  final String email;
  final String mobileno;
  final String address;
  final Map<String, dynamic>? volunteerAvailability;
  final Map<String, dynamic>? employeeWorkingHours;
  final dynamic location;
  final String? distance;

  const NgoDetailScreen({
    super.key,
    required this.ngoId,
    required this.ngoName,
    required this.category,
    required this.userRole,
    this.aim = "",
    this.description = "",
    this.establishedYear = 0,
    this.email = "",
    this.mobileno = "",
    this.address = "",
    this.volunteerAvailability,
    this.employeeWorkingHours,
    this.location,
    this.distance,
  });

  @override
  Widget build(BuildContext context) {
    final int yearsActive = establishedYear > 0 ? (DateTime.now().year - establishedYear) : 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: Colors.green,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(ngoName, style: const TextStyle(fontSize: 18)),
              centerTitle: true,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          ngoName,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (location != null && location is GeoPoint)
                        IconButton(
                          icon: const Icon(Icons.directions_rounded, color: Colors.green, size: 30),
                          onPressed: () => DistanceUtils.navigateToNgo(location as GeoPoint),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(category, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                      if (distance != null) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text("•", style: TextStyle(color: Colors.grey)),
                        ),
                        Text(distance!, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                  if (yearsActive > 0) ...[
                    const SizedBox(height: 4),
                    Text("Serving for $yearsActive years", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ],
                  const Divider(height: 40),
                  
                  if (aim.isNotEmpty) ...[
                    const Text("Our Aim", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(aim, style: TextStyle(color: Colors.grey[700], height: 1.5)),
                    const SizedBox(height: 20),
                  ],

                  if (description.isNotEmpty) ...[
                    const Text("About Us", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(description, style: TextStyle(color: Colors.grey[700], height: 1.5)),
                    const SizedBox(height: 20),
                  ],

                  if (email.isNotEmpty || mobileno.isNotEmpty || address.isNotEmpty) ...[
                    const Text("Contact Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    if (email.isNotEmpty) _buildContactRow(Icons.email, email),
                    if (mobileno.isNotEmpty) _buildContactRow(Icons.phone, mobileno),
                    if (address.isNotEmpty) _buildContactRow(Icons.location_on, address),
                    const SizedBox(height: 20),
                  ],

                  const SizedBox(height: 20),
                  _buildActionButtonSection(context),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: Colors.grey[800]))),
        ],
      ),
    );
  }

  Widget _buildActionButtonSection(BuildContext context) {
    if (userRole == 'Viewer') return Container();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (userRole == 'contributor')
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () => showApplicationSheet(
                context, 
                ngoId, 
                ngoName, 
                isNeedful: false,
                volunteerAvailability: volunteerAvailability,
                employeeWorkingHours: employeeWorkingHours,
              ),
              icon: const Icon(Icons.group_add_rounded),
              label: const Text("Join Our Mission", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
        
        if (userRole == 'contributor') const SizedBox(height: 12),

        if (userRole == 'seeker')
          TextButton(
            onPressed: () => showApplicationSheet(
              context, 
              ngoId, 
              ngoName, 
              isNeedful: true,
              volunteerAvailability: volunteerAvailability,
              employeeWorkingHours: employeeWorkingHours,
            ),
            child: const Text(
              "I'm seeking support from this NGO",
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
            ),
          ),
      ],
    );
  }
}
