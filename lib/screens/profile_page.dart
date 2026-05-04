import 'package:chat_app/screens/home_page.dart';
import 'package:chat_app/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState(){
    super.initState();
    handleProfile();
  }
  final GoogleSignIn? _googleSignIn = GoogleSignIn();
  String? name , pic, email;

  Future<void> handleProfile ()async{

    try {
      final  user = await FirebaseAuth.instance.currentUser;
      if(user != null){
        setState(() {


        name = user.displayName;
        pic=user.photoURL;
        email = user.email;


        print(user.displayName);
        print(user.email);
        print(user.photoURL);
        });
      }
    }
    catch(e){
      print('error occured : ${e}');
    }
  }
  //for the logout
  Future<void> handleLogout() async{
    try{
      await FirebaseAuth.instance.signOut();
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.disconnect();
      await googleSignIn.signOut();
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));

    }
    catch(e){
      print('Logout Error $e' );
    }
  }



  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));

        }, icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Padding(padding: EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [


           Center(
             child: CircleAvatar(
               radius: size.height * 0.05,
               backgroundImage: pic != null ? NetworkImage(pic!) : null,
             child: pic == null ? Icon(Icons.person): null,),
           ),
         Text(name ?? "no name ",style: GoogleFonts.roboto(textStyle: TextStyle(fontWeight: FontWeight.bold,fontSize: size.height * 0.05,color: Colors.black)),),

          ElevatedButton(onPressed: (){handleLogout();},

              child: Text('logout'))

        ],

      ),
      ),
    );
  }
}
