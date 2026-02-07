import 'package:flutter/material.dart';
import '../model/user_model.dart';
import '../view/menu_view.dart';
import '../view/register_view.dart';


class LoginController{
  String? errorMessage;

  Future<void> login(BuildContext context, String username, String password) async {
    UserModel user = UserModel();
    bool success = await user.validateCredentials(username, password);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Usuario/contraseña incorrecto!')),
                  );
    }

    else{
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MenuScreen()),
      );  
    }
  }

  Future<void> registerPage(BuildContext context) async { 
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }  



  Future<void> register(String username, String password) async {    
    UserModel user = UserModel();
    bool success = await user.registerUser(username, password);
  }
}