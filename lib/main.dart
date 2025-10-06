import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maps Demo',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;

  // Cargar variables de entorno
  final double homeLat = double.parse(dotenv.env['HOME_LAT'] ?? '0');
  final double homeLng = double.parse(dotenv.env['HOME_LNG'] ?? '0');
  final double workLat = double.parse(dotenv.env['WORK_LAT'] ?? '0');
  final double workLng = double.parse(dotenv.env['WORK_LNG'] ?? '0');

  late LatLng currentPosition;
  final Set<Marker> markers = {};

  final TextEditingController latController = TextEditingController();
  final TextEditingController lngController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Iniciar en la ubicación del domicilio
    currentPosition = LatLng(homeLat, homeLng);
    _addInitialMarkers();
  }

  void _addInitialMarkers() {
    markers.add(
      Marker(
        markerId: const MarkerId('home'),
        position: LatLng(homeLat, homeLng),
        infoWindow: const InfoWindow(title: '🏠 Domicilio'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );

    markers.add(
      Marker(
        markerId: const MarkerId('work'),
        position: LatLng(workLat, workLng),
        infoWindow: const InfoWindow(title: '💼 Trabajo'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _addCustomMarker() {
    final lat = double.tryParse(latController.text);
    final lng = double.tryParse(lngController.text);

    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa coordenadas válidas')),
      );
      return;
    }

    setState(() {
      // Remover marcador personalizado anterior si existe
      markers.removeWhere((m) => m.markerId.value == 'custom');

      // Agregar nuevo marcador
      markers.add(
        Marker(
          markerId: const MarkerId('custom'),
          position: LatLng(lat, lng),
          infoWindow: const InfoWindow(title: '📍 Ubicación Personalizada'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );

      // Mover cámara a la nueva ubicación
      mapController.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15),
      );
    });
  }

  void _goToLocation(String location) {
    LatLng target;
    double zoom = 15;

    if (location == 'home') {
      target = LatLng(homeLat, homeLng);
    } else {
      target = LatLng(workLat, workLng);
    }

    mapController.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa con Variables de Entorno'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Panel de control
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: latController,
                        decoration: const InputDecoration(
                          labelText: 'Latitud',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: lngController,
                        decoration: const InputDecoration(
                          labelText: 'Longitud',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addCustomMarker,
                      child: const Text('Agregar'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _goToLocation('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Domicilio'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _goToLocation('work'),
                      icon: const Icon(Icons.work),
                      label: const Text('Trabajo'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Mapa
          Expanded(
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: currentPosition,
                zoom: 14,
              ),
              markers: markers,
              myLocationButtonEnabled: true,
              mapToolbarEnabled: true,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    latController.dispose();
    lngController.dispose();
    super.dispose();
  }
}
