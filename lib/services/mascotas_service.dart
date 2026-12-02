import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mascota_model.dart';
import 'sesion_actual.dart';

/// Servicio encargado exclusivamente de la comunicación CRUD y Storage con Supabase
/// para la entidad 'mascotas', manteniendo la UI desacoplada de la base de datos.
class MascotasService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// ID dinámico del usuario autenticado en la sesión actual.
  static String get usuarioActualId => SesionActual.usuarioId;

  /// STORAGE: Sube los bytes de una foto a Supabase Storage y devuelve su URL pública.
  Future<String> subirFotoMascota(Uint8List bytes, String nombreArchivo) async {
    final ruta = 'mascotas/${DateTime.now().millisecondsSinceEpoch}_$nombreArchivo';

    await _supabase.storage.from('mascotas_fotos').uploadBinary(
          ruta,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
        );

    return _supabase.storage.from('mascotas_fotos').getPublicUrl(ruta);
  }

  /// READ (Consultar): Obtiene las mascotas del usuario actual ordenadas por fecha.
  Future<List<Mascota>> obtenerMisMascotas() async {
    final response = await _supabase
        .from('mascotas')
        .select()
        .eq('usuario_id', usuarioActualId)
        .eq('estado_adopcion', 'Con dueño')
        .order('creado_en', ascending: true);

    return (response as List)
        .map((item) => Mascota.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// READ (Consultar disponibles para adopción).
  Future<List<Mascota>> obtenerMascotasEnAdopcion() async {
    final response = await _supabase
        .from('mascotas')
        .select()
        .eq('estado_adopcion', 'Disponible')
        .order('creado_en', ascending: false);

    return (response as List)
        .map((item) => Mascota.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// CREATE (Crear): Inserta una nueva mascota en Supabase.
  Future<void> crearMascota(Mascota mascota) async {
    await _supabase.from('mascotas').insert(mascota.toJson());
  }

  /// UPDATE (Editar): Actualiza los datos de una mascota existente por su [id].
  Future<void> actualizarMascota(String id, Mascota mascota) async {
    await _supabase
        .from('mascotas')
        .update(mascota.toJson())
        .eq('id', id);
  }

  /// DELETE (Eliminar): Borra el registro de una mascota por su [id].
  Future<void> eliminarMascota(String id) async {
    await _supabase.from('mascotas').delete().eq('id', id);
  }
}