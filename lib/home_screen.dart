import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLoading = true;

  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  // 1. Lógica para obter a localização do usuário
  Future<void> _fetchCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Testar se o serviço de localização está ativo
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Serviços de localização estão desativados.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Serviços de localização estão desativados. Por favor, ative.')));
      setState(() {
        _isLoading = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissões negadas.
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permissões de localização negadas.')));
        setState(() {
          _isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissões negadas para sempre.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Permissões de localização foram negadas permanentemente.')));
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Quando temos permissão, pegamos a localização
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _originController.text =
        '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)} (GPS)';
        _mapController.move(_currentLocation!, 15.0);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao obter localização: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 2. Lógica para buscar a rota (chamará o ApiService)
  void _findRoute() {
    final String origin = _originController.text;
    final String destination = _destinationController.text;

    if (origin.isEmpty || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preencha origem e destino.')));
      return;
    }

    // TODO: Chamar o ApiService
    debugPrint('Buscando rota de $origin para $destination');
    // Aqui você chamará a função da Fase 4
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calcular Custo da Rota'),
      ),
      body: Stack(
        children: [
          // 3. O Mapa
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation ??
                  const LatLng(-14.2350, -51.9253), // Centro do Brasil
              initialZoom: _currentLocation != null ? 15.0 : 4.0,
            ),
            children: [
              // Camada de Tiles (o mapa visual)
              TileLayer(
                urlTemplate: '[https://tile.openstreetmap.org/](https://tile.openstreetmap.org/){z}/{x}/{y}.png',
                userAgentPackageName: 'com.suaempresa.custorotaapp',
              ),
              // TODO: Adicionar PolylineLayer para desenhar a rota
              // TODO: Adicionar MarkerLayer para o ponto de GPS
              if (_currentLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentLocation!,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          // 4. Painel de Input
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _originController,
                      decoration: const InputDecoration(
                        labelText: 'Origem',
                        suffixIcon: Icon(Icons.my_location),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _destinationController,
                      decoration: const InputDecoration(
                        labelText: 'Destino',
                        suffixIcon: Icon(Icons.flag),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 5. Botões de Modal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _findRoute,
                          icon: const Icon(Icons.directions_car),
                          label: const Text('Carro'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _findRoute,
                          icon: const Icon(Icons.directions_walk),
                          label: const Text('A pé'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _findRoute,
                          icon: const Icon(Icons.directions_bus),
                          label: const Text('Ônibus'),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}