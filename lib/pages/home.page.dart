import 'package:flutter/material.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock,color: Colors.purple,fontWeight: FontWeight.bold,size: 30,),
            SizedBox(width: 20,),
            Text("Home Page",
              style: TextStyle(color: Colors.purple,
                fontSize: 30,
                fontWeight: FontWeight.bold,fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ) ),
      body: ElevatedButton(
          onPressed: (){
            Navigator.of(context).pop();
            Navigator.of(context).pushNamed('/logout');
          },
          child: Text("Logout")),
    );
  }
}
