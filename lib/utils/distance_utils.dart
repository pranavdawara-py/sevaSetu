import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class DistanceUtils {
  static double calculateDistance(Position? userPos, dynamic ngoLocation) {
    if (userPos == null || ngoLocation == null || ngoLocation is! GeoPoint) {
      return -1.0;
    }

    double distanceInMeters = Geolocator.distanceBetween(
      userPos.latitude,
      userPos.longitude,
      ngoLocation.latitude,
      ngoLocation.longitude,
    );

    return double.parse((distanceInMeters / 1000).toStringAsFixed(1));
  }

  static Future<void> navigateToNgo(GeoPoint? location) async {
    if (location == null) return;
    
    final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=${location.latitude},${location.longitude}";
    final Uri uri = Uri.parse(googleMapsUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
