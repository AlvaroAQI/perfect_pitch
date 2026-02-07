import 'package:flutter/material.dart';
import '../model/user_model.dart';
import '../view/friends_view.dart';
import '../view/friend_request_view.dart';
import '../model/friend_model.dart';

class Friend {
  final String username;
  Friend({required this.username});

  factory Friend.fromJson(String username) {
    return Friend(username: username);
  }
}

class FriendRequest{
  final int id;
  final String userSource;

  FriendRequest({required this.id, required this.userSource});
  
}


class FriendController {
  final String usuario = UserModel().user;
  final FriendModel amigo = FriendModel();

  //Obtener listado de amigos
  Future<List<Friend>> getFriends() async {
    return await amigo.fetchFriends(usuario);
  }

  //Enviar solicitud de amistad
  Future<bool> addFriend(String friendCode) async {
    return amigo.friendRequest(usuario, friendCode);
  }

  //Eliminar un amigo
  Future<void> removeFriend(String username) async  {
    amigo.deleteFriend(username, usuario);
  }

  //Obtener mi codigo de amigo
  Future<String> getCode() async {
    return await amigo.fetchCode(usuario);
  }
  
  
  //Obtener listado de solicitudes de amistad
  Future<List<FriendRequest>> getRequest() async {
    return await amigo.fetchRequest(usuario);
  }

  //Aceptar solicitud de amistad
  Future<void> acceptRequest(int id) async {
    amigo.acceptRequest(id);
  }

  //Rechazar solicitud de amistad
  Future<void> rejectRequest(int id) async  {
    amigo.rejectRequest(id);
  }





  //Vista de FriendListView
  void listaAmigos(BuildContext context){
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FriendListView()),
    );
  }

  //Vista de RequestFriends
  Future<bool?> responderAmigo(BuildContext context){
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => FriendRequestView()),
    );
  }
}