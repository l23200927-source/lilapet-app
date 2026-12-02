import 'package:flutter/material.dart';
import '../services/lilapet_services.dart';
import '../services/sesion_actual.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _lilaPetServices = LilaPetServices();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();

  String? _emailError;
  String? _passwordError;
  bool _obscurePassword = true;
  bool _cargando = false;

  final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus) {
        _validateEmail(_emailController.text);
      }
    });
  }

  void _validateEmail(String value) {
    setState(() {
      if (value.isEmpty) {
        _emailError = "El correo electrónico es obligatorio";
      } else if (!_emailRegex.hasMatch(value)) {
        _emailError = "Formato de correo inválido (ej. usuario@dominio.com)";
      } else {
        _emailError = null;
      }
    });
  }

  void _validatePassword(String value) {
    setState(() {
      if (value.length < 8) {
        _passwordError = "La contraseña debe tener al menos 8 caracteres";
      } else {
        _passwordError = null;
      }
    });
  }

  bool get _isFormValid =>
      _emailRegex.hasMatch(_emailController.text) &&
      _passwordController.text.length >= 8;

  Future _iniciarSesion() async {
    setState(() => _cargando = true);
    final correo = _emailController.text.trim();
    final contrasena = _passwordController.text.trim();

    try {
      final usuario = await _lilaPetServices.verificarUsuario(correo);
      if (!mounted) return;
      setState(() => _cargando = false);

      if (usuario != null) {
        if (usuario['contrasena'] != null && usuario['contrasena'] != contrasena) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Contraseña incorrecta. Verifica tus datos."),
              backgroundColor: AppTheme.emergencyRed,
            ),
          );
          return;
        }

        SesionActual.iniciarSesion(
          id: usuario['id'] as String,
          nombreUsuario: usuario['nombre'] as String,
          correoUsuario: usuario['correo'] as String,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("¡Bienvenido de nuevo, ${usuario['nombre']}!"),
            backgroundColor: Colors.green.shade700,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Este correo no está registrado en Supabase. Crea una cuenta primero."),
            backgroundColor: AppTheme.emergencyRed,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al conectar con Supabase: $e"),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.pets, size: 64, color: AppTheme.primaryPurple),
              const SizedBox(height: 12),
              const Text(
                "Bienvenido a LilaPet",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Inicia sesión para gestionar el cuidado de tus mascotas",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: "Correo electrónico",
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onChanged: _validatePassword,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Se envió un enlace de recuperación a tu correo."),
                      ),
                    );
                  },
                  child: const Text("Recuperar contraseña"),
                ),
              ),
              const SizedBox(height: 16),

              CustomButton(
                text: _cargando ? "Verificando..." : "Iniciar Sesión",
                onPressed: (_isFormValid && !_cargando) ? _iniciarSesion : null,
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("¿No tienes cuenta?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: const Text("Crear cuenta"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}