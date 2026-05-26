// Importation de la bibliothèque Material Design de Flutter,qui fournit tous les composants graphiques comme les boutons, les icônes, les textes, les AppBar, les Scaffold, etc.
// Sans cette ligne, nous ne pouvons pas utiliser:AppBar, Scaffold, MaterialApp, Column,les boutons et plusieurs widgets Material Design.
import 'package:ai_study_assistant/configs/firebase_options.dart';
import 'package:ai_study_assistant/pages/home.page.dart';
import 'package:ai_study_assistant/pages/login.page.dart';
import 'package:ai_study_assistant/pages/logout.page.dart';
import 'package:ai_study_assistant/pages/register.page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Nous déclarons une méthode de type Future<void> car Future signifie que le résultat arrivera plus tard et void cad pas de valeur retournée et async signifie que la fonction peut utiliser await
//async utilise await pour atendre l’exécution des opérations asynchrones

// Pour implémenter une authentification Firebase, après avoir importé les dépendances,
//1- il faut : initialiser Firebase, 2- récupérer l’instance FirebaseAuth (singleton): l'obj qui gere le login ,signup et logout
// 3- puis utiliser signInWithEmailAndPassword pour le login ou createUserWithEmailAndPassword pour l’inscription.

Future<void> main() async{
  //1-  Garantit que Flutter est prêt avant d'initialiser Firebase
  WidgetsFlutterBinding.ensureInitialized();
  //2- Initialisation Firebase
  await Firebase.initializeApp(
    // 3-Utiliser le fichier de configuration généré par FlutterFire CLI:pour récupérer les informations de l’application
    options: DefaultFirebaseOptions.currentPlatform
  );
  // 4-lance l’application Flutter en affichant le widget racine MyApp à l’écran.
  runApp(MyApp());

}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Definir tt les routes de lapp
      routes: {
        '/login':(context)=>LoginPage(),
        '/register':(context)=>RegisterPage(),
        '/logout':(context)=>LogoutPage(),
        '/home':(context)=>HomePage(),
      },
      //definir la route par defaut
      initialRoute: '/login',
    );
  }
}





