import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/workspace_repository.dart';
import '../data/workspace_model.dart';
import 'widgets/workspace_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  GoogleMapController? mapController;
  final TextEditingController _searchController = TextEditingController();

  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _currentPosition;
  LatLng? _searchLocationPoint;
  bool _isTrackingUser = true;
  bool _isMapExpanded = false;

  // Custom marker icons
  BitmapDescriptor? _nearbyMarkerIcon;
  BitmapDescriptor? _defaultMarkerIcon;

  // Lightweight pulse animation — 4 discrete steps instead of 60fps
  Timer? _pulseTimer;
  int _pulseStep = 0;
  static const int _pulseSteps = 4;

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194), // Default location
    zoom: 12.0,
  );

  LatLng? get _referenceLocation {
    if (_isTrackingUser && _currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }
    return _searchLocationPoint ??
        (_currentPosition != null
            ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
            : null);
  }

  @override
  void initState() {
    super.initState();
    _createCustomMarkers();
    // Pulse timer: 4 steps over 2 seconds = 1 setState every 500ms
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) {
        setState(() {
          _pulseStep = (_pulseStep + 1) % _pulseSteps;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _positionStreamSubscription?.cancel();
    _pulseTimer?.cancel();
    super.dispose();
  }

  Future<void> _createCustomMarkers() async {
    _nearbyMarkerIcon = await _createRhombusMarker(
      const Color(0xFF9C27B0), // violet/purple for nearby
      const Color(0xFFCE93D8),
    );
    _defaultMarkerIcon = await _createRhombusMarker(
      const Color(0xFF2E86AB), // ocean blue
      const Color(0xFF4ECDC4), // soft teal
    );
    if (mounted) setState(() {});
  }

  Future<BitmapDescriptor> _createRhombusMarker(
    Color primaryColor,
    Color accentColor,
  ) async {
    const double size = 100;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Draw outer glow
    final glowPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final glowPath = Path()
      ..moveTo(size / 2, 4)
      ..lineTo(size - 4, size / 2)
      ..lineTo(size / 2, size - 4)
      ..lineTo(4, size / 2)
      ..close();
    canvas.drawPath(glowPath, glowPaint);

    // Draw main rhombus
    final mainPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(size, size),
        [primaryColor, accentColor],
      );
    final rhombusPath = Path()
      ..moveTo(size / 2, 10)
      ..lineTo(size - 10, size / 2)
      ..lineTo(size / 2, size - 10)
      ..lineTo(10, size / 2)
      ..close();
    canvas.drawPath(rhombusPath, mainPaint);

    // Draw inner highlight
    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35);
    final innerPath = Path()
      ..moveTo(size / 2, 22)
      ..lineTo(size - 24, size / 2)
      ..lineTo(size / 2, size / 2)
      ..lineTo(24, size / 2)
      ..close();
    canvas.drawPath(innerPath, innerPaint);

    // Draw center dot
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      6,
      Paint()..color = Colors.white,
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.bytes(bytes, width: 44, height: 44);
  }

  Set<Circle> _buildPulseCircles(List<Workspace> workspaces) {
    final pulseValue = _pulseStep / _pulseSteps; // 0.0, 0.25, 0.5, 0.75
    final radius = 30.0 + (pulseValue * 70.0); // 30 to 100 meters
    final opacity = (1.0 - pulseValue) * 0.3; // fades out

    return workspaces.map((workspace) {
      return Circle(
        circleId: CircleId('pulse_${workspace.id}'),
        center: LatLng(workspace.lat, workspace.lng),
        radius: radius,
        fillColor: AppTheme.lavender.withValues(alpha: opacity),
        strokeColor: AppTheme.deepRose.withValues(alpha: opacity * 0.5),
        strokeWidth: 1,
      );
    }).toSet();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('ZenLY: Location services are DISABLED');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enable location services')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    debugPrint('ZenLY: Location permission status: $permission');
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('ZenLY: Location permission DENIED by user');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission is required')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('ZenLY: Location permission DENIED FOREVER');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission is permanently denied. Please enable it in app settings.'),
          ),
        );
      }
      return;
    }

    debugPrint('ZenLY: Getting current position...');
    try {
      final position = await Geolocator.getCurrentPosition();
      debugPrint('ZenLY: Got position: ${position.latitude}, ${position.longitude}');
      _updatePositionAndCamera(position, forceCameraMove: true);
    } catch (e) {
      debugPrint('ZenLY: Error getting position: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
      return;
    }

    // Start listening to stream
    _positionStreamSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10, // Update every 10 meters
          ),
        ).listen((Position position) {
          _updatePositionAndCamera(position);
        });
  }

  void _updatePositionAndCamera(
    Position position, {
    bool forceCameraMove = false,
  }) {
    if (!mounted) return;
    setState(() {
      _currentPosition = position;
    });

    debugPrint('ZenLY: _updatePositionAndCamera called. tracking=$_isTrackingUser, force=$forceCameraMove, controller=${mapController != null ? "exists" : "NULL"}');

    if (_isTrackingUser || forceCameraMove) {
      mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 17.0,
          ),
        ),
      );
    }
  }

  void _recenterOnUser() {
    debugPrint('ZenLY: _recenterOnUser called. currentPosition=${_currentPosition != null ? "exists" : "NULL"}');
    setState(() {
      _isTrackingUser = true;
    });
    if (_currentPosition != null) {
      _updatePositionAndCamera(_currentPosition!, forceCameraMove: true);
    } else {
      _startLocationTracking();
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.isEmpty) return;
    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final location = locations.first;

        double zoomLevel = 14.0; // Default fallback zoom

        try {
          // Reverse geocode to check if it's a specific place or a broad area
          List<Placemark> placemarks = await placemarkFromCoordinates(
            location.latitude,
            location.longitude,
          );

          if (placemarks.isNotEmpty) {
            final p = placemarks.first;

            // Heuristic to detect if it's a specific POI vs a general area
            bool isSpecificPlace = false;

            if (p.name != null && p.name!.isNotEmpty) {
              final name = p.name!.toLowerCase();
              final locality = p.locality?.toLowerCase() ?? '';
              final subLocality = p.subLocality?.toLowerCase() ?? '';
              final adminArea = p.administrativeArea?.toLowerCase() ?? '';

              // If the name is distinct from the general area name, it's likely a specific place
              if (name != locality &&
                  name != subLocality &&
                  name != adminArea) {
                isSpecificPlace = true;
              }
            }

            // If the query specifically matches a generic place name or the returned placemark is purely a locality/subLocality:
            // "Shevapet" -> typically a subLocality.
            if ((p.locality != null && p.name == p.locality) ||
                (p.subLocality != null && p.name == p.subLocality)) {
              isSpecificPlace = false;
            }

            // Also, if there is a specific street address, it generally indicates a specific spot
            if (p.thoroughfare != null &&
                p.thoroughfare!.isNotEmpty &&
                (p.subThoroughfare != null && p.subThoroughfare!.isNotEmpty)) {
              isSpecificPlace = true;
            }

            zoomLevel = isSpecificPlace
                ? 17.0
                : 11.5; // 17 for specific POIs, 11.5 for large areas
          }
        } catch (_) {
          // If reverse geocoding fails, use a compromise zoom level
          zoomLevel = 12.5;
        }

        setState(() {
          _isTrackingUser = false; // Stop tracking when searching
          _searchLocationPoint = LatLng(location.latitude, location.longitude);
        });

        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(location.latitude, location.longitude),
              zoom: zoomLevel,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not find location: $query')),
        );
      }
    }
  }

  List<Workspace> _getSortedWorkspaces(List<Workspace> workspaces) {
    final refLoc = _referenceLocation;
    if (refLoc == null) return workspaces;

    final filteredList = workspaces.where((w) {
      final distance = Geolocator.distanceBetween(
        refLoc.latitude,
        refLoc.longitude,
        w.lat,
        w.lng,
      );
      return distance <= 1000; // 1km radius
    }).toList();

    filteredList.sort((a, b) {
      final distanceA = Geolocator.distanceBetween(
        refLoc.latitude,
        refLoc.longitude,
        a.lat,
        a.lng,
      );
      final distanceB = Geolocator.distanceBetween(
        refLoc.latitude,
        refLoc.longitude,
        b.lat,
        b.lng,
      );
      return distanceA.compareTo(distanceB);
    });
    return filteredList;
  }

  Widget _buildSearchBar() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search around a specific place...',
                  border: InputBorder.none,
                ),
                onSubmitted: _searchLocation,
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.my_location,
                color: _isTrackingUser ? AppTheme.deepRose : Colors.grey,
              ),
              onPressed: _recenterOnUser,
              tooltip: 'Current Location',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workspacesAsync = ref.watch(workspacesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/zenly_logo.png',
                height: 32,
                width: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'ZenLY',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
          ],
        ),
        leading: _isMapExpanded
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _isMapExpanded = false),
              )
            : null,
      ),
      body: workspacesAsync.when(
        data: (workspaces) {
          final sortedWorkspaces = _getSortedWorkspaces(workspaces);

          final markers = workspaces.map((workspace) {
            final refLoc = _referenceLocation;
            bool isNearby = false;
            if (refLoc != null) {
              final distance = Geolocator.distanceBetween(
                refLoc.latitude,
                refLoc.longitude,
                workspace.lat,
                workspace.lng,
              );
              isNearby = distance <= 1000; // 1km radius
            }

            final icon = isNearby
                ? (_nearbyMarkerIcon ?? BitmapDescriptor.defaultMarker)
                : (_defaultMarkerIcon ?? BitmapDescriptor.defaultMarker);

            return Marker(
              markerId: MarkerId(workspace.id),
              position: LatLng(workspace.lat, workspace.lng),
              icon: icon,
              anchor: const Offset(0.5, 0.5),
              infoWindow: InfoWindow(
                title: workspace.name,
                snippet:
                    '${workspace.averageRating} \u2605 - ${workspace.noiseLevel} noise',
              ),
              onTap: () {
                context.push('/workspace_details', extra: workspace);
              },
            );
          }).toSet();

          final pulseCircles = _buildPulseCircles(workspaces);

          Widget mapWidget = GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: _initialPosition,
            markers: markers,
            circles: pulseCircles,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            gestureRecognizers: {
              Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer(),
              ),
            },
            onCameraMoveStarted: () {
              if (_isMapExpanded) {
                setState(() {
                  _isTrackingUser = false;
                });
              }
            },
          );

          if (_isMapExpanded) {
            return Stack(
              children: [
                mapWidget,
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: _buildSearchBar(),
                ),
              ],
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildSearchBar(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isMapExpanded = true;
                        // Map interaction should reset user tracking behavior context
                        _isTrackingUser = true;
                      });
                    },
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          mapWidget,
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.fullscreen,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: Text(
                    'Nearby Workspaces',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              if (sortedWorkspaces.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        "Couldn't find any spots!! No spots registered in ZenLY",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final workspace = sortedWorkspaces[index];
                      double? distance;
                      if (_currentPosition != null) {
                        distance = Geolocator.distanceBetween(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                          workspace.lat,
                          workspace.lng,
                        );
                      }
                      return WorkspaceCard(
                        workspace: workspace,
                        distanceInMeters: distance,
                      );
                    }, childCount: sortedWorkspaces.length),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Error loading workspaces: $error',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
