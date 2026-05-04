const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendChatNotification = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onCreate(async (snap, context) => {
      try {
        const messageData = snap.data();

        const senderId = messageData.senderId;
        const receiverId = messageData.receiverId;
        const text = messageData.msgDesc;

        //  Get receiver data
        const receiverDoc = await admin.firestore()
            .collection("users")
            .doc(receiverId)
            .get();

        if (!receiverDoc.exists) return null;

        const receiverData = receiverDoc.data();
        const token = receiverData.fcmToken;

        if (!token) return null;

        //  Get sender name
        const senderDoc = await admin.firestore()
            .collection("users")
            .doc(senderId)
            .get();

        const senderName = senderDoc.data().name || "New Message";

        //  Notification payload
        const payload = {
          notification: {
            title: senderName,
            body: text,
          },
          data: {
            senderId: senderId,
            chatId: context.params.chatId,
          },
        };

        //  Send notification
        await admin.messaging().sendToDevice(token, payload);

        console.log("Notification sent successfully");

        return null;
      } catch (error) {
        console.error("Error sending notification:", error);
        return null;
      }
    });
