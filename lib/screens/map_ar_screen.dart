import 'package:flutter/material.dart';
import '../models/mock_data.dart';
import '../theme/app_theme.dart';

/// Pantalla de Mapa Vet + AR Live View: permite localizar clínicas veterinarias
/// cercanas y alternar entre la vista de mapa 2D y la navegación en Realidad Aumentada (3D).
class MapArScreen extends StatefulWidget {
  const MapArScreen({super.key});

  @override
  State<MapArScreen> createState() => _MapArScreenState();
}

class _MapArScreenState extends State<MapArScreen> {
  // Bandera de estado que controla si está activo el modo Realidad Aumentada (3D) o Mapa 2D
  bool _isAr3DMode = false;

  /// Gestiona el cambio entre vista 2D y 3D, solicitando permiso explícito de cámara
  /// mediante un AlertDialog antes de activar la navegación AR.
  void _toggleViewMode(bool value) {
    if (value) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Permiso de Cámara AR"),
          content: const Text(
            "Necesitamos acceso a tu cámara para mostrarte flechas de dirección en la calle al cambiar de la vista 2D a 3D, ayudándote a llegar a tu destino.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _isAr3DMode = true);
              },
              child: const Text("Permitir"),
            ),
          ],
        ),
      );
    } else {
      setState(() => _isAr3DMode = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Selector 2D / 3D AR
        Container(
          color: AppTheme.lightLavender,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isAr3DMode ? "Modo: AR Live View (3D)" : "Modo: Mapa Geolocalizado (2D)",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Switch(
                value: _isAr3DMode,
                activeThumbColor: AppTheme.primaryPurple,
                onChanged: _toggleViewMode,
              ),
            ],
          ),
        ),

        // Visor simulado 2D o 3D AR con difuminado de privacidad
        Container(
          height: 220,
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isAr3DMode ? Colors.black87 : Colors.purple.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryPurple, width: 2),
          ),
          child: _isAr3DMode
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.navigation, size: 64, color: Colors.greenAccent),
                    SizedBox(height: 8),
                    Text(
                      "Flecha AR 3D: Gira a la derecha en 120 m",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    // Indicador de protección de privacidad ciudadana durante el uso de cámara
                    Chip(
                      avatar: Icon(Icons.blur_on, size: 18),
                      label: Text("Difuminado automático de rostros y placas activo"),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.map, size: 64, color: AppTheme.primaryPurple),
                    SizedBox(height: 8),
                    Text(
                      "Mapa GPS 2D • Pachuca de Soto, Hgo.",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text("3 clínicas veterinarias detectadas cerca de ti"),
                  ],
                ),
        ),

        // Listado de veterinarias cercanas obtenidas desde MockData
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: MockData.veterinarias.length,
            itemBuilder: (context, index) {
              final vet = MockData.veterinarias[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.local_hospital, color: AppTheme.primaryPurple),
                  title: Text(vet["nombre"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${vet["direccion"]} • ${vet["estado"]}"),
                  trailing: Chip(label: Text(vet["distancia"]!)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}