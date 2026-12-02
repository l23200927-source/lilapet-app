/// Modelo de datos que representa un registro de la tabla 'mascotas' en Supabase.
class Mascota {
  final String? id;
  final String usuarioId;
  final String nombre;
  final String especie;
  final String raza;
  final int edadMeses;
  final String vacunas;
  final String desparasitacion;
  final bool esterilizado;
  final String tratamiento;
  final String estadoAdopcion;
  final String? descripcion;
  final String? refugio;
  final String? imagenUrl;

  Mascota({
    this.id,
    required this.usuarioId,
    required this.nombre,
    required this.especie,
    this.raza = 'Mestizo',
    required this.edadMeses,
    this.vacunas = 'Pendientes',
    this.desparasitacion = 'Sin registro',
    required this.esterilizado,
    this.tratamiento = 'Ninguno activo',
    this.estadoAdopcion = 'Con dueño',
    this.descripcion,
    this.refugio,
    this.imagenUrl,
  });

  /// Convierte un mapa JSON recibido de Supabase en una instancia de [Mascota].
  factory Mascota.fromJson(Map<String, dynamic> json) {
    return Mascota(
      id: json['id'] as String?,
      usuarioId: json['usuario_id'] as String,
      nombre: json['nombre'] as String,
      especie: json['especie'] as String,
      raza: json['raza'] as String? ?? 'Mestizo',
      edadMeses: (json['edad_meses'] as num?)?.toInt() ?? 1,
      vacunas: json['vacunas'] as String? ?? 'Pendientes',
      desparasitacion: json['desparasitacion'] as String? ?? 'Sin registro',
      esterilizado: json['esterilizado'] as bool? ?? false,
      tratamiento: json['tratamiento'] as String? ?? 'Ninguno activo',
      estadoAdopcion: json['estado_adopcion'] as String? ?? 'Con dueño',
      descripcion: json['descripcion'] as String?,
      refugio: json['refugio'] as String?,
      imagenUrl: json['imagen_url'] as String?,
    );
  }

  /// Convierte la instancia de [Mascota] en un mapa JSON para enviar a Supabase.
  Map<String, dynamic> toJson() {
    return {
      'usuario_id': usuarioId,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad_meses': edadMeses,
      'vacunas': vacunas,
      'desparasitacion': desparasitacion,
      'esterilizado': esterilizado,
      'tratamiento': tratamiento,
      'estado_adopcion': estadoAdopcion,
      'descripcion': descripcion,
      'refugio': refugio,
      'imagen_url': imagenUrl,
    };
  }

  /// Texto formateado para la tarjeta de Perfil (ej. "Realizada" o "Aun no")
  String get esterilizacionTexto => esterilizado ? 'Realizada' : 'Aun no';

  /// Texto formateado de edad (ej. "2 años" o "8 meses")
  String get edadTexto {
    if (edadMeses >= 12) {
      final anios = edadMeses ~/ 12;
      return '$anios ${anios == 1 ? 'año' : 'años'}';
    }
    return '$edadMeses ${edadMeses == 1 ? 'mes' : 'meses'}';
  }
}