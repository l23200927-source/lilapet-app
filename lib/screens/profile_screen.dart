import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/mascota_model.dart';
import '../services/mascotas_service.dart';
import '../services/sesion_actual.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';

/// Pantalla de Perfil de Usuario y Mascotas: muestra los datos del tutor activo,
/// el carnet individual conectado en tiempo real a Supabase (CRUD completo + fotos)
/// y los ajustes generales de la cuenta.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _mascotasService = MascotasService();

  // Estados de los interruptores de configuración de la cuenta
  bool _pushNotifications = true;
  bool _offlineCache = true;

  // Lista dinámica consumida desde Supabase
  List<Mascota> _mascotas = [];
  bool _cargando = true;
  String? _errorMensaje;

  @override
  void initState() {
    super.initState();
    _cargarMascotasDesdeSupabase();
  }

  /// READ (Consultar): Obtiene las mascotas reales del tutor desde Supabase.
  Future<void> _cargarMascotasDesdeSupabase() async {
    setState(() {
      _cargando = true;
      _errorMensaje = null;
    });

    try {
      final lista = await _mascotasService.obtenerMisMascotas();
      if (!mounted) return;
      setState(() {
        _mascotas = lista;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMensaje = "Error al consultar mascotas: $e";
        _cargando = false;
      });
    }
  }

  /// Widget híbrido: muestra fotos locales (assets) o fotos subidas a Supabase Storage (http).
  Widget _construirImagenMascota(String? rutaImagen) {
    if (rutaImagen == null || rutaImagen.isEmpty) {
      return Container(
        width: 85,
        height: 85,
        decoration: BoxDecoration(
          color: AppTheme.primaryPurple.withOpacity(0.1),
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

  /// CREATE / UPDATE: Despliega un cuadro de diálogo (AlertDialog) con validaciones
  /// y selector de imagen para registrar una nueva mascota o editar una existente.
  void _mostrarDialogoMascota({Mascota? mascotaExistente}) {
    final esEdicion = mascotaExistente != null;
    final formKey = GlobalKey<FormState>();

    final nombreCtrl = TextEditingController(text: mascotaExistente?.nombre ?? "");
    final edadAniosCtrl = TextEditingController(
      text: mascotaExistente != null
          ? (mascotaExistente.edadMeses ~/ 12).toString()
          : "",
    );
    final vacunasCtrl = TextEditingController(
      text: mascotaExistente?.vacunas ?? "",
    );
    final desparasitacionCtrl = TextEditingController(
      text: mascotaExistente?.desparasitacion ?? "",
    );
    final tratamientoCtrl = TextEditingController(
      text: mascotaExistente?.tratamiento ?? "Ninguno activo",
    );

    String especieSeleccionada = mascotaExistente?.especie ?? "Gato";
    bool esterilizado = mascotaExistente?.esterilizado ?? false;
    Uint8List? nuevaImagenBytes;
    String? nuevoNombreArchivo;
    bool guardando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(esEdicion ? "Editar Carnet" : "Agregar Nueva Mascota"),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Selector de fotografía desde galería/archivos
                      GestureDetector(
                        onTap: guardando
                            ? null
                            : () async {
                                final picker = ImagePicker();
                                final foto = await picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 75,
                                );
                                if (foto != null) {
                                  final bytes = await foto.readAsBytes();
                                  setDialogState(() {
                                    nuevaImagenBytes = bytes;
                                    nuevoNombreArchivo = foto.name;
                                  });
                                }
                              },
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryPurple.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppTheme.primaryPurple.withOpacity(0.4),
                            ),
                          ),
                          child: nuevaImagenBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.memory(
                                    nuevaImagenBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : (mascotaExistente?.imagenUrl != null &&
                                      mascotaExistente!.imagenUrl!.isNotEmpty)
                                  ? _construirImagenMascota(
                                      mascotaExistente.imagenUrl,
                                    )
                                  : const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo,
                                          color: AppTheme.primaryPurple,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Subir foto",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.primaryPurple,
                                          ),
                                        ),
                                      ],
                                    ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: "Nombre (ej. Rata) *",
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "El nombre es obligatorio"
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: especieSeleccionada,
                              decoration: const InputDecoration(
                                labelText: "Especie *",
                              ),
                              items: const [
                                DropdownMenuItem(value: "Gato", child: Text("Gato")),
                                DropdownMenuItem(value: "Perro", child: Text("Perro")),
                                DropdownMenuItem(value: "Otro", child: Text("Otro")),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() => especieSeleccionada = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: edadAniosCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "Edad (años) *",
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Requerido";
                                }
                                final n = int.tryParse(v.trim());
                                if (n == null || n < 0) {
                                  return "Número válido";
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: vacunasCtrl,
                        decoration: const InputDecoration(
                          labelText: "Vacunas (ej. Triple Felina al día) *",
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "Las vacunas son obligatorias"
                            : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: desparasitacionCtrl,
                        decoration: const InputDecoration(
                          labelText: "Desparasitación (ej. 15/08/2026) *",
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "La desparasitación es obligatoria"
                            : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: tratamientoCtrl,
                        decoration: const InputDecoration(
                          labelText: "Tratamiento (ej. Ninguno activo)",
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text("¿Esterilización realizada?"),
                        value: esterilizado,
                        activeColor: AppTheme.primaryPurple,
                        onChanged: (val) => setDialogState(() => esterilizado = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: guardando ? null : () => Navigator.pop(dialogContext),
                  child: const Text("Cancelar"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                  ),
                  onPressed: guardando
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => guardando = true);

                          try {
                            String? urlImagenFinal = mascotaExistente?.imagenUrl;

                            // Si seleccionó una foto nueva, subirla primero a Storage
                            if (nuevaImagenBytes != null && nuevoNombreArchivo != null) {
                              urlImagenFinal = await _mascotasService.subirFotoMascota(
                                nuevaImagenBytes!,
                                nuevoNombreArchivo!,
                              );
                            }

                            final anios = int.parse(edadAniosCtrl.text.trim());

                            final nuevaMascota = Mascota(
                              id: mascotaExistente?.id,
                              usuarioId: MascotasService.usuarioActualId,
                              nombre: nombreCtrl.text.trim(),
                              especie: especieSeleccionada,
                              raza: mascotaExistente?.raza ?? "Doméstico",
                              edadMeses: anios * 12,
                              vacunas: vacunasCtrl.text.trim(),
                              desparasitacion: desparasitacionCtrl.text.trim(),
                              esterilizado: esterilizado,
                              tratamiento: tratamientoCtrl.text.trim().isEmpty
                                  ? "Ninguno activo"
                                  : tratamientoCtrl.text.trim(),
                              estadoAdopcion: "Con dueño",
                              imagenUrl: urlImagenFinal,
                            );

                            if (esEdicion) {
                              await _mascotasService.actualizarMascota(
                                mascotaExistente.id!,
                                nuevaMascota,
                              );
                            } else {
                              await _mascotasService.crearMascota(nuevaMascota);
                            }

                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  esEdicion
                                      ? "Carnet actualizado en Supabase"
                                      : "Mascota guardada en Supabase",
                                ),
                                backgroundColor: Colors.green.shade700,
                              ),
                            );
                            _cargarMascotasDesdeSupabase();
                          } catch (e) {
                            setDialogState(() => guardando = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Error al guardar: $e"),
                                backgroundColor: AppTheme.emergencyRed,
                              ),
                            );
                          }
                        },
                  child: guardando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          esEdicion ? "Actualizar" : "Guardar",
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// DELETE: Solicita confirmación mediante AlertDialog antes de eliminar en Supabase.
  Future<void> _confirmarEliminarMascota(Mascota mascota) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Eliminar Mascota"),
        content: Text(
          "¿Estás seguro de eliminar a ${mascota.nombre}? Esta acción no se puede deshacer.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true || mascota.id == null) return;

    try {
      await _mascotasService.eliminarMascota(mascota.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${mascota.nombre} fue eliminado de Supabase"),
          backgroundColor: Colors.green.shade700,
        ),
      );
      _cargarMascotasDesdeSupabase();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al eliminar: $e"),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Tarjeta superior con información del tutor y contador dinámico desde Supabase
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppTheme.primaryPurple,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              SesionActual.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(SesionActual.correo),
            trailing: Chip(label: Text("${_mascotas.length} Mascotas")),
          ),
        ),
        const SizedBox(height: 16),

        // Encabezado de la sección de carnets médicos con botón de alta rápida
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                "Carnet Individual de Mascotas",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              tooltip: "Recargar desde Supabase",
              onPressed: _cargarMascotasDesdeSupabase,
              icon: const Icon(Icons.refresh, color: AppTheme.primaryPurple),
            ),
            TextButton.icon(
              onPressed: () => _mostrarDialogoMascota(),
              icon: const Icon(Icons.add_circle, color: AppTheme.primaryPurple),
              label: const Text(
                "Agregar",
                style: TextStyle(color: AppTheme.primaryPurple),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Estados UX: Carga, Error, Vacío o Listado dinámico desde Supabase
        if (_cargando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryPurple),
            ),
          )
        else if (_errorMensaje != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(_errorMensaje!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _cargarMascotasDesdeSupabase,
                    child: const Text("Reintentar"),
                  ),
                ],
              ),
            ),
          )
        else if (_mascotas.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.pets, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text(
                    "No hay mascotas registradas aún",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Presiona 'Agregar' para registrar tu primera mascota en la nube.",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ..._mascotas.map((mascota) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${mascota.nombre} (${mascota.especie} • ${mascota.edadTexto})",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Divider(),
                              Text("• Vacunas: ${mascota.vacunas}"),
                              Text("• Desparasitación: ${mascota.desparasitacion}"),
                              Text("• Esterilización: ${mascota.esterilizacionTexto}"),
                              Text("• Tratamiento: ${mascota.tratamiento}"),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _construirImagenMascota(mascota.imagenUrl),
                      ],
                    ),
                    const Divider(),
                    // Botones CRUD de Editar y Eliminar por cada mascota
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              _mostrarDialogoMascota(mascotaExistente: mascota),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text("Editar"),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _confirmarEliminarMascota(mascota),
                          icon: const Icon(
                            Icons.delete,
                            size: 18,
                            color: AppTheme.emergencyRed,
                          ),
                          label: const Text(
                            "Eliminar",
                            style: TextStyle(color: AppTheme.emergencyRed),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 8),
        // Sección de preferencias y sincronización local mediante SwitchListTile
        const Text(
          "Ajustes de la Cuenta",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        SwitchListTile(
          title: const Text("Notificaciones Push (Vacunas y Citas)"),
          value: _pushNotifications,
          onChanged: (v) => setState(() => _pushNotifications = v),
        ),
        SwitchListTile(
          title: const Text("Guías de Emergencia Offline descargadas"),
          value: _offlineCache,
          onChanged: (v) => setState(() => _offlineCache = v),
        ),
        const SizedBox(height: 16),
        // Botón para cerrar sesión y limpiar la pila de navegación hacia el Login
        CustomButton(
          text: "Cerrar Sesión",
          icon: Icons.logout,
          backgroundColor: AppTheme.emergencyRed,
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
      ],
    );
  }
}