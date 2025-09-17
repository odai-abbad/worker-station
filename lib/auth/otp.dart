import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:worker_station/comp/cont.dart';
import 'dart:async';
import 'package:worker_station/auth/UserInfoinput.dart';

class otp extends StatefulWidget {
  final String mobileNumber; 
  otp({super.key, required this.mobileNumber});

  @override
  State<otp> createState() {
    return _otpState();
  }
}

class _otpState extends State<otp> {
  FirebaseAuth auth = FirebaseAuth.instance;
  String? verId;
  int remainingTime = 30; // Set the initial time for OTP validity (30 seconds)
  bool isOtpExpired = false;  // To track whether OTP has expired
  Timer? timer;

  TextEditingController e1 = TextEditingController();
  TextEditingController e2 = TextEditingController();
  TextEditingController e3 = TextEditingController();
  TextEditingController e4 = TextEditingController();
  TextEditingController e5 = TextEditingController();
  TextEditingController e6 = TextEditingController();

  final FocusNode f1 = FocusNode();
  final FocusNode f2 = FocusNode();
  final FocusNode f3 = FocusNode();
  final FocusNode f4 = FocusNode();
  final FocusNode f5 = FocusNode();
  final FocusNode f6 = FocusNode();

  @override
  void initState() {
    super.initState();
    startTimer();
    phoneAuth();
    f1.requestFocus(); // Focus on the first OTP field when the page loads
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // Function to start the OTP timer
  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        setState(() {
          isOtpExpired = true;  // OTP has expired
        });
        timer.cancel();  // Stop the timer when it reaches 0
      }
    });
  }

  // Function to resend the OTP
  void phoneAuth() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      timeout: Duration(seconds: 30),
      phoneNumber: widget.mobileNumber,
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {},
      codeSent: (String verificationId, int? resendToken) async {
        verId = verificationId;
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        verId = verificationId;
      },
    );
  }

  // Function to handle OTP verification and sign in
  Future<void> verifyOtp() async {
    try {
      String smsCode = e1.text + e2.text + e3.text + e4.text + e5.text + e6.text;

      // Create a PhoneAuthCredential with the code
      PhoneAuthCredential credential =
          PhoneAuthProvider.credential(verificationId: verId!, smsCode: smsCode);

      // Sign the user in (or link) with the credential
      await auth.signInWithCredential(credential).then((value) {
        if (value.user != null) {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => UserProfileInputPage()), (route) => false);
        }
      });
    } catch (ex) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: 'Warning',
        desc: 'The OTP code is not correct',
      ).show();
    }
  }

  // Function to handle resending OTP
  void resendOtp() {
    setState(() {
      remainingTime = 30;  // Reset the timer to the initial time
      isOtpExpired = false; // Reset the expired flag
    });
    phoneAuth();  // Call phoneAuth to send a new OTP
    startTimer();  // Start the countdown timer again
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Verify", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Container(
        color: Colors.white,
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
            Container(
              child: Text("Phone Number", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 20),
            Container(
              child: Text(
                "A verification code has been sent to your phone",
                style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 60),
            Container(
              child: Text(
                "Enter the code sent to your phone",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                cont(controller: e1, first: true, last: false, focusNode: f1),
                cont(controller: e2, first: false, last: false, focusNode: f2),
                cont(controller: e3, first: false, last: false, focusNode: f3),
                cont(controller: e4, first: false, last: false, focusNode: f4),
                cont(controller: e5, first: false, last: false, focusNode: f5),
                cont(controller: e6, first: false, last: true, focusNode: f6),
              ],
            ),
            SizedBox(height: 15),
            isOtpExpired
                ? Column(
                    children: [
                      Text(
                        "OTP has expired. Please request a new code.",
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
  onPressed: resendOtp, // Resend OTP when clicked
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue, // Button color
    foregroundColor: Colors.white, // Text color
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30), // Rounded corners
    ),
    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 40), // Add padding
    elevation: 5, // Shadow effect
  ),
  child: Text(
    "Request New OTP",
    style: TextStyle(
      fontSize: 16, // Text size
      fontWeight: FontWeight.bold, // Bold text
    ),
  ),
)
,
                    ],
                  )
                : Text(
                    "Time remaining: $remainingTime seconds",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
            Container(
              margin: EdgeInsets.only(top: 45, bottom: 30),
              child: MaterialButton(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                height: 50,
                onPressed: () async {
                  await verifyOtp();
                },
                color: Colors.blue,
                child: Text("Submit", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}