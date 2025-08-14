import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:health_meta/models/health/facility_model.dart';
import 'package:latlong2/latlong.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import '../../providers/health/facilities_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _current;
  // Selected marker state can be added later if needed

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (_) => FacilitiesProvider()..fetchFacilities(),
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            title: Text(tr('map'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                )),
            centerTitle: true,
            iconTheme:
                IconThemeData(color: Theme.of(context).colorScheme.onSurface),
          ),
          drawer: _drawer(),
          body: Consumer<FacilitiesProvider>(
            builder: (BuildContext context, FacilitiesProvider vm, _) {
              final List<Marker> markers = <Marker>[];
              for (final FacilityModel f in vm.facilities) {
                markers.add(
                  Marker(
                    point: LatLng(f.location.latitude, f.location.longitude),
                    width: 40,
                    height: 40,
                    child: Icon(
                      f.type == 'pharmacy'
                          ? Icons.local_pharmacy
                          : f.type == 'hospital'
                              ? Icons.local_hospital
                              : Icons.location_on,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    ),
                  ),
                );
              }

              if (_current != null) {
                markers.add(
                  Marker(
                    point: _current!,
                    width: 40,
                    height: 40,
                    child: Icon(Icons.my_location,
                        color: Theme.of(context).colorScheme.secondary,
                        size: 30),
                  ),
                );
              }

              return Stack(
                children: <Widget>[
                  FlutterMap(
                    mapController: _mapController,
                    options: const MapOptions(
                      initialCenter: LatLng(30.0444, 31.2357), // Cairo
                      initialZoom: 6.5,
                    ),
                    children: <Widget>[
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      ),
                      MarkerLayer(markers: markers),
                    ],
                  ),
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: FloatingActionButton(
                      onPressed: () async {
                        await _locateAndFindNearest(context);
                      },
                      child: const Icon(Icons.near_me),
                    ),
                  ),
                ],
              );
            },
          ),
        ));
  }

  Drawer _drawer() {
    return Drawer(
      child: Consumer<FacilitiesProvider>(
        builder: (BuildContext context, FacilitiesProvider vm, _) {
          return ListView(
            children: <Widget>[
              DrawerHeader(child: Text(tr('Filters'))),
              _typeTile(vm, 'pharmacy', Icons.local_pharmacy),
              _typeTile(vm, 'hospital', Icons.local_hospital),
              _typeTile(vm, 'clinic', Icons.medical_services),
              _typeTile(vm, 'radiology', Icons.science),
              _typeTile(vm, 'outpatient', Icons.local_activity),
            ],
          );
        },
      ),
    );
  }

  ListTile _typeTile(FacilitiesProvider vm, String type, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(type),
      selected: vm.selectedType == type,
      onTap: () async {
        vm.setType(type);
        await vm.fetchFacilities();
        if (mounted) Navigator.pop(context);
      },
    );
  }

  Future<void> _locateAndFindNearest(BuildContext context) async {
    final FacilitiesProvider vm = context.read<FacilitiesProvider>();

    final LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      final LocationPermission req = await Geolocator.requestPermission();
      if (req == LocationPermission.denied ||
          req == LocationPermission.deniedForever) {
        return;
      }
    }
    final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    _current = LatLng(pos.latitude, pos.longitude);
    final FacilityModel? nearest =
        vm.findNearest(lat: pos.latitude, lng: pos.longitude);
    setState(() {});
    if (nearest != null) {
      _mapController.move(
          LatLng(nearest.location.latitude, nearest.location.longitude), 14);
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(nearest.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                if (nearest.address != null) Text(nearest.address!),
                if (nearest.phone != null) Text(nearest.phone!),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: () async {
                        // final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${nearest.location.latitude},${nearest.location.longitude}');
                        // ignore: deprecated_member_use
                        // await launch(url.toString()); // add url_launcher if needed
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.directions),
                      label: Text(tr('Directions')),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(tr('Close')),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      );
    }
  }
}
