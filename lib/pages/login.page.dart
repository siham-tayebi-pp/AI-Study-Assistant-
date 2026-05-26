// 1-Importer la bib MaterialDesign de flutter
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
final FirebaseAuth myAuth=FirebaseAuth.instance;


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  // Controllers : récupèrent ce que l'utilisateur tape dans les champs
  final  _emailController=TextEditingController();
  final TextEditingController _passwordController=TextEditingController();
  //pour afficher ou cacher le mot de passe
  bool _obscurePassword=true;
  //Pour afficher le spinner
  bool _isLoading=false;
  @override
  void dispose() {
    // Flutter dispose d’un garbage collector qui permet de récupérer la mémoire des objets
    // qui ne sont plus référencés ni utilisés.
    // Cependant, ce n’est pas suffisant pour certains objets comme les controllers,
    // les streams et les listeners : ils continuent d’exister en arrière-plan.
    //
    // Il faut donc les fermer ou les détruire manuellement (via: dispose()) pour éviter les fuites de mémoire.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> signIn() async{
    //Appeler la meth de signIn via email and password
    try{
      UserCredential userCredential= await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim()
    );

      if(userCredential.user !=null){
        //Afficher l'email si le user n'est pas null
        print("Connexion avec succès: ${userCredential.user?.email}");
        // Affichage du message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connexion avec succès : ${userCredential.user?.email}!'),
            backgroundColor: Colors.green, // Couleur verte pour indiquer le succès
            duration: Duration(seconds: 3), // Durée d'affichage c 3 secondes
          ),
        );
        //Si connexion avec succes faire une redirection vers le home
        Navigator.pop(context);
        Navigator.of(context).pushNamed('/home');
      }
      else{
        //Afficher l'email si le user n'est pas null
        print("Échec de la connexion. Veuillez réessayer!");
        // Affichage du message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec de la connexion. Veuillez réessayer!'),
            backgroundColor: Colors.red, // Couleur verte pour indiquer le succès
            duration: Duration(seconds: 6), // Durée d'affichage c 3 secondes
          ),
        );
      }
    }on FirebaseException catch(e){
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = "Aucun utilisateur trouvé pour cet email.";
          break;
        case 'wrong-password':
          message = "Mot de passe incorrect.";
          break;
        case 'invalid-email':
          message = "L'adresse email est invalide.";
          break;
        case 'user-disabled':
          message = "Ce compte a été désactivé.";
          break;
        case 'too-many-requests':
          message = "Trop de tentatives. Réessaie plus tard.";
          break;
        default:
          message = "Une erreur est survenue. Réessaie.";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message, style: TextStyle(color:Colors.red),)),
      );
    }on SocketException catch(e){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur réseau : vérifie ta connexion.")),
        );
        print("SocketException: $e");

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Une erreur inattendue est survenue.")),
        );
        print("Erreur inconnue: $e");
    }finally{
     setState(() {
       _isLoading=false;
     });
      //Afficher le spinner dans tout les cas
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
              Icon(Icons.lock,color: Colors.purple,fontWeight: FontWeight.bold,size: 30,),
              SizedBox(width: 20,),
              Text("Login Page",
                    style: TextStyle(color: Colors.purple,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
        elevation: 6.0,
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
            Padding(padding: EdgeInsets.all(6)),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded,size: 30,color: Colors.purpleAccent,),
                  Text("Welcome back to your assisstant",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 30),),
                  Icon(Icons.waving_hand,size: 30, color: Colors.amber,),
                ],
              ),
            ),
            SizedBox(height: 20,),
            TextField(

              controller: _emailController,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                labelText: "Email",
                icon: Icon(Icons.person,size: 40,color: Colors.deepPurpleAccent,),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  gapPadding: 10
                )
              ),

            ),
            SizedBox(height: 10,),
          TextField(

            controller: _passwordController,
            obscureText: _obscurePassword,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
                labelText: "Mot de passe",
                icon: Icon(Icons.lock_outline,size: 40,color: Colors.deepPurpleAccent,),

                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    gapPadding: 10
                ),
              suffixIcon: IconButton(
                  onPressed: (){
                    setState(() {
                      if(_obscurePassword){
                        _obscurePassword=false;
                      }else{
                        _obscurePassword=true;

                      }
                    });
                  },
                  icon: Icon(_obscurePassword?Icons.visibility_off:Icons.visibility))
            ),

          ),
            SizedBox(height: 20,),
            ElevatedButton(

              onPressed: _isLoading?null:signIn,
              child: _isLoading?CircularProgressIndicator():Text("Login",style: TextStyle(color: Colors.black,fontSize: 20,fontWeight: FontWeight.bold,),),


            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Pas encore de compte ?"),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: Text("S'inscrire",
                    style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
              ),
            ],
          ),

        ],
      ),
    );
  }
}
