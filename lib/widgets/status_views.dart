import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Clase utilitaria que centraliza las vistas de estado del sistema en LilaPet
/// (Carga, Sin Conexión, Error de Servidor 500 y Sin Resultados) para ofrecer
/// retroalimentación visual clara y consistente ante cualquier escenario de red o datos.
class StatusViews {
  // 1. Pantalla de Carga (Loading)
  /// Muestra un indicador circular animado en púrpura junto con un mensaje descriptivo.
  static Widget loading(String mensaje) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppTheme.primaryPurple),
          const SizedBox(height: 16),
          Text(mensaje, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }

  // 2. Pantalla Sin Conexión
  /// Notifica la pérdida de red y ofrece un acceso directo inmediato al módulo
  /// de Emergencias Offline para garantizar atención crítica sin internet.
  static Widget offline({required VoidCallback onGoEmergency}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              "Sin Conexión a Internet",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Las funciones en línea están restringidas, pero el módulo de Emergencias Offline sigue disponible.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onGoEmergency,
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.emergencyRed),
              icon: const Icon(Icons.medical_services),
              label: const Text("Ir a Emergencias Offline"),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Pantalla Error de Servidor (500)
  /// Despliega una alerta visual ante fallos del servidor e incluye un botón de reintento.
  static Widget serverError({required VoidCallback onRetry}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 72, color: AppTheme.emergencyRed),
            const SizedBox(height: 16),
            const Text(
              "Error de Servidor (500)",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "No pudimos conectar con los servidores de LilaPet en este momento.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Reintentar"),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Pantalla Sin Resultados
  /// Indica que una búsqueda o filtro no arrojó coincidencias mostrando un mensaje personalizado.
  static Widget emptyResults(String mensaje) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 72, color: AppTheme.secondaryPurple),
            const SizedBox(height: 16),
            const Text(
              "Sin Resultados",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(mensaje, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}