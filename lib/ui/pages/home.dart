import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart'; 
import 'package:fluttertoast/fluttertoast.dart'; 

import 'get_location_cubit.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? city;

  // UTILIDAD PARA MOSTRAR TOASTS
  void _showToast(String msg, Color color) {
    Fluttertoast.showToast(msg: msg, backgroundColor: color);
  }

  // FUNCIÓN PARA MOSTRAR DIÁLOGO DE AJUSTES (Mejora de UX)
  Future<void> _showSettingsDialog(String name) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('$name Requerido'),
        content: Text('La aplicación necesita el permiso de $name. Por favor, habilítalo manualmente en los ajustes del dispositivo.'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Ir a Ajustes'),
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings(); // Abre los ajustes
            },
          ),
        ],
      ),
    );
  }

  // FUNCIÓN CENTRAL DE MANEJO DE PERMISOS
  Future<void> handlePermission(Permission permission, String name) async {
    var status = await permission.request();

    if (status.isGranted) {
      _showToast('$name permiso concedido', Colors.green);
    } else if (status.isPermanentlyDenied) {
      await _showSettingsDialog(name); 
    } else if (status.isRestricted || status.isLimited) {
      _showToast('$name permiso limitado o restringido.', Colors.orange);
    } else {
      _showToast('$name permiso denegado.', Colors.red);
    }
  }

  @override
  void initState() {
    // La solicitud de localización sigue siendo automática por el Cubit
    GetLocationCubit.get(context).getCountry();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('location'),
      ),
      body: BlocConsumer<GetLocationCubit, GetLocationState>(
        listener: (context, state) {},
        builder: (context, state) {
          return BlocBuilder<GetLocationCubit, GetLocationState>(
            builder: (context, state) {
              var cubit = GetLocationCubit.get(context);
              if (state is LocationSuccess) {
                return Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_pin,
                        size: 100,
                        color: Colors.redAccent,
                      ),
                      SizedBox(height: MediaQuery.of(context).size.height / 15),
                      // Tu código de visualización de localización debe ir aquí
                      
                      const SizedBox(height: 40),
                      
                      // BOTONES DE SOLICITUD MANUAL
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ElevatedButton(
                          onPressed: () => handlePermission(Permission.sms, "SMS"),
                          child: const Text('1.10 Solicitar Permiso SMS'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ElevatedButton(
                          onPressed: () => handlePermission(Permission.speech, "Reconocimiento de voz"),
                          child: const Text('1.11 Solicitar Permiso de Voz'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ElevatedButton(
                          // Usamos Permission.photos (Almacenamiento moderno)
                          onPressed: () => handlePermission(Permission.photos, "Archivos/Galería"), 
                          child: const Text('1.12 Solicitar Permiso de Archivos'),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (state is LocationFail) {
                return const Center(child: Text('Fail'));
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          );
        },
      ),
    );
  }
}