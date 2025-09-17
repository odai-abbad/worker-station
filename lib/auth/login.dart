import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/auth/forgot.dart';
import 'package:worker_station/auth/signup.dart';
import 'package:worker_station/comp/textfield.dart';
import 'package:worker_station/home_main/homepage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:worker_station/worker%20home/WorkerHomePage%20.dart';

class login extends StatefulWidget{
  State <login>  createState() {
    return _loginState();
  }
}

class _loginState extends State <login>{
  bool val=true;
  GlobalKey <FormState> formState=GlobalKey();
  TextEditingController email=TextEditingController();
  TextEditingController password=TextEditingController();

Future signInWithFacebook() async {
  // Trigger the sign-in flow
 try{
   final LoginResult loginResult = await FacebookAuth.instance.login();
final String accessToken = loginResult.accessToken!.tokenString;
  // Create a credential from the access token
final OAuthCredential facebookAuthCredential = FacebookAuthProvider.credential(accessToken);
  // Once signed in, return the UserCredential
  FirebaseAuth.instance.signInWithCredential(facebookAuthCredential);
  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => Homepage()));
 }
 catch(e){
  print(e);
 }
}







Future signInWithGoogle() async {
  // Trigger the authentication flow
  final googleSignIn = GoogleSignIn();
await googleSignIn.signOut(); // ضروري

final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

  if(googleUser==null) {
    return ;
  }

  // Obtain the auth details from the request
  final GoogleSignInAuthentication? googleAuth = await googleUser.authentication;

  // Create a new credential
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken,
  );

  // Once signed in, return the UserCredential
  await FirebaseAuth.instance.signInWithCredential(credential);
  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => Homepage()));
}



  @override
  Widget build(BuildContext context) {
     return Scaffold(
      body:Container(
        color: Colors.white,
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
         
            Text("Login",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 32)),
              
            
            Form(
              key: formState,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [


                Container(
                  margin: EdgeInsets.only(top: 50,left: 5,bottom: 5),
                  child: Text("Email",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),

                Textfield(hinttext: "Enter Your Email", keyboardType:TextInputType.emailAddress, 
                flag: false, prefixIcon: Icon(Icons.email_outlined), validator: (value) {
                  if(value!.isEmpty){
                      return "Please fill out an email address";}
                   final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                    if (!regex.hasMatch(value)) {
                      return 'Please enter a valid email';}
                    return null;
                      }, controller: email,suffixIcon: IconButton(onPressed: () {
                        email.text="";
                      }, icon: Icon(Icons.close))),
                




                 Container(
                  margin: EdgeInsets.only(top: 30,left: 5,bottom: 5),
                  child: Text("Password",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),
                Textfield(hinttext:"Enter Your Password" , 
                keyboardType: TextInputType.text, flag: val, prefixIcon: Icon(Icons.password),
                 validator:(value) {
                    if(value!.isEmpty){
                          return "Please fill out an password";}
                    return null;
                  
                    }, controller: password, suffixIcon: IconButton(onPressed:() {
                      setState(() {
                               if(val==true){
                                val=false;
                               }
                               else
                               val=true; 
                      });
                    }, icon: Icon(val?Icons.visibility:Icons.visibility_off)))

                  


              ]
            )),
            Container(
              margin: EdgeInsets.only(top: 45,bottom: 30),
              child: MaterialButton(
                shape: RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),
                height: 50,
                onPressed: () async {
  if (formState.currentState!.validate()) {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text,
        password: password.text,
      );

      final userEmail = credential.user?.email;

if (userEmail == "")
{  
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => WorkerHomePage()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => Homepage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential') {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.rightSlide,
          title: 'Warning',
          desc: 'Wrong email or password',
        ).show();
      }
    }
  }
},
color: Colors.blue,
              child: Text("Log in",style: TextStyle(color: Colors.white,fontSize: 16)),),
            ),
             InkWell(onTap: (){
                 Navigator.of(context).push(MaterialPageRoute(builder: (context) => forgot()));
              }
              ,
            
              child: Text(
            "Forgot Password?",
            textAlign: TextAlign.center,
            style: TextStyle(
              shadows: [
                Shadow(
                    color: Colors.grey,
                    offset: Offset(0, -3))
              ],
              color: Colors.transparent,
              decoration:
              TextDecoration.underline,
              decorationColor: Colors.black,
              decorationThickness: 1,
              decorationStyle:
              TextDecorationStyle.solid,
            ),
          ),
            )
            ,

            Container(margin: EdgeInsets.only(top: 50,bottom: 25),
              child: Row(
            children: [
              Expanded(child: Divider(thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('Other log in options'),
              ),
              Expanded(child: Divider(thickness: 1)),
            ],)),

              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
               MaterialButton(elevation: 4,shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),color: Colors.white,onPressed: () {
                 signInWithGoogle();
               },child: Row(children: [
                  Image.asset("images/google.png",width: 20,height: 20,),
                  SizedBox(width: 10),
                  Text("Google", style: TextStyle(color: Colors.black)),
                ]),),


              MaterialButton(elevation: 4,shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),color: Colors.blue,onPressed: () {
                signInWithFacebook();
              },child: Row(children: [
                  Icon(Icons.facebook, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Facebook", style: TextStyle(color: Colors.white)),
                ]),)

               


              ]),

                Container(
                  decoration: BoxDecoration(color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20)),
                  
                  height: 50,
                  margin: EdgeInsets.all(30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text("Dont have an account? "),
                    InkWell(child: Text(
            "Sign up",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                    color: Colors.blue,
                    offset: Offset(0, -2))
              ],
              color: Colors.transparent,
              decoration:
              TextDecoration.underline,
              decorationColor: Colors.black,
              decorationThickness: 1,
              decorationStyle:
              TextDecorationStyle.solid,
            ),
          ),onTap: () {
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => signup()));
                  },)],),
                )

          ],
        ),
      )
    );
  }
}