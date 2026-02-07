import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/friends_controller.dart';



class FriendRequestView extends StatefulWidget {
  final FriendController controller = FriendController();

  @override
  _FriendRequestViewState createState() => _FriendRequestViewState();
}

class _FriendRequestViewState extends State<FriendRequestView> {
  late Future<List<FriendRequest>> _futureFriendRequest;
  bool _updated = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  void _loadFriends() {
    setState(() {
      _futureFriendRequest = widget.controller.getRequest();
    });
  }
  
  void _acceptRequest(int id) async {
    await widget.controller.acceptRequest(id);
    _updated = true;
    await Future.delayed(Duration(seconds: 1));
    _loadFriends(); 
  }

  void _rejectRequest(int id) async {
    await widget.controller.rejectRequest(id);
    _updated = true;
    await Future.delayed(Duration(seconds: 1));
    _loadFriends(); 
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _updated);
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.grey[900],
          title: Text('Solicitudes de Amistad', style: TextStyle(color: Colors.white)),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        body: FutureBuilder<List<FriendRequest>>(
          future: _futureFriendRequest,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error al cargar solicitudes', style: TextStyle(color: Colors.redAccent)),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Text('No tienes solicitudes pendientes', style: TextStyle(color: Colors.white)),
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
                    title: Text(friend.userSource, style: TextStyle(color: Colors.white)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.check_circle, color: Colors.greenAccent),
                          onPressed: () => _acceptRequest(friend.id),
                        ),
                        IconButton(
                          icon: Icon(Icons.cancel, color: Colors.redAccent),
                          onPressed: () => _rejectRequest(friend.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}