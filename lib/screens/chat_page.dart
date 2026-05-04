import 'dart:io';

import 'package:chat_app/main.dart';
import 'package:chat_app/model/message_model.dart';
import 'package:chat_app/screens/home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/utils/chat_util.dart';
import 'package:chat_app/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';


class ChatPage extends StatefulWidget {
  final String user;
  final String name;

  const ChatPage({super.key, required this.user,required this.name});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

  late final TextEditingController messageController = TextEditingController();
  final currentUser = FirebaseAuth.instance.currentUser!;

  late String chatId;
File? galleryfile;
final picker = ImagePicker();
  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp()
      });
    }
    chatId = ChatId(currentUser.uid, widget.user);
  }

  @override
  void dispose() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp()
      });
    }
    super.dispose();
  }


  void sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    MessageModel message = MessageModel(
      senderId: currentUser.uid,
      receiverId: widget.user,
      msgDesc: text,
      sendTime: Timestamp.now(),
    );

    final chatRef =
    FirebaseFirestore.instance.collection('chats').doc(chatId);


    await chatRef.collection('messages').add(message.toMap());


    await chatRef.set({
      'participants': [currentUser.uid, widget.user],
      'lastMessage': text,
      'lastTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    messageController.clear();
  }

  final GlobalKey<NavigatorState> navigatorkey = GlobalKey<NavigatorState>();
  void handleNotification(  msg)async{
    final senderId = msg.data['senderId'];
    final chatId = msg.data['chatId'];

    if(senderId != null && chatId != null){
      navigatorkey.currentState!.push(MaterialPageRoute(builder: (context)=>ChatPage(user: senderId, name: chatId)));
    }

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
          leading: IconButton(onPressed: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => HomePage()));
          }, icon: Icon(Icons.arrow_back_ios)),
          title: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(
                  widget.user).snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Text('Loading..');
                }
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final name = data['name'] ?? "no name";
                final isonline = data['isOnline'] ?? false;
                final lastSeen = data['lastSeen'];
                final photo = data['photo'] ?? null;

                String statusText = "";

                if (isonline) {
                  statusText = 'Online';
                }
                else if (lastSeen != null) {
                  final time = (lastSeen as Timestamp).toDate();
                  statusText = 'Last Seen ${time.hour}:${time.minute}';
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: photo != null
                              ? NetworkImage(photo)
                              : null,),
                        SizedBox(width: 10,),
                        // child: Icon(Icons.person),),
                        //CircleAvatar(backgroundImage:  photo  ? NetworkImage(photo):null,
                        // child: Icon(Icons.person)),
                        Text(name),
                      ],
                    ),
                    Text(statusText, style: TextStyle(fontSize: 12),)
                  ],
                );
              })


        //leading: CircleAvatar(backgroundImage: NetworkImage(photo),),
      ),
      body: Column(
        children: [


          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(chatId)
                  .collection('messages')
                  .orderBy('sendTime', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return Center(child: Text("No messages yet"));
                }

                return ListView.builder(
                  scrollDirection: Axis.vertical,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data =
                    messages[index].data() as Map<String, dynamic>;

                    final message = MessageModel.fromMap(data);
                    final time = message.sendTime.toDate().hour;


                    final isMe =
                        message.senderId == currentUser.uid;

                    return Stack(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      children: [
                        Container(
                        margin: EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Color(0xFFb4324f)
                              : Colors.black12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child:
                            Column(
                              children: [
                                Text(message.msgDesc,style: TextStyle(color: isMe ? Colors.white : Colors.black),),
                                isMe ?
                                Text('${time}.${message.sendTime.toDate().minute}',style: TextStyle(color: Colors.white),textAlign: TextAlign.end,)
                                    :
                                Text('${time}.${message.sendTime.toDate().minute}',style: TextStyle(color: Colors.black),textAlign: TextAlign.end,)
                              ],
                            )

                      ),
                  ]
                    );
                  },
                );
              },
            ),
          ),


          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextField(
                    controller: messageController,
                    onChanged: (value) async {
                      final chatref = FirebaseFirestore.instance.collection(
                          'chats').doc(chatId);
                      await chatref.set({
                        'typing': value.isNotEmpty ? currentUser.uid : '',

                      },);
                    },


                    decoration: InputDecoration(
                      hintText: "Type message...",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.transparent)
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(onPressed: (){
                _showpicker(context: context);

              }, icon: Icon(Icons.add_a_photo)),
              IconButton(
                onPressed: () {
                  sendMessage();
                  handleNotification(messageController.text.toString());
                },

                icon: Icon(Icons.send, color: Color(0xFFb4324f)),),

            ],
          )
        ],
      ),
    );
  }

  void _showpicker ({required BuildContext context}){
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context){
          return SafeArea(child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
              title: Text('photo ibrary'),
                onTap: (){
                  getImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },

              ),


            ],
          ));
        });


  }

  Future getImage (ImageSource img)async{
    final pickedfile = await picker.pickImage(source:img);
    XFile ? xfilepick = pickedfile;
    setState(() {
      if(xfilepick != null){
      galleryfile = File(pickedfile!.path);

      }
      else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('nothing is selected')));
      }
    });
  }
}