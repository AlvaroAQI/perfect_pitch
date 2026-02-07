import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/friends_controller.dart';

class FriendListView extends StatefulWidget {
  final FriendController controller = FriendController();

  @override
  _FriendListViewState createState() => _FriendListViewState();
}

class _FriendListViewState extends State<FriendListView> {
  late Future<List<Friend>> _futureFriends;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  void _loadFriends() {
    setState(() {
      _futureFriends = widget.controller.getFriends();
    });
  }

  void _onAdd() async {
    String codigo = await widget.controller.getCode();
    String? newFriendCode = await showDialog<String>(
      context: context,
      builder: (context) {
        String inputCode = '';
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('Tu código es: $codigo', style: TextStyle(color: Colors.white)),
          content: TextField(
            autofocus: true,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Ingresa el código de tu amigo',
              hintStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blueAccent),
              ),
            ),
            onChanged: (value) {
              inputCode = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
                onPressed: () {
                  if (inputCode.isEmpty) {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: Colors.grey[850],
                        title: Text('Error', style: TextStyle(color: Colors.redAccent)),
                        content: Text('Campo de texto vacío', style: TextStyle(color: Colors.white)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('OK', style: TextStyle(color: Colors.white70)),
                          ),
                        ],
                      ),
                    );
                  } else {
                    Navigator.pop(context, inputCode);
                  }
                },
                child: Text('Agregar', style: TextStyle(color: Colors.white)),
              ),
          ],
        );
      },
    );

    if (newFriendCode != null) {
      final success = await widget.controller.addFriend(newFriendCode);
      
      if (!success) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: Colors.grey[850],
            title: Text('Error', style: TextStyle(color: Colors.redAccent)),
            content: Text('La solicitud no fue enviada. Verifique que el código de usuario sea correcto y que no sea el suyo.', style: TextStyle(color: Colors.white)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK', style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        );
      }
      _loadFriends();
    }
  }

  void _onRemove(String username) async {
    widget.controller.removeFriend(username);
    await Future.delayed(Duration(seconds: 1));
    _loadFriends();
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _enterFRequest() async{
    final updated = await widget.controller.responderAmigo(context);
    if (updated == true) {
      _loadFriends();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text('Lista de Amigos', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Icon(Icons.person_add_alt),
              onPressed: _enterFRequest,
            ),
          IconButton(
            icon: Icon(_isEditing ? Icons.cancel : Icons.delete_outline_outlined),
            onPressed: _toggleEditing,
          ),
        ],
      ),
      body: FutureBuilder<List<Friend>>(
        future: _futureFriends,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar amigos', style: TextStyle(color: Colors.redAccent)),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text('No tienes amigos aún', style: TextStyle(color: Colors.white)),
            );
          }

          final friends = snapshot.data!;

          return ListView.builder(
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friend = friends[index];
              return Container(
                color: Colors.grey[850],
                child: ListTile(
                  title: Text(friend.username, style: TextStyle(color: Colors.white)),
                  trailing: _isEditing
                      ? IconButton(
                          icon: Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                          onPressed: () => _onRemove(friend.username),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAdd,
        backgroundColor: Colors.grey[800],
        child: Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}