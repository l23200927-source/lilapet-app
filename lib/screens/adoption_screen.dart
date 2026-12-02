import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/mascota_model.dart';
import '../services/lilapet_services.dart';
import '../services/mascotas_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

/// Pantalla de Adopción y Comunidad conectada a Supabase:
/// muestra mascotas con estado 'Disponible' con sus fotos reales,
/// permite publicar nuevas con foto desde galería y registrar solicitudes de adopción.
class AdoptionScreen extends StatefulWidget {
  const AdoptionScreen({super.key});

  @override
  State<AdoptionScreen> createState() => _AdoptionScreenState();
}

class _AdoptionScreenState extends State<AdoptionScreen> {
  final _mascotasService = MascotasService();
  final _lilaPetServices = LilaPetServices();

  List<Mascota> _disponibles = [];
  bool _cargando = true;
  String? _error;

  // Controladores Tab 2 (Publicar)
  final _pubNombreCtrl = TextEditingController();
  final _pubRazaCtrl = TextEditingController();
  final _pubEdadCtrl = TextEditingController();
  final _pubDescripcionCtrl = TextEditingController();
  final _pubRefugioCtrl = TextEditingController();
  String _pubEspecie = 'Perro';
  Uint8List? _pubImagenBytes;
  String? _pubNombreArchivo;
  bool _publicando = false;

  // Controladores Tab 3 (Solicitud)
  String? _mascotaSeleccionadaId;
  final _solTelefonoCtrl = TextEditingController();
  final _solMotivoCtrl = TextEditingController();
  bool _enviandoSolicitud = false;

  @override
  void initState() {
    super.initState();
    _cargarDisponibles();
  }

  @override
  void dispose() {
    _pubNombreCtrl.dispose();
    _pubRazaCtrl.dispose();
    _pubEdadCtrl.dispose();
    _pubDescripcionCtrl.dispose();
    _pubRefugioCtrl.dispose();
    _solTelefonoCtrl.dispose();
    _solMotivoCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarDisponibles() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final lista = await _mascotasService.obtenerMascotasEnAdopcion();
      if (!mounted) return;
      setState(() {
        _disponibles = lista;
        if (_disponibles.isNotEmpty) {
          _mascotaSeleccionadaId = _disponibles.first.id;
        } else {
          _mascotaSeleccionadaId = null;
        }
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error al cargar mascotas en adopción: $e';
        _cargando = false;
      });
    }
  }

  /// Widget híbrido: carga fotos locales (assets/images/...) o fotos subidas a Supabase Storage (http...).
  Widget _construirImagenMascota(String? rutaImagen) {
    if (rutaImagen == null || rutaImagen.isEmpty) {
      return Container(
        width: 85,
        height: 85,
        decoration: BoxDecoration(
          color: AppTheme.lightLavender,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.pets, size: 40, color: AppTheme.primaryPurple),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: rutaImagen.startsWith('http')
          ? Image.network(
              rutaImagen,
              width: 85,
              height: 85,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 85,
                height: 85,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            )
          : Image.asset(
              rutaImagen,
              width: 85,
              height: 85,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 85,
                height: 85,
                color: Colors.grey.shade200,
                child: const Icon(Icons.pets, color: AppTheme.primaryPurple),
              ),
            ),
    );
  }

  Future<void> _seleccionarFotoPublicacion() async {
    final picker = ImagePicker();
    final foto = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (foto != null) {
      final bytes = await foto.readAsBytes();
      setState(() {
        _pubImagenBytes = bytes;
        _pubNombreArchivo = foto.name;
      });
    }
  }

  Future<void> _publicarEnAdopcion() async {
    if (_pubNombreCtrl.text.trim().isEmpty || _pubEdadCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa al menos el nombre y la edad en meses.')),
      );
      return;
    }

    final edad = int.tryParse(_pubEdadCtrl.text.trim()) ?? 6;
    setState(() => _publicando = true);

    try {
      String? urlFoto;
      if (_pubImagenBytes != null && _pubNombreArchivo != null) {
        urlFoto = await _mascotasService.subirFotoMascota(
          _pubImagenBytes!,
          _pubNombreArchivo!,
        );
      }

      final nueva = Mascota(
        usuarioId: MascotasService.usuarioActualId,
        nombre: _pubNombreCtrl.text.trim(),
        especie: _pubEspecie,
        raza: _pubRazaCtrl.text.trim().isEmpty ? 'Mestizo' : _pubRazaCtrl.text.trim(),
        edadMeses: edad,
        esterilizado: true,
        estadoAdopcion: 'Disponible',
        descripcion: _pubDescripcionCtrl.text.trim().isEmpty
            ? 'Lista para encontrar un hogar responsable.'
            : _pubDescripcionCtrl.text.trim(),
        refugio: _pubRefugioCtrl.text.trim().isEmpty
            ? 'Rescatista Independiente'
            : _pubRefugioCtrl.text.trim(),
        imagenUrl: urlFoto,
      );

      await _mascotasService.crearMascota(nueva);
      if (!mounted) return;

      _pubNombreCtrl.clear();
      _pubRazaCtrl.clear();
      _pubEdadCtrl.clear();
      _pubDescripcionCtrl.clear();
      _pubRefugioCtrl.clear();
      setState(() {
        _pubImagenBytes = null;
        _pubNombreArchivo = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Publicación guardada en Supabase.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      _cargarDisponibles();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al publicar: $e'),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _publicando = false);
    }
  }

  Future<void> _enviarSolicitud() async {
    if (_mascotaSeleccionadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay mascotas disponibles para seleccionar.')),
      );
      return;
    }

    setState(() => _enviandoSolicitud = true);

    try {
      await _lilaPetServices.solicitarAdopcion(_mascotaSeleccionadaId!);
      if (!mounted) return;

      _solTelefonoCtrl.clear();
      _solMotivoCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('¡Adopción registrada en Supabase! La mascota ahora es tuya.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      _cargarDisponibles();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al enviar solicitud: $e'),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _enviandoSolicitud = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelColor: AppTheme.primaryPurple,
            indicatorColor: AppTheme.primaryPurple,
            tabs: [
              Tab(text: "En Adopción"),
              Tab(text: "Publicar"),
              Tab(text: "Solicitud"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Ver mascotas en adopción obtenidas en vivo desde Supabase
                _buildTabDisponibles(),

                // Tab 2: Formulario para publicar una nueva mascota con foto en Supabase
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Selector de fotografía
                      GestureDetector(
                        onTap: _publicando ? null : _seleccionarFotoPublicacion,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.lightLavender,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppTheme.primaryPurple.withOpacity(0.4),
                            ),
                          ),
                          child: _pubImagenBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.memory(
                                    _pubImagenBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo,
                                      color: AppTheme.primaryPurple,
                                      size: 28,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Subir foto",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.primaryPurple,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _pubNombreCtrl,
                        decoration: const InputDecoration(labelText: "Nombre de la mascota *"),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _pubEspecie,
                        decoration: const InputDecoration(labelText: "Especie"),
                        items: const [
                          DropdownMenuItem(value: 'Perro', child: Text('Perro')),
                          DropdownMenuItem(value: 'Gato', child: Text('Gato')),
                          DropdownMenuItem(value: 'Otro', child: Text('Otro')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _pubEspecie = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pubRazaCtrl,
                        decoration: const InputDecoration(labelText: "Raza (ej. Mestizo, Criollo)"),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pubEdadCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Edad aproximada en meses *"),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pubRefugioCtrl,
                        decoration: const InputDecoration(
                          labelText: "Refugio o rescatista (ej. Albergue Patitas Felices)",
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pubDescripcionCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Estado de salud y descripción",
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: _publicando ? "Publicando..." : "Publicar en Adopción",
                        icon: Icons.publish,
                        onPressed: _publicando ? () {} : _publicarEnAdopcion,
                      ),
                    ],
                  ),
                ),

                // Tab 3: Formulario para adoptar una mascota disponible en Supabase
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_disponibles.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text("Por el momento no hay mascotas disponibles en adopción."),
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: _mascotaSeleccionadaId,
                          decoration: const InputDecoration(labelText: "Mascota de interés"),
                          items: _disponibles
                              .map((m) => DropdownMenuItem(
                                    value: m.id,
                                    child: Text("${m.nombre} (${m.especie} • ${m.raza})"),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _mascotaSeleccionadaId = v),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _solTelefonoCtrl,
                        decoration: const InputDecoration(labelText: "Teléfono de contacto"),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _solMotivoCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Motivo y espacio disponible en casa",
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: _enviandoSolicitud
                            ? "Enviando..."
                            : "Mandar Solicitud de Adopción",
                        icon: Icons.send,
                        onPressed: _enviandoSolicitud ? () {} : _enviarSolicitud,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabDisponibles() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryPurple),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _cargarDisponibles,
              child: const Text("Reintentar"),
            ),
          ],
        ),
      );
    }

    if (_disponibles.isEmpty) {
      return const Center(
        child: Text("No hay mascotas disponibles para adopción en este momento."),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarDisponibles,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _disponibles.length,
        itemBuilder: (context, index) {
          final pet = _disponibles[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppTheme.lightLavender,
                              child: Icon(Icons.pets, color: AppTheme.primaryPurple),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pet.nombre,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text("${pet.especie} • ${pet.raza} • ${pet.edadTexto}"),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          pet.descripcion ??
                              "Raza: ${pet.raza} • ${pet.esterilizado ? 'Esterilizado' : 'Pendiente esterilización'}",
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Publicado por: ${pet.refugio ?? 'Comunidad LilaPet'}",
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _construirImagenMascota(pet.imagenUrl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}