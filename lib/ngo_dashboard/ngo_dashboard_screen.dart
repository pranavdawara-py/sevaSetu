import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NgoDashboardScreen extends StatefulWidget {
  final String ngoId;
  final String ngoName;

  const NgoDashboardScreen({
    super.key,
    required this.ngoId,
    required this.ngoName,
  });

  @override
  State<NgoDashboardScreen> createState() => _NgoDashboardScreenState();
}

class _NgoDashboardScreenState extends State<NgoDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$widget.ngoName Dashboard"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Volunteers"),
            Tab(text: "Employees"),
            Tab(text: "Service"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAppList('volunteer'),
          _buildAppList('employee'),
          _buildAppList('service'),
        ],
      ),
    );
  }

  Widget _buildAppList(String type) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('applications')
          .where('ngoId', isEqualTo: widget.ngoId)
          .where('applicationType', isEqualTo: type)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No $type applications received."));
        }

        var apps = snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();


        apps.sort((a, b) {
          final statusA = a['status'] ?? 'pending';
          final statusB = b['status'] ?? 'pending';
          
          if (statusA == 'pending' && statusB != 'pending') return -1;
          if (statusA != 'pending' && statusB == 'pending') return 1;
          
          final timeA = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
          final timeB = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
          return timeB.compareTo(timeA);
        });

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            final app = apps[index];
            return _buildAppCard(app);
          },
        );
      },
    );
  }

  Widget _buildAppCard(Map<String, dynamic> app) {
    final status = app['status'] ?? 'pending';
    final appId = app['id'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app['applicantName'] ?? "Anonymous",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        children: [
                          _infoBadge(Icons.person, app['applicantGender'] ?? "N/A"),
                          _infoBadge(Icons.cake, "${app['applicantAge'] ?? 'N/A'} yrs"),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const Divider(height: 24),
            
            const Text("Contact Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            _contactRow(Icons.phone, app['applicantPhone'] ?? "N/A"),
            _contactRow(Icons.email, app['applicantEmail'] ?? "N/A"),
            _contactRow(Icons.location_on, app['applicantAddress'] ?? "N/A"),
            
            const SizedBox(height: 16),
            const Text("Application Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            if (app['date'] != null)
              _contactRow(Icons.calendar_month, "Requested Date: ${ (app['date'] as Timestamp).toDate().toString().split(' ')[0] }"),
            if (app['startTime'] != null)
              _contactRow(Icons.access_time, "Slot: ${app['startTime']} - ${app['endTime']}"),
            
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Description / Requirement:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(app['description'] ?? "No description provided."),
                ],
              ),
            ),

            if (app['applicantEducation'] != null) ...[
              const SizedBox(height: 12),
              _contactRow(Icons.school, "Education: ${app['applicantEducation']}"),
              if (app['applicantSkills'] != null && (app['applicantSkills'] as List).isNotEmpty)
                _contactRow(Icons.star, "Skills: ${(app['applicantSkills'] as List).join(', ')}"),
            ],

            const Divider(height: 32),
            if (status == 'pending')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _handleDecision(context, appId, 'rejected'),
                    child: const Text("Reject", style: TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _handleDecision(context, appId, 'accepted'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Accept", style: TextStyle(color: Colors.white)),
                  ),
                ],
              )
            else if (app['ngoMessage'] != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8)),
                child: Text("Decision Note: ${app['ngoMessage']}", 
                  style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.green, fontSize: 13)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 11, color: Colors.grey[800])),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[800]))),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = Colors.orange;
    if (status == 'accepted') color = Colors.green;
    if (status == 'rejected') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _handleDecision(BuildContext context, String appId, String decision) {
    final msgController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${decision.toUpperCase()} Application"),
        content: TextField(
          controller: msgController,
          decoration: const InputDecoration(hintText: "Enter a message for the applicant"),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('applications').doc(appId).update({
                'status': decision,
                'ngoMessage': msgController.text,
                'decisionAt': FieldValue.serverTimestamp(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }
}
