import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/comp/textfield.dart';

class forgot extends StatefulWidget{
  State <forgot>  createState() {
    return _forgotState();
  }
}

class _forgotState extends State <forgot>{
  GlobalKey <FormState> formState=GlobalKey();
  TextEditingController email=TextEditingController();
  @override
  Widget build(BuildContext context) {
     return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white,title:Text("Forgot Password",
      style: TextStyle(fontWeight: FontWeight.bold))),
      body: Container(
        color: Colors.white,
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
            Container(child: Text("Forgot Password?",
            style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold),)),
            SizedBox(height: 20,),
            Container(child: Text("Enter your email and get reset password in your email",
            style: TextStyle(fontSize: 14,color:Colors.grey,fontWeight: FontWeight.bold ))),
            Container(
                  margin: EdgeInsets.only(top: 50,left: 5,bottom: 5),
                  child: Text("Email",style: TextStyle(color: Colors.grey,fontSize: 16)),
                ),

               Form(
                key: formState,
                child:  Textfield(hinttext: "Enter Your Email", keyboardType:TextInputType.emailAddress, 
                flag: false, prefixIcon: Icon(Icons.email_outlined), validator: (value) {
                  if(value!.isEmpty){
                      return "Please fill out an email address";}
                   final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                    if (!regex.hasMatch(value)) {
                      return 'Please enter a valid email';}
                    return null;
                      }, controller: email,suffixIcon: IconButton(onPressed: () {
                        email.text="";
                      }, icon: Icon(Icons.close))),),


                      Container(
              margin: EdgeInsets.only(top: 45,bottom: 30),
              child: MaterialButton(
                shape: RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),
                height: 50,
                onPressed: () async{
                   formState.currentState!.validate();
                      
              
             try{
             
                     
                    
                 await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text);
               AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.rightSlide,
                    title: 'Forgot your password?',
                    desc: 'The password reset link has been sent to your email ${email.text}',
                    btnOkOnPress:() {
                    },
                    ).show();
             }
              catch(e) {
                  print("****************error****************")  ;
              }
                       
              }
                
                
          
              ,color: Colors.blue,
              child: Text("Submit",style: TextStyle(color: Colors.white,fontSize: 16)),
            

      ))]))
     );
  }


}