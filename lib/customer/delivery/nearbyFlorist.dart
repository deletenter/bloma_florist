import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OSMPlace {
  final String id;
  final String name;
  final double lat;
  final double lon;

  OSMPlace({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
  });
}

class NearbyFloristsOsmPage extends StatefulWidget {
  const NearbyFloristsOsmPage({super.key});

  @override
  State<NearbyFloristsOsmPage> createState() => _NearbyFloristsOsmPageState();
}

class _NearbyFloristsOsmPageState extends State<NearbyFloristsOsmPage> {
  final MapController _mapController = MapController();

  bool _loading = true;
  bool _mapReady = false;

  Position? _me;
  List<OSMPlace> _florists = [];
  int _radiusMeters = 3000;

  @override
  void initState() {
    super.initState();
    _init();
  }

  // Safely move the map only after FlutterMap has rendered once.
  void _safeMove(LatLng target, double zoom) {
    if (!_mapReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // After first frame, try moving again
        _mapController.move(target, zoom);
      });
      return;
    }
    _mapController.move(target, zoom);
  }

  Future<void> _init() async {
    try {
      final me = await _getCurrentPosition();
      final florists = await _fetchNearbyFlorists(
        lat: me.latitude,
        lon: me.longitude,
        radiusMeters: _radiusMeters,
      );

      if (!mounted) return;
      setState(() {
        _me = me;
        _florists = florists;
      });

      // Do NOT call _mapController.move here (map not rendered yet).
      // initialCenter will handle the first positioning.
    } catch (e) {
      debugPrint("Init error: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    final me = _me;
    if (me == null) return;

    setState(() => _loading = true);
    try {
      final florists = await _fetchNearbyFlorists(
        lat: me.latitude,
        lon: me.longitude,
        radiusMeters: _radiusMeters,
      );

      if (!mounted) return;
      setState(() => _florists = florists);
    } catch (e) {
      debugPrint("Refresh error: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<Position> _getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services are disabled.");
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw Exception("Location permission denied.");
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied.");
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<List<OSMPlace>> _fetchNearbyFlorists({
    required double lat,
    required double lon,
    required int radiusMeters,
  }) async {
    final uri = Uri.parse("https://overpass-api.de/api/interpreter");

    final q =
        '''
[out:json][timeout:25];
(
  node(around:$radiusMeters,$lat,$lon)["shop"="florist"];
  way(around:$radiusMeters,$lat,$lon)["shop"="florist"];
  relation(around:$radiusMeters,$lat,$lon)["shop"="florist"];
);
out center;
''';

    final res = await http.post(
      uri,
      headers: {
        "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        // Replace with your real app info if you want:
        "User-Agent": "bloma_florist/1.0 (contact: example@example.com)",
      },
      body: {"data": q},
    );

    if (res.statusCode != 200) {
      throw Exception("Overpass error ${res.statusCode}: ${res.body}");
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final elements = (data["elements"] as List?) ?? [];

    final places = <OSMPlace>[];

    for (final e in elements) {
      if (e is! Map<String, dynamic>) continue;

      final type = (e["type"] ?? "").toString();
      final id = "$type/${e["id"]}";

      final tags = (e["tags"] is Map)
          ? (e["tags"] as Map).cast<String, dynamic>()
          : <String, dynamic>{};

      final name = (tags["name"] ?? "Florist (unnamed)").toString();

      double? plat;
      double? plon;

      if (e["lat"] is num && e["lon"] is num) {
        plat = (e["lat"] as num).toDouble();
        plon = (e["lon"] as num).toDouble();
      } else if (e["center"] is Map) {
        final c = (e["center"] as Map).cast<String, dynamic>();
        if (c["lat"] is num && c["lon"] is num) {
          plat = (c["lat"] as num).toDouble();
          plon = (c["lon"] as num).toDouble();
        }
      }

      if (plat != null && plon != null) {
        places.add(OSMPlace(id: id, name: name, lat: plat, lon: plon));
      }
    }

    return places;
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Florists (Free OSM)"),
        actions: [
          IconButton(
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: (me == null || _loading)
                ? null
                : () => _safeMove(LatLng(me.latitude, me.longitude), 14),
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : me == null
          ? const Center(child: Text("Could not get your location."))
          : Column(
              children: [
                SizedBox(
                  height: 360,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(me.latitude, me.longitude),
                      initialZoom: 14,
                      onMapReady: () {
                        _mapReady = true;
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: "com.example.bloma_florist",
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(me.latitude, me.longitude),
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.my_location),
                          ),
                          ..._florists.map(
                            (p) => Marker(
                              point: LatLng(p.lat, p.lon),
                              width: 44,
                              height: 44,
                              child: const Icon(Icons.local_florist),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Attribution (keep visible)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text("© OpenStreetMap contributors"),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Text("Radius:"),
                      Expanded(
                        child: Slider(
                          min: 1000,
                          max: 10000,
                          divisions: 9,
                          label: "${_radiusMeters}m",
                          value: _radiusMeters.toDouble(),
                          onChanged: (v) =>
                              setState(() => _radiusMeters = v.round()),
                          onChangeEnd: (_) => _refresh(),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.separated(
                    itemCount: _florists.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final p = _florists[i];
                      return ListTile(
                        leading: const Icon(Icons.local_florist),
                        title: Text(p.name),
                        subtitle: Text(
                          "${p.lat.toStringAsFixed(6)}, ${p.lon.toStringAsFixed(6)}",
                        ),
                        onTap: () {
                          _safeMove(LatLng(p.lat, p.lon), 16);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
