import 'package:flutter/material.dart';
import '../models/contacto.dart';
import '../services/contacto_service.dart'; // Conectamos con  nueva API
import '../exceptions/app_exceptions.dart'; // Mantenemos la seguridad

/// Gestor de estado para la entidad [Contacto].
/// Ahora actúa como intermediario entre la API remota y la interfaz gráfica.
class ContactoProvider extends ChangeNotifier {  
  List<Contacto> _contactos = [];
  bool _isLoading = true;

  List<Contacto> get contactos => _contactos;  
  bool get isLoading => _isLoading;

  ContactoProvider() {
    cargarContactos();
  }

  ///Validacion de negocio (RegEx) antes de enviar datos al servidor
  void _validarContacto(Contacto contacto){
    if(contacto.nombre.trim().isEmpty){
      throw ValidacionException('El nombre es obligatorio');
    }
    final telefonoLimpiado = contacto.telefono.trim();
    if (telefonoLimpiado.length < 8){
      throw ValidacionException('El telefono debe tener al menos 8 digitos');
    }
    final regexNumeros = RegExp(r'^[0-9]+$');
    if (!regexNumeros.hasMatch(telefonoLimpiado)){
      throw ValidacionException('El telefono solo debe contener numeros');
    }
  }

  /// Recupera todos los contactos desde la API MySQL
  Future<void> cargarContactos() async {
    _isLoading = true;
    notifyListeners(); // Avisa a la UI que muestre el indicador de carga

    try {
      _contactos = await ContactoService.getContactos();
    } catch (e) {
      print('Error al cargar contactos desde el servidor: $e');
    } finally {
      _isLoading = false;
      notifyListeners(); // Avisa a la UI que el proceso terminó y ya hay datos
    }
  }

  /// Filtra la lista de contactos localmente (ya que la API basica no tiene endpoint de busqueda)
  Future<void> buscarContactos(String query) async {
    if (query.isEmpty) {
      await cargarContactos();
      return;
    }
    final lowercaseQuery = query.toLowerCase();
    _contactos = _contactos.where((c){
      return c.nombre.toLowerCase().contains(lowercaseQuery) ||
             c.telefono.contains(query);
    }).toList();
    notifyListeners();
  }

  /// Inserta un nuevo [Contacto] en MySQL y refresca la lista
  Future<void> agregarContacto(Contacto contacto) async {
    try{
      _validarContacto(contacto);
      await ContactoService.insertContacto(contacto);
      await cargarContactos(); // Recarga la lista para reflejar el cambio
    }catch (e){
      if (e is ValidacionException) rethrow;
      throw BaseDatosException('Error de red al guardar: $e');
    }
  }

/// Simula la transacción masiva enviando los contactos uno por uno a la API.
  Future<void> agregarMultiplesContactos(List<Contacto> nuevosContactos) async {
    try{  
      for(var contacto in nuevosContactos){
        _validarContacto(contacto);
        await ContactoService.insertContacto(contacto);
      }
      await cargarContactos();
    }catch (e){
      if (e is ValidacionException) rethrow;
      throw BaseDatosException('Error de red al guardar el lote: $e');
    }
  }

  /// Actualiza la información de un [Contacto] en MySQL
  Future<void> actualizarContacto(Contacto contacto) async {
    try{
      _validarContacto(contacto);
      await ContactoService.updateContacto(contacto);
      await cargarContactos();
    }catch (e){
      if (e is ValidacionException) rethrow;
      throw BaseDatosException('Error de red al actualizar: $e');
    }
  }

  /// Elimina un registro de contacto en MySQL basandose en su [id]
  Future<void> eliminarContacto(int id) async {
    try {
      await ContactoService.deleteContacto(id);
      await cargarContactos();
    } catch (e){
      throw BaseDatosException('Error de red al eliminar: $e');
    }
  }
}