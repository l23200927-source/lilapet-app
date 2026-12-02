import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';

/// Pantalla de introducción (Onboarding): presenta en un carrusel de 2 páginas
/// las funcionalidades principales de LilaPet antes de pasar al inicio de sesión.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controlador del PageView e índice para rastrear la página actual
  final PageController _pageController = PageController();
  int _currentPage = 0;

  /// Navega hacia el Login reemplazando la pantalla actual para no volver al Onboarding
  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Botón Omitir visible en pantalla 1
            Align(
              alignment: Alignment.topRight,
              child: _currentPage == 0
                  ? TextButton(
                      onPressed: _goToLogin,
                      child: const Text("Omitir", style: TextStyle(fontSize: 16)),
                    )
                  : const SizedBox(height: 48),
            ),
            // Carrusel deslizable con las 2 pantallas informativas
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  // Pantalla 1
                  _buildPage(
                    icon: Icons.explore,
                    title: "Salud, Mapa AR y Donaciones",
                    description:
                        "Ubica veterinarias en 2D y Realidad Aumentada, consulta primeros auxilios sin internet y apoya a rescatistas.",
                  ),
                  // Pantalla 2
                  _buildPage(
                    icon: Icons.favorite,
                    title: "Adopciones y Compras Rápidas",
                    description:
                        "Encuentra a tu próximo compañero, agenda campañas de esterilización con pase QR y compra alimento o accesorios.",
                  ),
                ],
              ),
            ),
            // Indicadores visuales de progreso de página
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                2,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppTheme.primaryPurple
                        : Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            // Botón dinámico inferior ("Siguiente" en página 1, "Empezar" en página 2)
            Padding(
              padding: const EdgeInsets.all(24),
              child: _currentPage == 0
                  ? CustomButton(
                      text: "Siguiente",
                      onPressed: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    )
                  : CustomButton(
                      text: "Empezar",
                      onPressed: _goToLogin,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la estructura visual reutilizable de cada página del Onboarding
  Widget _buildPage({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 75,
            backgroundColor: AppTheme.lightLavender,
            child: Icon(icon, size: 75, color: AppTheme.primaryPurple),
          ),
          const SizedBox(height: 32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}