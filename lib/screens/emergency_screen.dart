import 'package:flutter/material.dart';
import '../models/mock_data.dart';
import '../theme/app_theme.dart';

/// Pantalla de Emergencias en Modo Offline: despliega protocolos de primeros auxilios
/// veterinarios almacenados localmente para consulta rápida sin conexión a internet.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Banner informativo que confirma el estado Offline y la última sincronización local
        Card(
          color: Colors.red.shade50,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.offline_pin, color: AppTheme.emergencyRed, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Primeros Auxilios (Modo Offline Activo)",
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.emergencyRed),
                      ),
                      Text(
                        "Última actualización: ${MockData.ultimaActualizacionOffline}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Generación dinámica de tarjetas desplegables (ExpansionTile) con las guías de emergencia
        ...MockData.guiasEmergencia.map((guia) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: const Icon(Icons.medical_services, color: AppTheme.emergencyRed),
              title: Text(guia["titulo"].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
              //title: Text(guia["titulo"], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Prioridad: ${guia["nivel"]}"),
              children: [
                // Lista numerada de pasos a seguir dentro de cada protocolo
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (guia["pasos"] as List<String>)
                        .map((paso) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(paso, style: const TextStyle(fontSize: 15)),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}