/// Modelo de datos que representa un contacto en el sistema.
class Contacto { 
  int? id; 
  String nombre; 
  String telefono; 
 
  Contacto({ 
    this.id, 
    required this.nombre, 
    required this.telefono, 
  }); 
 
  /// Convierte la instancia actual a un [Map] en formato JSON
  /// para enviarlo por HTTP a tu servidor PHP.
  Map<String, dynamic> toJson() { 
    return { 
      'id': id?.toString() ?? '', // Lo pasamos a texto por seguridad en HTTP
      'nombre': nombre, 
      'telefono': telefono, 
    }; 
  } 
 
  /// Crea una instancia de [Contacto] a partir de un JSON 
  /// recuperado desde el servidor MySQL.
  factory Contacto.fromJson(Map<String, dynamic> json) { 
    return Contacto( 
      id: int.tryParse(json['id'].toString()), // Lo protegemos convirtiéndolo a entero
      nombre: json['nombre'], 
      telefono: json['telefono'], 
    ); 
  } 
}