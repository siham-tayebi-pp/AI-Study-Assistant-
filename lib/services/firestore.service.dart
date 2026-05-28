
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat.model.dart';
import '../models/message.model.dart';
import '../models/user.model.dart';

class FirestoreService {
final FirebaseFirestore _db = FirebaseFirestore.instance;

// ================= USERS =================

Future<void> createUserDocument({
required String uid,
required String email,
required String firstName,
required String lastName,
required String authProvider,
String? photoURL,
}) async {
final user = UserModel(
uid: uid,
email: email,
firstName: firstName,
lastName: lastName,
authProvider: authProvider,
createdAt: DateTime.now(),
photoURL: photoURL,
);

await _db.collection('users').doc(uid).set(user.toMap());
}

Stream<UserModel?> userStream(String uid) {
return _db.collection('users').doc(uid).snapshots().map((doc) {
if (!doc.exists) return null;
return UserModel.fromMap(doc.data()!);
});
}

// ================= CHATS =================

Future<String> createChat({
required String uid,
required String firstMessage,
}) async {
final ref = _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc();

final chat = ChatModel(
id: ref.id,
title: firstMessage.length > 30
? firstMessage.substring(0, 30)
    : firstMessage,
lastMessage: firstMessage,
createdAt: DateTime.now(),
updatedAt: DateTime.now(),
);

await ref.set(chat.toMap());

return ref.id;
}

Stream<List<ChatModel>> chatsStream(String uid) {
return _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .orderBy('updatedAt', descending: true)
    .snapshots()
    .map((snapshot) {
return snapshot.docs
    .map((e) => ChatModel.fromMap(e.data()))
    .toList();
});
}

Future<void> updateChat({
required String uid,
required String chatId,
required String lastMessage,
}) async {
await _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc(chatId)
    .update({
'lastMessage': lastMessage,
'updatedAt': Timestamp.now(),
});
}

Future<void> deleteChat(String uid, String chatId) async {
final messages = await _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc(chatId)
    .collection('messages')
    .get();

final batch = _db.batch();

for (var doc in messages.docs) {
batch.delete(doc.reference);
}

batch.delete(
_db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc(chatId),
);

await batch.commit();
}

// ================= MESSAGES =================

Future<void> saveMessage({
required String uid,
required String chatId,
required MessageModel message,
}) async {
await _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc(chatId)
    .collection('messages')
    .doc(message.id)
    .set(message.toMap());
}

Stream<List<MessageModel>> messagesStream({
required String uid,
required String chatId,
}) {
return _db
    .collection('users')
    .doc(uid)
    .collection('chats')
    .doc(chatId)
    .collection('messages')
    .orderBy('timestamp')
    .snapshots()
    .map((snapshot) {
return snapshot.docs
    .map((e) => MessageModel.fromMap(e.data()))
    .toList();
});
}
}

