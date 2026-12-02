/// Almacena en memoria los datos del usuario autenticado en la sesión actual.
class SesionActual {
  static String usuarioId = '11111111-1111-1111-1111-111111111101';
  static String nombre = 'Maritza Nadyeli Hernandez Montiel';
  static String correo = 'maritza.tutor@lilapet.mx';

  static void iniciarSesion({
    required String id,
    required String nombreUsuario,
    required String correoUsuario,
  }) {
    usuarioId = id;
    nombre = nombreUsuario;
    correo = correoUsuario;
  }
}