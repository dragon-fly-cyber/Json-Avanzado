import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import 'pages/lista_contactos_page.dart';
import 'providers/contacto_provider.dart'; 

/// Punto de entrada principal de la aplicación.
void main() async {
  // Asegura que los bindings del framework estén inicializados antes de ejecutar la app,
  // necesario para operaciones asíncronas antes de runApp (como la base de datos local).
  WidgetsFlutterBinding.ensureInitialized(); 
  
  runApp(
    // MultiProvider permite inyectar múltiples gestores de estado en el árbol de widgets.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ContactoProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

/// Widget raíz que configura el tema global de la aplicación y define la pantalla inicial.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Contactos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const ListaContactosPage(),
    );
  }
}