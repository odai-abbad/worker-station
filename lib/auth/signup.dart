import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:worker_station/auth/login.dart';
import 'package:worker_station/auth/otp.dart';
import 'package:worker_station/comp/textfield.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:worker_station/auth/UserInfoinput.dart';

class signup extends StatefulWidget{
  @override
  State <signup>  createState() {
    return _signupState();
  }
}

class _signupState extends State <signup>{
  
  bool val=true;
  bool val2=true;
  TextEditingController email=TextEditingController();
  TextEditingController mobileNumber=TextEditingController();
  TextEditingController password=TextEditingController();
  TextEditingController confirmPassword=TextEditingController();
  GlobalKey <FormState> formState=GlobalKey();



Future signInWithFacebook() async {
  // Trigger the sign-in flow
 try{
   final LoginResult loginResult = await FacebookAuth.instance.login();
final String accessToken = loginResult.accessToken!.tokenString;
  // Create a credential from the access token
final OAuthCredential facebookAuthCredential = FacebookAuthProvider.credential(accessToken);
  // Once signed in, return the UserCredential
  FirebaseAuth.instance.signInWithCredential(facebookAuthCredential);
  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => UserProfileInputPage()));
 }
 catch(e){
  print(e);
 }
}


Future signInWithGoogle() async {
  // Trigger the authentication flow
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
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
  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => UserProfileInputPage()));
}




  @override
  Widget build(BuildContext context) {
     return Scaffold(
      body:Container(
        color: Colors.white,
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
             Text("Signup",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 32)),
             Form(
              key: formState,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                 Container(
                  margin: EdgeInsets.only(top: 8,left: 5,bottom: 5),
                  child: Text("Email",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),
                     

                    Textfield(hinttext: "Enter Your Email", keyboardType: TextInputType.emailAddress, flag: false,
                     prefixIcon:  Icon(Icons.email_outlined), validator: (value) {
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
                  margin: EdgeInsets.only(top: 8,left: 5,bottom: 5),
                  child: Text("Phone Number",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),


                  Textfield(hinttext: "Enter Your Phone number", keyboardType: TextInputType.phone, flag: false,
                   prefixIcon: Icon(Icons.phone_android), validator: (value) {
                    if(value!.isEmpty){
                      return "Please fill out an Phone number";}
                      final RegExp regex1 = RegExp(r'^\+?\d{10,15}$');
                      if(!regex1.hasMatch(value)){
                        return 'Please enter a valid Phone number';
                      }
                      return null;
                  }, controller: mobileNumber,suffixIcon: null,),



                Container(
                  margin: EdgeInsets.only(top: 8,left: 5,bottom: 5),
                  child: Text("Password",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),
                Textfield(hinttext: "Enter Your Password", keyboardType: TextInputType.text, flag: val,
                 prefixIcon: Icon(Icons.password), validator: (value) {
                        if(value!.isEmpty){
                          return "Please fill out an password";}
                        if (value.length < 8) {
                          return 'Password must be at least 8 characters long.';
                        }
                        if (!value.contains(RegExp(r'[A-Z]'))) {
                          return 'Password must contain at least one uppercase letter.';
                        }
                        if (!value.contains(RegExp(r'[a-z]'))) {
                          return 'Password must contain at least one lowercase letter.';
                        }
                        if (!value.contains(RegExp(r'\d'))) {
                          return 'Password must contain at least one number.';
                        }
                        if (!value.contains(RegExp(r'[@$!%*?&#]'))) {
                          return 'Password must contain at least one special character';
                        }
                        if (value.length > 16) {
                          return 'Password must be at most 16 characters long.';
                        }
                        return null;
                      },
                       controller: password,suffixIcon: IconButton(onPressed:() {
                      setState(() {
                           setState(() {
                               if(val==true){
                                val=false;
                               }
                               else
                               val=true; 
                      });    
                      });
                    }, icon: Icon(val?Icons.visibility:Icons.visibility_off)),),


                   
                Container(
                  margin: EdgeInsets.only(top: 8,left: 5,bottom: 5),
                  child: Text("Confirm Password",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),
                Textfield(hinttext: "Enter Your Password", keyboardType: TextInputType.text, flag: val2,
                 prefixIcon: Icon(Icons.password), validator: (value) {
                        if(value!.isEmpty){
                          return "Please fill out an password";}
                        if(value!=password.text){
                          return "Password are not matching";
                        }
                        return null;
                      }, controller: confirmPassword,suffixIcon: IconButton(onPressed:() {
                      setState(() {
                               if(val2==true){
                                val2=false;
                               }
                               else
                               val2=true; 
                      });
                    }, icon: Icon(val2?Icons.visibility:Icons.visibility_off)),)   


              ],
             )),
             Container(
              margin: EdgeInsets.only(top: 15,bottom: 10),
              child: MaterialButton(
                shape: RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),
                height: 50,
                onPressed: () async{
                  formState.currentState!.validate();
                
                  try {
                    if(password.text==confirmPassword.text){
                     final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                     email: email.text,
                     password: password.text );
                      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => otp(mobileNumber: mobileNumber.text,)));
                    }
                   } 
                   on FirebaseAuthException catch (e) {
                   if (e.code == 'weak-password') {
                         print('The password provided is too weak.');
                           
                   }
                    else if (e.code == 'email-already-in-use') {

                 print('The account already exists for that email.');
                 AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.rightSlide,
            title: 'Warning',
            desc: 'The account already exists for that email.',
            ).show();
                           }
                       } catch (e) {
                        print(e);
                        }

              },color: Colors.blue,
              child: Text("Sign up",style: TextStyle(color: Colors.white,fontSize: 16)),),
            ),
            

            Container(margin: EdgeInsets.only(top: 10,bottom: 10),
              child: Row(
            children: [
              Expanded(child: Divider(thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('Other sign up options'),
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
                    children: [Text("Already have an account? "),InkWell(child:Text(
            "Log in",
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
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => login()));
                  },)],),
                )


      ],),)
     );
  }


}