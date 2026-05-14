/// Excepción lanzada cuando se rompe una regla de negocio.
/// Por ejemplo: campos vacíos, formatos inválidos o longitudes incorrectas.
class ValidacionException implements Exception {
  final String mensaje;
  
  ValidacionException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Excepción lanzada cuando ocurre un fallo crítico en la capa de persistencia (SQLite).
/// Por ejemplo: tabla inexistente, base de datos bloqueada o disco lleno.
class BaseDatosException implements Exception {
  final String mensaje;
  
  BaseDatosException(this.mensaje);

  @override
  String toString() => 'Error de Base de Datos: $mensaje';
}