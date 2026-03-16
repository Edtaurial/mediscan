import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';



class MedecinsScreen extends StatefulWidget {
  final bool embedded;
  const MedecinsScreen({super.key, this.embedded = false});

  @override
  State<MedecinsScreen> createState() => _MedecinsScreenState();
}

class _MedecinsScreenState extends State<MedecinsScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  String _selectedSpecialite = 'Tous';

  final List<String> _specialites = ['Tous', 'Généraliste', 'Cardiologue', 'Pneumologue', 'Dermatologue'];

  final List<Map<String, dynamic>> _medecins = [
    {'nom': 'Dr. Sarah Lemoine', 'specialite': 'Cardiologue', 'distance': '1.2 km', 'note': 4.9, 'avis': 124, 'disponible': true, 'lat': 45.5088, 'lng': -73.5878},
    {'nom': 'Dr. Jean Tremblay', 'specialite': 'Généraliste', 'distance': '0.8 km', 'note': 4.6, 'avis': 89, 'disponible': true, 'lat': 45.5120, 'lng': -73.5900},
    {'nom': 'Pharmacie du Centre', 'specialite': 'Pharmacie', 'distance': '800 m', 'note': 4.8, 'avis': 210, 'disponible': true, 'lat': 45.5050, 'lng': -73.5850},
    {'nom': 'Dr. Ahmed Benali', 'specialite': 'Dermatologue', 'distance': '3.4 km', 'note': 4.7, 'avis': 56, 'disponible': false, 'lat': 45.5200, 'lng': -73.5950},
  ];

  List<Map<String, dynamic>> get _filteredMedecins =>
      _selectedSpecialite == 'Tous' ? _medecins : _medecins.where((m) => m['specialite'] == _selectedSpecialite).toList();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    if (kIsWeb) return;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition();
        setState(() => _currentPosition = position);
      }
    } catch (e) {
      debugPrint('Géolocalisation non disponible: $e');
    }
  }

  @override
  @override
Widget build(BuildContext context) {
  final initialPosition = _currentPosition != null
      ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
      : const LatLng(45.5088, -73.5878);

  if (widget.embedded) {
    return _buildContent(initialPosition);
  }

  return Scaffold(
    backgroundColor: AppTheme.background,
    body: SafeArea(child: _buildContent(initialPosition)),
  );
}

Widget _buildContent(LatLng initialPosition) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Professionnels',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                TextButton(
                  onPressed: () {},
                  child: const Text('Voir carte', style: TextStyle(color: AppTheme.primary, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(height: 160, child: _buildMap(initialPosition)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _specialites.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final s = _specialites[index];
                  final selected = s == _selectedSpecialite;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSpecialite = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary.withOpacity(0.15) : AppTheme.secondary,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: selected ? AppTheme.primary.withOpacity(0.4) : Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Text(s, style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500,
                        color: selected ? AppTheme.primary : AppTheme.muted,
                      )),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          itemCount: _filteredMedecins.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _buildMedecinCard(_filteredMedecins[index]),
        ),
      ),
    ],
  );
}

  Widget _buildMap(LatLng position) {
  return Stack(
    children: [
      // Carte ou placeholder
      kIsWeb || Theme.of(context).platform != TargetPlatform.windows
          ? GoogleMap(
              initialCameraPosition: CameraPosition(target: position, zoom: 13),
              markers: _filteredMedecins.map((m) => Marker(
                markerId: MarkerId(m['nom']),
                position: LatLng(m['lat'], m['lng']),
                infoWindow: InfoWindow(title: m['nom'], snippet: m['specialite']),
              )).toSet(),
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              onMapCreated: (c) => _mapController = c,
            )
          : Container(color: AppTheme.secondary),

      // Gradient overlay bas
      Positioned(
        bottom: 0, left: 0, right: 0,
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, AppTheme.background.withOpacity(0.9)],
            ),
          ),
        ),
      ),

      // Bas de carte
      Positioned(
        bottom: 12, left: 12, right: 12,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.8), blurRadius: 6)],
                ),
              ),
              const SizedBox(width: 8),
              const Text('4 Cliniques ouvertes',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
            ]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text('TROUVER',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
                    color: Colors.black, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    ],
  );
}

  Widget _buildMedecinCard(Map<String, dynamic> medecin) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage('https://randomuser.me/api/portraits/men/${_medecins.indexOf(medecin) + 30}.jpg'),
            backgroundColor: AppTheme.secondary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(medecin['nom'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
              const SizedBox(height: 3),
              Text('${medecin['specialite']} • ${medecin['distance']}',
                style: TextStyle(fontSize: 12, color: AppTheme.muted)),
              const SizedBox(height: 5),
              Row(children: [
                Icon(Icons.star, color: AppTheme.warning, size: 12),
                const SizedBox(width: 3),
                Text('${medecin['note']} (${medecin['avis']} avis)',
                  style: TextStyle(fontSize: 11, color: AppTheme.muted)),
              ]),
            ]),
          ),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: medecin['disponible'] ? AppTheme.secondary : AppTheme.secondary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              color: medecin['disponible'] ? AppTheme.primary : AppTheme.muted,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}