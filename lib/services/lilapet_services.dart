import 'package:supabase_flutter/supabase_flutter.dart';
import 'mascotas_service.dart';

class LilaPetServices {
  final SupabaseClient _supabase = Supabase.instance.client;
  final String _usuarioId = MascotasService.usuarioActualId;

  // 1. ESTERILIZACIÓN
  Future obtenerCampanas() async {
    final response = await _supabase
        .from('campanas_esterilizacion')
        .select()
        .order('fecha', ascending: true);
    return List.from(response);
  }

  Future obtenerMisCitas() async {
    final response = await _supabase
        .from('citas_esterilizacion')
        .select('*, mascotas(nombre), campanas_esterilizacion(titulo, sede, fecha)')
        .order('creado_en', ascending: false);
    return List.from(response);
  }

  Future agendarCitaEsterilizacion({
    required String mascotaId,
    required String campanaId,
    required String codigoQr,
  }) async {
    await _supabase.from('citas_esterilizacion').insert({
      'mascota_id': mascotaId,
      'campana_id': campanaId,
      'codigo_qr': codigoQr,
      'estado': 'Agendada',
    });
  }

  // 2. TIENDA
  Future obtenerProductosTienda() async {
    final response = await _supabase
        .from('productos_tienda')
        .select()
        .order('nombre', ascending: true);
    return List.from(response);
  }

  Future registrarPedido({
    required double total,
    required List itemsCarrito,
  }) async {
    final pedidoCreado = await _supabase
        .from('pedidos')
        .insert({
          'usuario_id': _usuarioId,
          'total': total,
        })
        .select()
        .single();

    final String pedidoId = pedidoCreado['id'].toString();

    final detalles = itemsCarrito.map((item) {
      return {
        'pedido_id': pedidoId,
        'producto_id': item['id'],
        'cantidad': item['cantidad'],
        'subtotal': item['subtotal'],
      };
    }).toList();

    await _supabase.from('pedido_detalles').insert(detalles);
  }

  // 3. DONACIONES
  Future obtenerDonaciones() async {
    final response = await _supabase
        .from('donaciones')
        .select('*, usuarios(nombre)')
        .order('fecha', ascending: false);
    return List.from(response);
  }

  Future registrarDonacion({
    required double monto,
    required String causa,
    required String folio,
  }) async {
    await _supabase.from('donaciones').insert({
      'usuario_id': _usuarioId,
      'monto': monto,
      'causa': causa,
      'folio_comprobante': folio,
    });
  }

  // 4. ADOPCIÓN
  Future solicitarAdopcion(String mascotaId) async {
    await _supabase
        .from('mascotas')
        .update({
          'estado_adopcion': 'Adoptado',
          'usuario_id': _usuarioId,
        })
        .eq('id', mascotaId);
  }

  // 5. USUARIOS
  Future verificarUsuario(String correo) async {
    final response = await _supabase
        .from('usuarios')
        .select()
        .eq('correo', correo)
        .maybeSingle();
    return response;
  }

  Future registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    await _supabase.from('usuarios').insert({
      'nombre': nombre,
      'correo': correo,
      'contrasena': contrasena,
    });
  }
}