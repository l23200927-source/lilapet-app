// Archivo: lib/screens/home_screen.dart
// Proyecto: LilaPet - Evaluación Unidad 4

import 'package:flutter/material.dart';
import '../services/mascotas_service.dart';
import '../services/sesion_actual.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';
import '../widgets/status_views.dart';
import 'map_ar_screen.dart';
import 'emergency_screen.dart';
import 'adoption_screen.dart';
import 'donations_screen.dart';
import 'sterilization_screen.dart';
import 'store_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

/// Pantalla principal (Home / Dashboard) de LilaPet.
/// Centraliza la navegación hacia todos los módulos mediante tarjetas de acceso rápido,
/// menú lateral (Drawer), barra inferior (BottomNavigationBar) y simulador de modo Offline.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _mascotasService = MascotasService();

  // Índice de la vista activa (0 = Dashboard principal, 1 a 5 = módulos de la barra inferior)
  int _selectedIndex = 0;
  // Bandera para simular la pérdida de conexión a internet en tiempo real
  bool _simulateOffline = false;
  // Contador real de mascotas obtenidas desde Supabase
  int? _totalMascotasNube;

  @override
  void initState() {
    super.initState();
    _cargarContadorMascotas();
  }

  /// Consulta el número real de mascotas registradas en Supabase para mostrarlo en Home.
  Future<void> _cargarContadorMascotas() async {
    try {
      final lista = await _mascotasService.obtenerMisMascotas();
      if (!mounted) return;
      setState(() => _totalMascotasNube = lista.length);
    } catch (_) {
      // Si falla o está sin conexión, mantiene null sin romper la UI
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lista de pantallas principales vinculadas al estado de navegación
    final List<Widget> pages = [
      _buildDashboard(),
      const MapArScreen(),
      const EmergencyScreen(),
      const AdoptionScreen(),
      const StoreScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("LilaPet"),
        actions: [
          // Botón simulador de conectividad Wi-Fi para probar el comportamiento Offline
          IconButton(
            tooltip: _simulateOffline ? "Modo Offline Activo" : "En Línea",
            icon: Icon(_simulateOffline ? Icons.wifi_off : Icons.wifi),
            onPressed: () {
              setState(() => _simulateOffline = !_simulateOffline);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _simulateOffline
                        ? "Modo Sin Conexión activado (Emergencias sigue disponible)"
                        : "Conexión restablecida",
                  ),
                ),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      // Fondo con imagen assets/images/fondo_home.jpg en toda la vista principal
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/fondo_home.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withValues(alpha: 0.85),
              BlendMode.lighten,
            ),
          ),
        ),
        // Si el modo Offline está activo, bloquea los módulos en línea excepto Emergencias (índice 2)
        child: _simulateOffline && _selectedIndex != 2
            ? StatusViews.offline(
                onGoEmergency: () => setState(() => _selectedIndex = 2),
              )
            : pages[_selectedIndex],
      ),
      // Barra de navegación inferior para cambio rápido entre módulos principales
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex == 0 ? 0 : _selectedIndex - 1,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryPurple,
        unselectedItemColor: Colors.grey,
        onTap: (navIndex) {
          setState(() => _selectedIndex = navIndex + 1);
          if (navIndex == 0) _cargarContadorMascotas();
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Mapa"),
          BottomNavigationBarItem(
              icon: Icon(Icons.medical_services), label: "Emergencias"),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: "Adopción"),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Tienda"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }

  /// Construye la vista inicial del Dashboard con el saludo del tutor
  /// y las tarjetas reutilizables (SectionCard) de cada servicio.
  Widget _buildDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Tarjeta de bienvenida conectada al conteo real de Supabase
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selectedIndex = 5),
          child: Card(
            color: AppTheme.lightLavender,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primaryPurple,
                    child: Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "¡Hola, ${SesionActual.nombre}!",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _totalMascotasNube != null
                              ? "Tienes $_totalMascotasNube mascotas registradas en LilaPet"
                              : "Consultando mascotas en LilaPet...",
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.primaryPurple),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Servicios Principales",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        // Accesos directos a los módulos mediante el widget reutilizable SectionCard
        SectionCard(
          title: "Mapa Vet + AR Live View",
          subtitle: "Veterinarias cercanas en 2D y navegación 3D con cámara",
          icon: Icons.view_in_ar,
          onTap: () => setState(() => _selectedIndex = 1),
        ),
        SectionCard(
          title: "Emergencias (Modo Offline)",
          subtitle:
              "Guía ilustrada de primeros auxilios disponible sin internet",
          icon: Icons.health_and_safety,
          iconColor: AppTheme.emergencyRed,
          onTap: () => setState(() => _selectedIndex = 2),
        ),
        SectionCard(
          title: "Esterilización y Pase QR",
          subtitle:
              "Agenda cita para 1, 2, 3 o +3 mascotas y obtén tu pase digital",
          icon: Icons.qr_code_2,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SterilizationScreen()),
          ),
        ),
        SectionCard(
          title: "Adopción y Comunidad",
          subtitle: "Ver mascotas en adopción, publicar o mandar solicitud",
          icon: Icons.pets,
          onTap: () => setState(() => _selectedIndex = 3),
        ),
        SectionCard(
          title: "Apoyo y Donaciones a Rescatistas",
          subtitle: "Dona desde \$50 MXN en alimento, cobijas o medicamentos",
          icon: Icons.volunteer_activism,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DonationsScreen()),
          ),
        ),
        SectionCard(
          title: "Tienda de Accesorios y Comida",
          subtitle: "Catálogo en línea, carrito y ticket digital",
          icon: Icons.shopping_bag,
          onTap: () => setState(() => _selectedIndex = 4),
        ),
      ],
    );
  }

  /// Construye el menú lateral desplegable (Drawer) con accesos adicionales,
  /// simulación de error de servidor (500) y cierre de sesión.
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryPurple),
            accountName: Text(SesionActual.nombre),
            accountEmail: Text(SesionActual.correo),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.pets, color: AppTheme.primaryPurple, size: 36),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Inicio"),
            onTap: () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 0);
              _cargarContadorMascotas();
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code),
            title: const Text("Agendar Esterilización (QR)"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SterilizationScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.volunteer_activism),
            title: const Text("Donaciones a Rescatistas"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DonationsScreen()),
              );
            },
          ),
          // Opción para probar la pantalla de estado obligatorio ante error 500
          ListTile(
            leading: const Icon(Icons.error_outline),
            title: const Text("Simular Error de Servidor (500)"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => Scaffold(
                    appBar: AppBar(title: const Text("Estado del Sistema")),
                    body: StatusViews.serverError(
                        onRetry: () => Navigator.pop(ctx)),
                  ),
                ),
              );
            },
          ),
          const Divider(),
          // Cierra la sesión actual y limpia todo el historial de navegación hacia el Login
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.emergencyRed),
            title: const Text("Cerrar Sesión",
                style: TextStyle(color: AppTheme.emergencyRed)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}