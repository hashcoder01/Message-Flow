import 'package:flutter/material.dart';
//import 'package:messageflow/Screens/IntroScreen.dart';

import 'introScreen.dart';

class welcomeScreen extends StatelessWidget {
  const welcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 1), () =>
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => IntroScreen())));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 80),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/AppLogo.png", width: 60, height: 60),
                SizedBox(width: 25),
                Text(
                  "Message Flow",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Spacer(),
            Image.asset("assets/images/roundChat.png"),
            Spacer(),
            Text(
              "Version 1.0.0",
              style: TextStyle(color: Colors.blueAccent, fontSize: 20),
            ),
            SizedBox(height: 60,)
          ],
        ),
      ),
    );
  }
}
