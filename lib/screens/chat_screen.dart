import 'package:chat_app/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/screens/chat_page.dart';
import 'package:chat_app/utils/chat_util.dart';

Widget chatScreen() {
  final currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    return const Center(child: Text("User not logged in"));
  }

  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('users').snapshots(),
    builder: (context, snapshot) {


      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Center(child: Text('No users found'));
      }

      final users = snapshot.data!.docs;

      return ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final data = users[index].data() as Map<String, dynamic>;

          final otherUserId = data['uid'];
         final currentId = data['uid'];
         if(currentId == null || currentId is !String){
           return SizedBox();
         }

          if (otherUserId == currentUser.uid) {
            return const SizedBox();
          }

          final name = data['name'] ?? 'No Name';
          final photo = data['photo'] ?? '';

          //chats

          return ListTile(
            leading: CircleAvatar(
              backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
              child: photo.isEmpty ? const Icon(Icons.person) : null,
            ),
            title: Text(name),

            onTap: () {
              final chatID = ChatId(currentUser.uid, otherUserId);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatPage(
                    user: currentId,
                    name:name,

                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

