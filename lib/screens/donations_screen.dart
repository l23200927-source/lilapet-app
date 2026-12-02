import 'package:flutter/material.dart';
import '../services/lilapet_services.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

/// Pantalla 1 del módulo de Donaciones conectada a Supabase:
/// registra cada donativo en la tabla 'donaciones' y navega al comprobante digital.
class DonationsScreen extends StatefulWidget {
  const DonationsScreen({super.key});

  @override
  State<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends State<DonationsScreen> {
  final _lilaPetServices = LilaPetServices();

  double _monto = 100;
  String _tipoDonacion = "Alimento";
  final List _tipos = ["Alimento", "Cobijas", "Medicamentos"];
  bool _guardando = false;

  Future<void> _procesarDonacion() async {
    setState(() => _guardando = true);
    final folioGenerado =
        "#DON-2026-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}";

    try {
      await _lilaPetServices.registrarDonacion(
        monto: _monto,
        causa: _tipoDonacion,
        folio: folioGenerado,
      );

      if (!mounted) return;
      setState(() => _guardando = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DonationTicketScreen(
            monto: _monto.toInt(),
            tipo: _tipoDonacion,
            folio: folioGenerado,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al registrar donación en Supabase: $e"),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Apoyo a Rescatistas")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "1. Selecciona el tipo de apoyo",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _tipos.map((tipo) {
                return ChoiceChip(
                  label: Text(tipo.toString()),
                  selected: _tipoDonacion == tipo,
                  onSelected: (_) => setState(() => _tipoDonacion = tipo.toString()),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              "2. Monto a donar: \$${_monto.toInt()} MXN (Mínimo \$50 MXN)",
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _monto,
              min: 50,
              max: 1000,
              divisions: 19,
              label: "\$${_monto.toInt()} MXN",
              activeColor: AppTheme.primaryPurple,
              onChanged: (val) => setState(() => _monto = val),
            ),
            const Spacer(),
            CustomButton(
              text: _guardando
                  ? "Registrando Donación..."
                  : "Confirmar Donación (\$${_monto.toInt()} MXN)",
              icon: Icons.volunteer_activism,
              onPressed: _guardando ? () {} : _procesarDonacion,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla 2 del flujo de Donaciones: muestra el ticket digital guardado en Supabase.
class DonationTicketScreen extends StatelessWidget {
  final int monto;
  final String tipo;
  final String folio;

  const DonationTicketScreen({
    super.key,
    required this.monto,
    required this.tipo,
    required this.folio,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Comprobante de Donación")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 16),
            const Text(
              "¡Donación Confirmada!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              "Registro guardado en Supabase",
              style: TextStyle(color: Colors.green),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(title: const Text("Folio Ticket"), trailing: Text(folio)),
                    ListTile(title: const Text("Concepto"), trailing: Text(tipo)),
                    ListTile(title: const Text("Total Donado"), trailing: Text("\$$monto MXN")),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: "Volver al Inicio",
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}