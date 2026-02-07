import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:http/http.dart' as http;
import '../controller/friends_controller.dart';



class FriendModel{
  
  //VER AMIGOS
  Future<List<Friend>> fetchFriends(String username) async {
    
    final url = Uri.parse(
      "http://10.0.2.2:5000/friends?username=${username}",
    );

    final response = await http.get(url);


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final amigos = (data['amigos'] as List)
      .map((username) => Friend.fromJson(username.toString()))
      .toList();
    return amigos;
    } else {
      throw Exception('Error al obtener amigos: ${response.body}');
    }
  }

  //Eliminar amigo
  Future<void> deleteFriend(String friend, String username) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/deleteFriend",
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'friend': friend,
        'username': username,
      }),
    );


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['success']) {
          print("Amigo eliminado");
        } else {
          print("Error al eliminar amigo");
        }
    
    } else {
      print("Error del servidor: ${response.statusCode}");
    }
  }


  //método enviar_solicitud;
  Future<bool> friendRequest(String username, String friendcode) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/addFriend",
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'friendcode': friendcode,
      }),
    );


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['success']) {
      print("Solicitud enviada");
      return true;
    } 
    else {
      print("Error al enviar solicitud");
      return false;
    }
    
    } 
    else {
      print("Error del servidor: ${response.statusCode}");
      return false;
    }
  }

  //OBTENER CODIGO DE AMIGO PROPIO
  Future<String> fetchCode(String username) async {
    
    final url = Uri.parse(
      "http://10.0.2.2:5000/getCode?username=${username}",
    );

    final response = await http.get(url);


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final code = (data['code']);
    return code;
    } else {
      throw Exception('Error al obtener codigo: ${response.body}');
    }
  }

  //LISTADO DE SOLICITUDES DE AMISTAD
  Future<List<FriendRequest>> fetchRequest(String username) async {
    
    final url = Uri.parse(
      "http://10.0.2.2:5000/friendRequest?username=${username}",
    );

    final response = await http.get(url);


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    final List<dynamic> ids = data['id'];
    final List<dynamic> amigos = data['amigos'];

    if (ids.length != amigos.length) {
      throw Exception("Error: listas desiguales en respuesta del servidor");
    }

    final List<FriendRequest> friends = List.generate(
      ids.length,
      (index) => FriendRequest(
        id: ids[index],
        userSource: amigos[index],
      ),
    );


    return friends;
    } else {
      throw Exception('Error al obtener solicitudes pendientes: ${response.body}');
    }
  }






  //método aceptar_amigo;
  Future<void> acceptRequest(int id) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/acceptRequest",
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
      }),
    );


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['success']) {
          print("Solicitud aceptada");
        } else {
          print("Error al aceptar solicitud");
        }
    
    } else {
      print("Error del servidor: ${response.statusCode}");
    }
  }


  //método rechazar_amigo
  Future<void> rejectRequest(int id) async {
    final url = Uri.parse(
      "http://10.0.2.2:5000/rejectRequest",
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
      }),
    );


    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['success']) {
          print("Solicitud rechazada");
        } else {
          print("Error al rechazar solicitud");
        }
    
    } else {
      print("Error del servidor: ${response.statusCode}");
    }
  }
}