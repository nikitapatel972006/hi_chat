import 'package:chat_app/screens/profile_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chat_page.dart';
import 'chat_screen.dart';
import 'package:chat_app/model/user_model.dart';
import 'package:chat_app/utils/chat_util.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return DefaultTabController(length: 3,
        child: Scaffold(
      appBar: AppBar(
        leading: Image.asset('assets/logo/hi_chat_logo.png',height:height * 0.003 ,width: width * 0.004,color: Colors.white,),
        title: Text('HiChat',style: GoogleFonts.roboto(textStyle: TextStyle(fontWeight: FontWeight.bold)),),
       //backgroundColor: Colors.white,
        backgroundColor: Color(0xFFb4324f),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: (){}, icon: Icon(Icons.search)),

          IconButton(onPressed: (){

            Navigator.push(context,MaterialPageRoute(builder: (context)=>ProfilePage()));

          },
              icon: Icon(Icons.person,))
        ],
        bottom: TabBar(

            unselectedLabelStyle: GoogleFonts.roboto(textStyle: TextStyle(fontWeight: FontWeight.bold,color: Colors.white70,fontSize: width * 0.05)),
            indicatorColor: Colors.white,
            labelStyle: GoogleFonts.roboto(textStyle: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: width * 0.05)),
            tabs: [
          Tab(text: 'Chats',),
          Tab(text: 'Status',),
          Tab(text: 'Call',),


        ]),


      ),
        body: TabBarView(children: [
          chatScreen(),
          Text('stauts'),
          Text('call')
        ]),

      )

    );
  }
}


