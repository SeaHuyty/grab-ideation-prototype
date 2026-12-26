import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A real OpenStreetMap map of Phnom Penh behind the home screen.
class MapBackground extends StatelessWidget {
  const MapBackground({
    super.key,
    this.center = phnomPenh,
    this.zoom = 14.5,
  });

  /// Near the Tonle Sap riverfront, as in the design.
  static const phnomPenh = LatLng(11.5720, 104.9230);

  final LatLng center;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 5,
        maxZoom: 18,
        backgroundColor: const Color(0xFFEEF0EC),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // OpenStreetMap asks every app to identify itself.
          userAgentPackageName: 'com.grabideation.grab_driver',
        ),
        // OpenStreetMap's licence requires this credit on the map.
        const Align(
          alignment: Alignment.bottomLeft,
          child: ColoredBox(
            color: Color(0xB3FFFFFF),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 9, color: Color(0xFF5F6368)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
