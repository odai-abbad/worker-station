import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:worker_station/auth/login.dart';
import 'package:worker_station/auth/signup.dart';



class startup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BlurBackgroundScreen(),
    );
  }
}

class BlurBackgroundScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'images/startup.png', 
            fit: BoxFit.cover,
          ),

          
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), 
            child: Container(
            ),
          ),

          
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                    width: 100,
                    height: 100,
                    margin: EdgeInsets.only(top: 40),
                    decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    image: DecorationImage(
                    image: AssetImage('images/logo.jpeg'),
                    fit: BoxFit.cover,
                    ),
                  ) ,
                          )
,
              Container(margin: EdgeInsets.only(bottom: 280),
                child: Text("Worker Station",style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold,color: Colors.white),)),

              SizedBox(height: 20),

            
              Row(
                children: [Container(
                  margin: EdgeInsets.only(left: 20),
                  width: 230,
                  child: Text(
                    "All services on your fingertips.",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),]
              ),

              SizedBox(height: 30),

              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 15),
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => login()));
                      },
                      
                        color: Colors.blue, 
                        padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      
                      child: Text("Log In", style: TextStyle(fontSize: 18,color: Colors.white)),
                    ),
                  ),

                  

                  Container(
                    margin: EdgeInsets.only(right: 15),
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => signup()));
                      },
                      
                        color: Color.fromRGBO(0, 0, 0, 0.4), 
                        padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                    
                      child: Text("Sign Up", style: TextStyle(fontSize: 18,color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
