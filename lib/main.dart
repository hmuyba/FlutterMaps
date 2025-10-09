import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Definir el nombre del archivo .env a cargar
const String envFileName = String.fromEnvironment(
  'ENV_FILE_NAME',
  defaultValue: '.env.bolivia', // Por defecto Bolivia
);

// Ruta completa del archivo
final String currentEnv = 'assets/$envFileName';

Future<void> initialiseApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: currentEnv);
    print('✅ Ambiente cargado: $currentEnv');
  } catch (e) {
    print('❌ Error cargando ambiente: $e');
  }
}

void main() async {
  await initialiseApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final String country = dotenv.env['COUNTRY'] ?? 'Desconocido';

    return MaterialApp(
      title: 'Maps - $country',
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

  // Cargar variables desde .env según el ambiente
  late final double homeLat;
  late final double homeLng;
  late final double workLat;
  late final double workLng;
  late final String country;

  late LatLng currentPosition;
  final Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    _loadEnvironmentVariables();
    currentPosition = LatLng(homeLat, homeLng);
    _addInitialMarkers();
  }

  void _loadEnvironmentVariables() {
    homeLat = double.parse(dotenv.env['HOME_LAT'] ?? '0');
    homeLng = double.parse(dotenv.env['HOME_LNG'] ?? '0');
    workLat = double.parse(dotenv.env['WORK_LAT'] ?? '0');
    workLng = double.parse(dotenv.env['WORK_LNG'] ?? '0');
    country = dotenv.env['COUNTRY'] ?? 'Desconocido';

    print('📍 País: $country');
    print('🏠 Home: $homeLat, $homeLng');
    print('💼 Work: $workLat, $workLng');
  }

  void _addInitialMarkers() {
    markers.add(
      Marker(
        markerId: const MarkerId('home'),
        position: LatLng(homeLat, homeLng),
        infoWindow: InfoWindow(title: '🏠 Domicilio - $country'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );

    markers.add(
      Marker(
        markerId: const MarkerId('work'),
        position: LatLng(workLat, workLng),
        infoWindow: InfoWindow(title: '💼 Trabajo - $country'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _goToLocation(String location) {
    LatLng target;

    if (location == 'home') {
      target = LatLng(homeLat, homeLng);
    } else {
      target = LatLng(workLat, workLng);
    }

    mapController.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Variables de Entorno - $country'),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
      ),
      body: Column(
        children: [
          // Banner del país
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue[100],
            child: Column(
              children: [
                Text(
                  '🌎 Ambiente: $country',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Variables inyectadas desde: $envFileName',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          // Panel de información
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                const Text(
                  'Ubicaciones cargadas:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _goToLocation('home'),
                      icon: const Icon(Icons.home),
                      label: const Text('Ir a Domicilio'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _goToLocation('work'),
                      icon: const Icon(Icons.work),
                      label: const Text('Ir a Trabajo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🏠 Domicilio: $homeLat, $homeLng'),
                        const SizedBox(height: 4),
                        Text('💼 Trabajo: $workLat, $workLng'),
                      ],
                    ),
                  ),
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
}
