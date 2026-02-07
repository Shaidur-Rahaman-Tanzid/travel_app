import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_app/core/services/map_service.dart';

/// Map view widget for displaying destination location
class DestinationMapWidget extends StatefulWidget {
  final String destinationName;
  final double latitude;
  final double longitude;
  final VoidCallback? onMapCreated;

  const DestinationMapWidget({
    Key? key,
    required this.destinationName,
    required this.latitude,
    required this.longitude,
    this.onMapCreated,
  }) : super(key: key);

  @override
  State<DestinationMapWidget> createState() => _DestinationMapWidgetState();
}

class _DestinationMapWidgetState extends State<DestinationMapWidget> {
  late GoogleMapController _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  LatLng? _userLocation;
  bool _isLoading = true;
  double _distanceKm = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get user's current location
      final userLocation = await MapService.getCurrentLocation();

      // Destination coordinates
      final destinationLatLng = LatLng(widget.latitude, widget.longitude);

      // Add destination marker
      _markers.add(
        Marker(
          markerId: MarkerId('destination'),
          position: destinationLatLng,
          infoWindow: InfoWindow(
            title: widget.destinationName,
            snippet: 'Destination Location',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
        ),
      );

      // If we have user location, add marker and calculate distance
      if (userLocation != null) {
        _userLocation = userLocation;

        _markers.add(
          Marker(
            markerId: MarkerId('user'),
            position: userLocation,
            infoWindow: const InfoWindow(
              title: 'Your Location',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
          ),
        );

        // Calculate distance
        final distance = await MapService.calculateDistance(
          userLocation,
          destinationLatLng,
        );
        _distanceKm = distance;

        // Add circle around user location
        _circles.add(
          Circle(
            circleId: CircleId('user_circle'),
            center: userLocation,
            radius: 1000, // 1km radius
            fillColor: Colors.blue.withOpacity(0.1),
            strokeColor: Colors.blue.withOpacity(0.3),
            strokeWidth: 2,
          ),
        );
      }

      setState(() {
        _isLoading = false;
      });

      widget.onMapCreated?.call();
    } catch (e) {
      print('Error initializing map: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _moveCameraToFitMarkers();
  }

  void _moveCameraToFitMarkers() {
    if (_markers.isEmpty) return;

    final bounds = _calculateBounds();
    _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  LatLngBounds _calculateBounds() {
    double south = 90, north = -90, west = 180, east = -180;

    for (Marker marker in _markers) {
      if (marker.position.latitude < south) south = marker.position.latitude;
      if (marker.position.latitude > north) north = marker.position.latitude;
      if (marker.position.longitude < west) west = marker.position.longitude;
      if (marker.position.longitude > east) east = marker.position.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 300,
        color: Colors.grey.shade100,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Column(
      children: [
        // Map
        Container(
          height: 350,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: LatLng(widget.latitude, widget.longitude),
                zoom: 12,
              ),
              markers: _markers,
              circles: _circles,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: true,
              compassEnabled: true,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Location info card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Destination Location',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Coordinates
              Row(
                children: [
                  Icon(
                    Icons.public,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${widget.latitude.toStringAsFixed(4)}, ${widget.longitude.toStringAsFixed(4)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontFamily: 'monospace',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              if (_userLocation != null) ...[
                const SizedBox(height: 12),
                // Distance
                Row(
                  children: [
                    Icon(
                      Icons.directions,
                      size: 16,
                      color: Colors.blue.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Distance from you: ${_distanceKm.toStringAsFixed(1)} km',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
