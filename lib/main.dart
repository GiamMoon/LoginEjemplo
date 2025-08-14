import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prueba Técnica Login',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false, // Quita la cinta de "Debug"
    );
  }
}

// Es un StatefulWidget porque su estado necesita cambiar (texto en los campos, estado de carga).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controladores para obtener el texto de los campos de email y password.
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Una clave para identificar y validar nuestro formulario.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Variable para manejar el estado de carga mientras se hace la llamada a la API.
  bool _isLoading = false;

  // Función asíncrona para manejar la lógica del login.
  Future<void> _login() async {
    // Primero, validamos que los campos del formulario no estén vacíos.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Cambiamos el estado a "cargando" y reconstruimos la UI para mostrar un spinner.
    setState(() {
      _isLoading = true;
    });

    try {
     
      final url = Uri.parse('https://reqres.in/api/login');

     
      final response = await http.post(
        url,
        body: {
          'email': _emailController.text,
          'password': _passwordController.text,
        },
      );
      
      await Future.delayed(const Duration(seconds: 1));

      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _showDialog('Login Exitoso', 'Token: ${responseData['token']}');
      } else {
        final errorData = json.decode(response.body);
        _showDialog('Error de Login', 'Mensaje: ${errorData['error']}');
      }
    } catch (e) {
      _showDialog('Error de Conexión', 'No se pudo conectar al servidor. Inténtalo de nuevo.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Page'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty || !value.contains('@')) {
                    return 'Por favor, ingresa un email válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingresa tu contraseña.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Text('INGRESAR'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
