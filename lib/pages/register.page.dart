// 1-Importer la bib MaterialDesign de flutter
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
final FirebaseAuth myAuth=FirebaseAuth.instance;


class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  // Controllers : récupèrent ce que l'utilisateur tape dans les champs
  final  _emailController=TextEditingController();
  final TextEditingController _passwordController=TextEditingController();
  final TextEditingController _passwordConfirmController=TextEditingController();
  //pour afficher ou cacher le mot de passe
  bool _obscurePassword=true;
  //Pour afficher le spinner
  bool _isLoading=false;

  get Fluttertoast => null;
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
    _passwordConfirmController.dispose();
    super.dispose();
  }
  Future<void> signUp() async{
    //Appeler la meth de signUp via email and password
    try{
      if(!(_passwordConfirmController.text.trim()==_passwordController.text.trim())){
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Passwords doesn't match!"),
              backgroundColor: Colors.red, // Couleur verte pour indiquer le succès
              duration: Duration(seconds: 3), // Durée d'affichage c 3 secondes
            ));
        return;
      }
      if( _passwordConfirmController.text.trim().length < 6){
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Password should be at least 6 characters!"),
              backgroundColor: Colors.red, // Couleur verte pour indiquer le succès
              duration: Duration(seconds: 3), // Durée d'affichage c 3 secondes
            ));
        return;
      }
      UserCredential userCredential= await FirebaseAuth.instance.createUserWithEmailAndPassword(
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
        Navigator.of(context).pushNamed('/login');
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
      if (e.code.contains("invalid-email")) {
        Fluttertoast.showToast(msg: "Votre email n'a pas un format valide.");
      }

      if (e.code.contains("email-already-in-use")) {
        Fluttertoast.showToast(msg: "Cette adresse mail est déjà utilisée.");
      }

      if (e.code.contains("weak-password")) {
        Fluttertoast.showToast(msg: "Votre mot de passe doit contenir au moins 6 caractères.");
      }

      print(e);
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
            Icon(Icons.receipt_long_sharp,color: Colors.purple,fontWeight: FontWeight.bold,size: 30,),
            SizedBox(width: 20,),
            Text("Register Page",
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
                Icon(Icons.receipt,size: 30,color: Colors.purpleAccent,),
                Text("Hi! Welcome to your  Study Assissant",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 30),),
                Icon(Icons.receipt_long_outlined,size: 30, color: Colors.amber,),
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
          SizedBox(height: 10,),
          TextField(

            controller: _passwordConfirmController,
            obscureText: _obscurePassword,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
                labelText: "Mot de passe confirmation",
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

            onPressed: _isLoading?null:signUp,
            child: _isLoading?CircularProgressIndicator():Text("Register",style: TextStyle(color: Colors.black,fontSize: 20,fontWeight: FontWeight.bold,decorationColor: Colors.purple,  decoration: TextDecoration.underline,
            ), ),
          ),

        ],
      ),
    );
  }
}
