import 'package:flutter/material.dart';
import '../services/lilapet_services.dart';
import '../services/sesion_actual.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _lilaPetServices = LilaPetServices();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _acceptTerms = false;
  bool _registrando = false;

  final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  String? get _nameError =>
      _nameController.text.isNotEmpty && _nameController.text.trim().length < 3
          ? "Ingresa un nombre válido"
          : null;

  String? get _emailError =>
      _emailController.text.isNotEmpty && !_emailRegex.hasMatch(_emailController.text)
          ? "Correo electrónico inválido"
          : null;

  String? get _passError =>
      _passController.text.isNotEmpty && _passController.text.length < 8
          ? "Mínimo 8 caracteres"
          : null;

  String? get _confirmError =>
      _confirmPassController.text.isNotEmpty &&
              _confirmPassController.text != _passController.text
          ? "Las contraseñas no coinciden"
          : null;

  bool get _canRegister =>
      _nameController.text.trim().length >= 3 &&
      _emailRegex.hasMatch(_emailController.text) &&
      _passController.text.length >= 8 &&
      _confirmPassController.text == _passController.text &&
      _acceptTerms;

  Future _registrarCuenta() async {
    setState(() => _registrando = true);
    final nombre = _nameController.text.trim();
    final correo = _emailController.text.trim();

    try {
      final existente = await _lilaPetServices.verificarUsuario(correo);
      if (existente != null) {
        if (!mounted) return;
        setState(() => _registrando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Ese correo ya está registrado. Inicia sesión."),
            backgroundColor: AppTheme.emergencyRed,
          ),
        );
        return;
      }

      await _lilaPetServices.registrarUsuario(
        nombre: nombre,
        correo: correo,
        contrasena: _passController.text.trim(),
      );

      final nuevoUsuario = await _lilaPetServices.verificarUsuario(correo);
      if (nuevoUsuario != null) {
        SesionActual.iniciarSesion(
          id: nuevoUsuario['id'] as String,
          nombreUsuario: nuevoUsuario['nombre'] as String,
          correoUsuario: nuevoUsuario['correo'] as String,
        );
      }

      if (!mounted) return;
      setState(() => _registrando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("¡Cuenta de $nombre creada en Supabase!"),
          backgroundColor: Colors.green.shade700,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _registrando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al registrar usuario en Supabase: $e"),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Crear Cuenta")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: "Nombre completo",
                prefixIcon: const Icon(Icons.person_outline),
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(Icons.email_outlined),
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passController,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: "Contraseña (mín. 8 caracteres)",
                prefixIcon: const Icon(Icons.lock_outline),
                errorText: _passError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPassController,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: "Confirmar Contraseña",
                prefixIcon: const Icon(Icons.lock_reset),
                errorText: _confirmError,
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _acceptTerms,
              onChanged: (val) => setState(() => _acceptTerms = val ?? false),
              title: const Text("Aceptar Términos y Condiciones de LilaPet"),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: _registrando ? "Creando Cuenta..." : "Registrarse",
              onPressed: (_canRegister && !_registrando) ? _registrarCuenta : null,
            ),
          ],
        ),
      ),
    );
  }
}