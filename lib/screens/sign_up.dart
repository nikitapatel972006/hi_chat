import 'dart:core';

import 'package:chat_app/main.dart';
import 'package:chat_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {

  // firebase authentication
  final FirebaseAuth _auth = FirebaseAuth.instance;
  //login
  Future<void> _signin()async{
    if(!sign_up_key.currentState!.validate()) return;
    setState(() {
      isload = true;
    });
    try{
      final credit= await _auth.createUserWithEmailAndPassword(email: email.text.toString(), password: pass.text.toString());
      await credit.user!.reload();
      print('user added');
    }
    on FirebaseAuthException catch (err){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err.message ?? "registration failed")));
    }
    catch (err){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err.toString() ?? "error occured")));

    }
    finally {
      setState(() {
        isload = false;
      });
    }
  }
bool isload= false;
  bool ispass = false;
  bool isconfirm = false;
  bool isemail = false;
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();
  TextEditingController confirmpass = TextEditingController();
   final sign_up_key = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery
        .of(context)
        .size
        .height;
    double width = MediaQuery
        .of(context)
        .size
        .width;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () {
          Navigator.pop(context);
        }, icon: Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 17),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
               Image.asset('assets/logo/hi_chat_logo.png', height: height * 0.2,
                width: width * 0.8,),

            Text('Create a New  Account ',
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: height * 0.026),),

            Form(
              key:sign_up_key,

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller:email,
                      decoration: InputDecoration(
                        hintText: 'Email',
                        hintStyle: TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12)
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.02,),
                    TextFormField(
                      controller: pass,
                      obscureText: !ispass,
                      decoration: InputDecoration(
                          hintText: 'Password',
                          hintStyle: TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          suffixIcon: IconButton(onPressed: () {
                            setState(() {
                              ispass = !ispass;
                            });
                          },
                              icon: ispass ? Icon(Icons.visibility) : Icon(
                                  Icons.visibility_off))
                      ),
                    ),

                    SizedBox(height: height * 0.02,),
                    TextFormField(
                      controller: confirmpass,
                      obscureText: !isconfirm,
                      decoration: InputDecoration(
                          hintText: ' Confirm Password',
                          hintStyle: TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black12),
                          ),
                          suffixIcon: IconButton(onPressed: () {
                            setState(() {
                              isconfirm = !isconfirm;
                            });
                          },
                              icon: isconfirm ? Icon(Icons.visibility) : Icon(
                                  Icons.visibility_off))
                      ),
                    ),
                    SizedBox(height: height * 0.02,),
                    ElevatedButton(onPressed: () {
                      _signin();
                     // Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));
                    },
                        style: ElevatedButton.styleFrom(

                            backgroundColor: Color(0xFFb4324f),
                            fixedSize: Size(width, height * 0.02),
                            foregroundColor: Colors.white,
                           shape:  RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(12),
                             side: BorderSide(color: Colors.transparent)
                           )
                        ),

                        child: Text('Sign Up',
                          style: TextStyle(fontWeight: FontWeight.bold),)),
                    SizedBox(height: height * 0.005,),

                    Center(
                      child: GestureDetector(
                        onTap: () {},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/logo/google.png', width: width *
                                0.03, height: height * 0.03,),
                            SizedBox(width :width * 0.02,),
                            Text('Continue with the Google')
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.05,),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(" Already have an Account?",
                          style: TextStyle(color: Colors.grey),),
                        SizedBox( width:  width * 0.02,),
                        GestureDetector(onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                              builder: (context) => LoginScreen()));
                        },
                          child: Text('Sign in', style: TextStyle(color: Color(0xFFb4324f)),),)
                      ],
                    )
                  ],


                ))
          ],
        ),

      ),

    );
  }
}
