import 'package:flutter/material.dart';
import 'package:messageflow/Screens/welcomeScreen.dart';

import 'ChatHome.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 2), () =>
        Navigator.pushReplacement(
            context,MaterialPageRoute(builder: (context) => ChatHomeScreen())));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),
              Image.asset("assets/images/AppLogo.png", width: 150, height: 150),
              SizedBox(height: 10),
              Text(
                "Message Flow",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 60),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),

              Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 100,
                ),
                child: Text(
                  "As fast as lightning, as delicious as thunder!",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.normal,
                    fontFamily: "Roboto",
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
