import 'package:chat_app/main.dart';
import 'package:chat_app/model/user_model.dart';
import 'package:flutter/material.dart';
import 'sign_up.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool ispass = false;
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();
  bool isemail = false;
  bool isload = false;
  final _loginkey = GlobalKey<FormState>();
//firebase login
  FirebaseAuth _auth = FirebaseAuth.instance;
 final GoogleSignIn _googleSignIn = GoogleSignIn();
  void _login() async{
    if(!_loginkey.currentState!.validate()) return;
    setState(() {
      isload = true;
    });
    try {
   final result =await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.toString(), password: pass.text.toString());
  await saveUsertoFirestore(result.user!);
  Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));

    } on FirebaseAuthException catch (e) {
      String msg;
      switch(e.code) {
        case 'user-not-found':
          msg= 'no user found with this';
          break;
        case 'wrong-password':
          msg= 'password is wrong';
          break;
        case 'invalid-email':
          msg = 'email is invalid';
          break;
        case 'invalid-credential':
          msg ='email or password is incorrect';
          break;
        default :
          msg = "login failed";

      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    }
    catch (err){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('something went wrong')));
    }
    finally{
      setState(() {
        isload = false;
      });
    }

  }
  //login with the google
 Future<UserCredential?> googlesignin ()async {
   setState(() {
      isload=true;
    });
    try{
await _googleSignIn.signOut();
  final  GoogleSignInAccount?  googleUser = await _googleSignIn.signIn();
   if(googleUser == null) return null;
   final googleAuth = await googleUser.authentication;
   final credit  = GoogleAuthProvider.credential(
       accessToken: googleAuth.accessToken,
       idToken: googleAuth.idToken);
   final result = await _auth.signInWithCredential(credit);

  // print(result);
   await saveUsertoFirestore(result.user!);
   print('user login');
return result;

    }
    catch (e){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('login Failed')));
      return null;

    }
    finally {
      setState(() {
        isload = false;
      });
    }
 }
 //save in the firestore

  Future<void> saveUsertoFirestore (User user)async{
    UserModel usermodel = UserModel(
        uid:user.uid,
        name: user.displayName ?? '',
        email: user.email ?? '',
      photo: user.photoURL ?? ''

    );
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(usermodel.toMap());

  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){Navigator.pop(context);}, icon: Icon(Icons.arrow_back_ios),
      ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12,vertical: 17),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset('assets/logo/hi_chat_logo.png',height:height * 0.2  , width:  width * 0.8,),
              Text('Login to your Account ',style: TextStyle(fontWeight: FontWeight.bold,fontSize: height * 0.026),),
              Form(
                key: _loginkey,

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                  TextFormField(
                    controller:email,
                  decoration: InputDecoration(
                  hintText: 'Email',
                      hintStyle: TextStyle( fontWeight: FontWeight.bold,fontSize: 12,color: Colors.grey),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.transparent)
                      ),
                    focusedBorder:  OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.transparent),
                    ),
                    enabledBorder:  OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.transparent),
                    ),
                  ),
                  ),

                      SizedBox(height: height * 0.002,),
                      TextFormField(
                        controller: pass,
                        obscureText: !ispass,
                        decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.transparent),
                            ),
                            focusedBorder:  OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.transparent),
                            ),
                            enabledBorder:  OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.transparent),
                            ),
                            suffixIcon: IconButton(onPressed: (){
                              setState(() {
                                ispass = !ispass;
                              });
                            }, icon: ispass  ? Icon(Icons.visibility): Icon(Icons.visibility_off))
                        ),
                      ),
                      SizedBox(height:  height * 0.002,),
                      ElevatedButton(onPressed: (){_login();},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFb4324f),
                            fixedSize: Size(width, height * 0.002),
                            foregroundColor: Colors.white
                          ),
                          child: Text('Sign In',style: TextStyle(fontWeight: FontWeight.bold),)),
                      SizedBox(height: height * 0.005,),

                       Center(
                         child: GestureDetector(
                           onTap: () async {
                             final user = await googlesignin();
                             if (user != null) {
                               Navigator.pushReplacement(
                                   context, MaterialPageRoute(
                                   builder: (context) => HomePage()));
                             }
                           }
                             // final user = await googlesignin();
                             // if(user != null){
                             //   Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));
                             // }
                           ,
                           child: Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [
                             Image.asset('assets/logo/google.png',width: width * 0.03,height: height * 0.03,),
                               SizedBox( height:  height * 0.02,),
                               Text('Continue with the Google')
                             ],
                           ),
                         ),
                       ),
                      SizedBox(height: height * 0.05,),
        
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an Account?",style: TextStyle(color: Colors.grey),),
                          GestureDetector(onTap : (){
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> SignUp()));
                          },
                          child: Text('Sign Up',style: TextStyle(color: Color(0xFFb4324f)),),)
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




