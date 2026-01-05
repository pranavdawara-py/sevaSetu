import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'geocoding_service.dart';

class MapPickerController {
  LatLng? _selectedLatLng;
  String _suggestedAddress = "";

  LatLng? get selectedLatLng => _selectedLatLng;
  String get suggestedAddress => _suggestedAddress;

  Future<void> onCameraMove(CameraPosition position, Function(String) onAddressFound) async {
    _selectedLatLng = position.target;
    String address = await GeocodingService.getAddressFromLatLng(
      position.target.latitude,
      position.target.longitude,
    );
    _suggestedAddress = address;
    onAddressFound(address);
  }

  static void openMapPicker(BuildContext context, Function(LatLng, String) onLocationSelected) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(onLocationSelected: onLocationSelected),
      ),
    );
  }
}

class MapPickerScreen extends StatefulWidget {
  final Function(LatLng, String) onLocationSelected;
  const MapPickerScreen({super.key, required this.onLocationSelected,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapPickerController _controller = MapPickerController();
  String _currentAddress = "Drag to select location";
  LatLng _center = const LatLng(20.5937, 78.9629); // Default center (India)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Location"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 15),
            onCameraMove: (position) {
              _controller.onCameraMove(position, (address) {
                if (mounted) setState(() => _currentAddress = address);
              });
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          const Center(
            child: Icon(Icons.location_on, color: Colors.red, size: 50),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                  ),
                  child: Text(
                    _currentAddress,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_controller.selectedLatLng != null) {
                        widget.onLocationSelected(
                          _controller.selectedLatLng!,
                          _currentAddress,
                        );
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text("Confirm Location"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
