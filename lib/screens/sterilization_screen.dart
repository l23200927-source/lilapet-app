import 'package:flutter/material.dart';
import '../services/lilapet_services.dart';
import '../services/mascotas_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

/// Pantalla de Agendamiento de Esterilización y Pase QR conectada a Supabase.
class SterilizationScreen extends StatefulWidget {
  const SterilizationScreen({super.key});

  @override
  State<SterilizationScreen> createState() => _SterilizationScreenState();
}

class _SterilizationScreenState extends State<SterilizationScreen> {
  final _lilaPetServices = LilaPetServices();
  final _mascotasService = MascotasService();

  List _campanas = [];
  List _misMascotas = [];
  bool _cargando = true;
  bool _guardando = false;

  String? _campanaSeleccionadaId;
  String? _mascotaSeleccionadaId;
  String _cantidadMascotas = "1";
  String _horario = "09:00 AM";
  bool _aceptaRequisitos = false;
  final _contactoController = TextEditingController(text: "771-123-4567");

  final List _opcionesCantidad = ["1", "2", "3", "+3 (Rescatistas)"];
  final List _horarios = ["09:00 AM", "11:00 AM", "01:00 PM"];

  @override
  void initState() {
    super.initState();
    _cargarDatosIniciales();
  }

  @override
  void dispose() {
    _contactoController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatosIniciales() async {
    setState(() => _cargando = true);
    try {
      final campanas = await _lilaPetServices.obtenerCampanas();
      final mascotas = await _mascotasService.obtenerMisMascotas();
      if (!mounted) return;
      setState(() {
        _campanas = campanas;
        _misMascotas = mascotas;
        if (_campanas.isNotEmpty) {
          _campanaSeleccionadaId = _campanas.first['id'].toString();
        }
        if (_misMascotas.isNotEmpty) {
          _mascotaSeleccionadaId = _misMascotas.first.id;
        }
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar campañas: $e')),
      );
    }
  }

  Future<void> _agendarYGenerarQr() async {
    if (_campanaSeleccionadaId == null || _mascotaSeleccionadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una campaña y una mascota.')),
      );
      return;
    }

    setState(() => _guardando = true);
    final codigoQr =
        "LILAPET-QR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

    try {
      await _lilaPetServices.agendarCitaEsterilizacion(
        mascotaId: _mascotaSeleccionadaId!,
        campanaId: _campanaSeleccionadaId!,
        codigoQr: codigoQr,
      );

      if (!mounted) return;
      final campanaInfo = _campanas.firstWhere(
        (c) => c['id'].toString() == _campanaSeleccionadaId,
        orElse: () => {'titulo': 'Campaña LilaPet', 'sede': ''},
      );

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Pase Digital QR Guardado"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_2, size: 150, color: AppTheme.primaryPurple),
              const SizedBox(height: 8),
              Text(
                codigoQr,
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              Text(
                "Campaña: ${campanaInfo['titulo']} (${campanaInfo['sede']})",
                textAlign: TextAlign.center,
              ),
              Text("Mascotas: $_cantidadMascotas • Horario: $_horario"),
              const SizedBox(height: 8),
              const Text(
                "Tu cita ya quedó registrada en Supabase. Presenta este código QR en recepción.",
                style: TextStyle(fontSize: 12, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Listo"),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al registrar cita en Supabase: $e'),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Esterilización y Pase QR")),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryPurple),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "1. Clínica / Campaña Cercana (Supabase)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _campanaSeleccionadaId,
                    isExpanded: true,
                    items: _campanas.map<DropdownMenuItem<String>>((c) {
                      return DropdownMenuItem<String>(
                        value: c['id'].toString(),
                        child: Text("${c['titulo']} - ${c['sede']} (${c['fecha']})"),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _campanaSeleccionadaId = val),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "2. Selecciona tu Mascota",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _mascotaSeleccionadaId,
                    items: _misMascotas.map<DropdownMenuItem<String>>((m) {
                      return DropdownMenuItem<String>(
                        value: m.id,
                        child: Text("${m.nombre} (${m.especie})"),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _mascotaSeleccionadaId = val),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "3. Cantidad de Mascotas",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _opcionesCantidad.map((cant) {
                      return ChoiceChip(
                        label: Text(cant.toString()),
                        selected: _cantidadMascotas == cant,
                        onSelected: (_) => setState(() => _cantidadMascotas = cant.toString()),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "4. Horario Disponible",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _horarios.map((h) {
                      return ChoiceChip(
                        label: Text(h.toString()),
                        selected: _horario == h,
                        onSelected: (_) => setState(() => _horario = h.toString()),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _contactoController,
                    decoration: const InputDecoration(
                      labelText: "Teléfono de contacto",
                      prefixIcon: Icon(Icons.phone),
                    ),
                  ),
                  const SizedBox(height: 12),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _aceptaRequisitos,
                    onChanged: (v) => setState(() => _aceptaRequisitos = v ?? false),
                    title: const Text(
                      "Confirmo que mis mascotas cumplirán con el ayuno de 8 hrs y requisitos médicos.",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomButton(
                    text: _guardando ? "Registrando Cita..." : "Generar Pase Digital QR",
                    icon: Icons.qr_code_2,
                    onPressed: (_aceptaRequisitos &&
                            _contactoController.text.isNotEmpty &&
                            !_guardando)
                        ? _agendarYGenerarQr
                        : null,
                  ),
                ],
              ),
            ),
    );
  }
}