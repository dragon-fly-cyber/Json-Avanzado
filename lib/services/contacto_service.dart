import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contacto.dart';

class ContactoService {
  static const String baseUrl = "http://192.168.8.23/flutter_api"; 

  static Future<List<Contacto>> getContactos() async { 
    final response = await http.get(Uri.parse("$baseUrl/get_contactos.php")); 
    final data = json.decode(response.body) as List; 
    return data.map((e) => Contacto.fromJson(e)).toList(); 
  }

  static Future<void> insertContacto(Contacto c) async { 
    await http.post( 
      Uri.parse("$baseUrl/insert_contacto.php"), 
      headers: {
        'Content-Type': 'application/json', 
      },
      body: json.encode(c.toJson()), 
    );
  }

  static Future<void> updateContacto(Contacto c) async {
    await http.post(
      Uri.parse("$baseUrl/update_contacto.php"),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(c.toJson()), 
    );
  }

  static Future<void> deleteContacto(int id) async { 
    await http.post( 
      Uri.parse("$baseUrl/delete_contacto.php"), 
      headers: {
        'Content-Type': 'application/json', // <--- Agregado
      },
      body: json.encode({'id': id.toString()}), // <--- Agregado json.encode
    );
  }
}