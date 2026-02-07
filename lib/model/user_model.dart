import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:http/http.dart' as http;

class UserModel{
  static final UserModel _instance = UserModel._internal();

  factory UserModel() {
    return _instance;
  }

  UserModel._internal();
  
  String user = '';
  
  final bool success = false;
  final String? message = null;


  //INGRESO
  Future<bool> validateCredentials(String username, String password) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/login",
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          user = username;
          print("Login correcto");
          return true;
        } else {
          print("Credenciales inválidas");
          return false;
        }
      } else {
        print("Error del servidor: ${response.statusCode}");
        return false;
      }
    } 
    catch (e) {
      print("Error al conectar: $e");
      return false;
    }

  }

  //REGISTRO
  Future<bool> registerUser(String username, String password) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/register",
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print("Registro correcto");
          return true;
        } else {
          print("Registro inválido");
          return false;
        }
      } else {
        print("Error del servidor: ${response.statusCode}");
        return false;
      }
    } 
    catch (e) {
      print("Error al conectar: $e");
      return false;
    }

  }


  Future<int?> addScore(String username,int score) async {
    final url = Uri.parse("http://10.0.2.2:5000/add_score");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'score': score,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print("Nuevo puntaje total: ${data['new_total_score']}");
          return data['new_total_score'];
        } else {
          print("Error en respuesta: ${data['message']}");
          return null;
        }
      } else {
        print("Error de servidor: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error al conectar: $e");
      return null;
    }
  }
}