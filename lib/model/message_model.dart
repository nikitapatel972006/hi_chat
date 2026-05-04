
import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {

  final String msgDesc;
  final Timestamp sendTime;
  final String senderId;
  final String receiverId;


  MessageModel ({

    required this.msgDesc,
    required this.sendTime,
    required this.senderId,
    required this.receiverId,

});
  factory MessageModel.fromMap(Map<String,dynamic> data ) {
    return MessageModel(

        msgDesc: data['msgDesc'] ?? '',
        sendTime: data['sendTime']?? DateTime.now(),
        senderId: data['senderId']  ?? '',
        receiverId: data['receiverId'] ?? '',

    );

  }
  Map<String,dynamic> toMap(){
    return {
     // 'msgId':msgId,
      'msgDesc':msgDesc,
      'sendTime':sendTime,
      'senderId':senderId,
      'receiverId':receiverId,

    };

}

}