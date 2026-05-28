
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
final String id;
final String title;
final String lastMessage;
final DateTime createdAt;
final DateTime updatedAt;

ChatModel({
required this.id,
required this.title,
required this.lastMessage,
required this.createdAt,
required this.updatedAt,
});

Map<String, dynamic> toMap() {
return {
'id': id,
'title': title,
'lastMessage': lastMessage,
'createdAt': Timestamp.fromDate(createdAt),
'updatedAt': Timestamp.fromDate(updatedAt),
};
}

factory ChatModel.fromMap(Map<String, dynamic> map) {
return ChatModel(
id: map['id'] ?? '',
title: map['title'] ?? '',
lastMessage: map['lastMessage'] ?? '',
createdAt: (map['createdAt'] as Timestamp).toDate(),
updatedAt: (map['updatedAt'] as Timestamp).toDate(),
);
}
}
