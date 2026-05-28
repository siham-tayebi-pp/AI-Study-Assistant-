
import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType {
text,
image,
pdf,
}

class MessageModel {
final String id;
final String content;
final bool isUser;
final DateTime timestamp;
final MessageType type;

final String? fileUrl;
final String? fileName;

MessageModel({
required this.id,
required this.content,
required this.isUser,
required this.timestamp,
this.type = MessageType.text,
this.fileUrl,
this.fileName,
});

Map<String, dynamic> toMap() {
return {
'id': id,
'content': content,
'isUser': isUser,
'timestamp': Timestamp.fromDate(timestamp),
'type': type.name,
'fileUrl': fileUrl,
'fileName': fileName,
};
}

factory MessageModel.fromMap(Map<String, dynamic> map) {
return MessageModel(
id: map['id'] ?? '',
content: map['content'] ?? '',
isUser: map['isUser'] ?? true,
timestamp: (map['timestamp'] as Timestamp).toDate(),
type: MessageType.values.firstWhere(
(e) => e.name == map['type'],
orElse: () => MessageType.text,
),
fileUrl: map['fileUrl'],
fileName: map['fileName'],
);
}
}
