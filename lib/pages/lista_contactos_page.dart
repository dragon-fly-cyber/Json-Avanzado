import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contacto.dart';
import '../providers/contacto_provider.dart';
import '../exceptions/app_exceptions.dart';

/// Pantalla principal que muestra la lista de contactos y permite
/// realizar operaciones CRUD interactuando con el [ContactoProvider].
class ListaContactosPage extends StatefulWidget {
  const ListaContactosPage({super.key});

  @override
  _ListaContactosPageState createState() => _ListaContactosPageState();
}

class _ListaContactosPageState extends State<ListaContactosPage> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  /// Muestra un modal con un formulario para crear o editar un contacto.
  /// Si [contactoExistente] es nulo, el formulario se abrirá en modo de creación.
  void _mostrarFormularioDialog([Contacto? contactoExistente]) {
    if (contactoExistente != null) {
      _nombreController.text = contactoExistente.nombre;
      _telefonoController.text = contactoExistente.telefono;
    } else {
      _nombreController.clear();
      _telefonoController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(contactoExistente == null ? 'Nuevo Contacto' : 'Editar Contacto'),
          content: Form(
            key: _formKey, 
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'El nombre es obligatorio';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _telefonoController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'El teléfono es obligatorio';
                    if (value.length < 8) return 'Debe tener al menos 8 dígitos';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Se ejecuta primero la validación visual básica del formulario
                if (_formKey.currentState!.validate()) {
                  final provider = context.read<ContactoProvider>();
                  
                  try {
                    if (contactoExistente == null) {
                      await provider.agregarContacto(Contacto(
                        nombre: _nombreController.text,
                        telefono: _telefonoController.text,
                      ));
                    } else {
                      contactoExistente.nombre = _nombreController.text;
                      contactoExistente.telefono = _telefonoController.text;
                      await provider.actualizarContacto(contactoExistente);
                    }

                    // Cierra el modal si la operación fue exitosa
                    if (context.mounted) Navigator.pop(context);

                  } on ValidacionException catch (e) {
                    // Manejo de reglas de negocio rotas
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('⚠️ $e'), backgroundColor: Colors.orange),
                      );
                    }
                  } on BaseDatosException catch (e) {
                    // Manejo de error crítico del sistema o base de datos
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('❌ $e'), backgroundColor: Colors.red),
                      );
                    }
                  } catch (e) {
                    // Captura de errores imprevistos
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error desconocido: $e'), backgroundColor: Colors.grey),
                      );
                    }
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escucha de manera reactiva los cambios en el estado del proveedor
    final provider = context.watch<ContactoProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Contactos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add),
            tooltip: 'Agregar contactos de prueba',
            onPressed: () async {
              final contactosDePrueba = [
                Contacto(nombre: 'Tania (Prueba)', telefono: '5551001001'),
                Contacto(nombre: 'Briseida (Prueba)', telefono: '5552002002'),
                Contacto(nombre: 'Carlos (Prueba)', telefono: '5553003003'),
              ];

              try {
                await context.read<ContactoProvider>().agregarMultiplesContactos(contactosDePrueba);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contactos de prueba agregados'), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error en transacción: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar contacto...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Filtra la lista de contactos en tiempo real
                context.read<ContactoProvider>().buscarContactos(value);
              },
            ),
          ),
          
          Expanded(
            child: provider.isLoading 
              ? const Center(child: CircularProgressIndicator())
              : provider.contactos.isEmpty
                  ? const Center(child: Text('No se encontraron contactos.'))
                  : ListView.builder(
                      itemCount: provider.contactos.length,
                      itemBuilder: (context, index) {
                        final contacto = provider.contactos[index];
                        
                        return Dismissible(
                          key: Key(contacto.id.toString()),
                          direction: DismissDirection.endToStart, 
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            provider.eliminarContacto(contacto.id!);
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${contacto.nombre} eliminado')),
                            );
                          },
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Text(
                                contacto.nombre[0].toUpperCase(),
                                style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
                              ),
                            ), 
                            title: Text(contacto.nombre),
                            subtitle: Text(contacto.telefono),
                            trailing: IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _mostrarFormularioDialog(contacto),
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormularioDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}