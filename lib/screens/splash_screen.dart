// Archivo: lib/screens/splash_screen.dart
// Proyecto: LilaPet - Evaluación Tema 3

import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

/// Pantalla inicial (Splash Screen): presenta la identidad visual de LilaPet
/// con una animación de escala sobre el logotipo y redirige automáticamente
/// al Onboarding después de 10 segundos.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Controlador y curva de animación para el efecto de crecimiento del logotipo
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Inicializa la animación de 1.2 segundos con rebote suave (easeOutBack)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

    // Temporizador exacto de 10 segundos hacia Onboarding (versión completa)
    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        // Reemplaza la pantalla actual para impedir regresar al Splash con el botón atrás
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    // Libera el controlador de animación al destruir la pantalla
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Imagen de fondo desde assets/images/fondo_splash.jpg
          Image.asset(
            'assets/images/fondo_splash.jpg',
            fit: BoxFit.cover,
          ),

          // 2. Capa morada semitransparente para mejorar el contraste del logo
          Container(
            color: AppTheme.primaryPurple.withValues(alpha: 0.72),
          ),

          // 3. Logo animado de LilaPet centrado
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pets,
                      size: 80,
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "LilaPet",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Cuidado integral para tus mascotas",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}