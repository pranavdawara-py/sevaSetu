import 'package:flutter/material.dart';
import 'ngolistcontroller.dart';

class NgoListScreen extends StatefulWidget {
  final String userName;
  final String? userId;
  final String userType;

  const NgoListScreen({
    super.key,
    required this.userName,
    this.userId,
    this.userType = "Viewer",
  });

  @override
  State<NgoListScreen> createState() => _NgoListScreenState();
}

class _NgoListScreenState extends State<NgoListScreen> {
  late final NgoListController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = NgoListController();
    _controller.currentUsername = widget.userName;
    _controller.currentUserId = widget.userId;
    _controller.currentUserType = widget.userType;
    _initLocation();
  }

  Future<void> _initLocation() async {
    await _controller.fetchLocation();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'SevaSetu',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _controller.showProfilePopup(context),
            icon: Text(
              widget.userName == "Guest" ? "Login" : "Profile",
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            label: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search NGOs near you...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.green),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _controller.categories.length,
              itemBuilder: (context, index) {
                String cat = _controller.categories[index];
                bool isSelected = _controller.selectedCategories.contains(cat);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) {
                      _controller.updateCategory(cat, () => setState(() {}));
                    },
                    selectedColor: Colors.green,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _controller.getNgosStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                
                final allNgos = snapshot.data ?? [];
                final filteredNgos = _controller.getFilteredNgos(allNgos, _searchController.text);

                if (filteredNgos.isEmpty) {
                  return const Center(child: Text("No NGOs found matching your search."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredNgos.length,
                  itemBuilder: (context, index) {
                    final ngo = filteredNgos[index];
                    return _buildNgoCard(context, ngo);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNgoCard(BuildContext context, Map<String, dynamic> ngo) {
    String displayServices = (ngo['services'] is List && (ngo['services'] as List).isNotEmpty)
        ? (ngo['services'] as List).join(", ")
        : "General";

    return GestureDetector(
      onTap: () => _controller.navigateToDetails(context, ngo),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Icon(Icons.business_rounded, size: 40, color: Colors.green),
            ),
            ListTile(
              title: Text(
                ngo['name']!,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(displayServices),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        ngo['distance'] ?? "Calculating...",
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
