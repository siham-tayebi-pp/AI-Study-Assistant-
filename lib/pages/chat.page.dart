
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/chat.model.dart';
import '../models/message.model.dart';
import '../services/ai.service.dart';
import '../services/firestore.service.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatefulWidget {

final String? chatId;
final String title;

const ChatPage({
super.key,
required this.chatId,
required this.title,
});

@override
State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

final _controller = TextEditingController();

final _firestoreService = FirestoreService();
final _aiService = AiService();

final _scrollController = ScrollController();

String? _currentChatId;

bool _isLoading = false;

@override
void initState() {
super.initState();

_currentChatId = widget.chatId;
}

Future<void> _sendMessage() async {

final text = _controller.text.trim();

if (text.isEmpty || _isLoading) return;

final uid = FirebaseAuth.instance.currentUser!.uid;

_controller.clear();

setState(() {
_isLoading = true;
});

try {

// CREATE CHAT
if (_currentChatId == null) {

_currentChatId = await _firestoreService.createChat(
uid: uid,
firstMessage: text,
);

setState(() {});
}

// USER MESSAGE
final userMessage = MessageModel(
id: const Uuid().v4(),
content: text,
isUser: true,
timestamp: DateTime.now(),
);

await _firestoreService.saveMessage(
uid: uid,
chatId: _currentChatId!,
message: userMessage,
);

await _firestoreService.updateChat(
uid: uid,
chatId: _currentChatId!,
lastMessage: text,
);

// HISTORY
final history = await _firestoreService
    .messagesStream(
uid: uid,
chatId: _currentChatId!,
)
    .first;

// AI
final response = await _aiService.sendMessage(
history,
text,
);

final aiMessage = MessageModel(
id: const Uuid().v4(),
content: response,
isUser: false,
timestamp: DateTime.now(),
);

await _firestoreService.saveMessage(
uid: uid,
chatId: _currentChatId!,
message: aiMessage,
);

} catch (e) {

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(e.toString()),
),
);

} finally {

setState(() {
_isLoading = false;
});
}
}

@override
Widget build(BuildContext context) {

final uid = FirebaseAuth.instance.currentUser!.uid;

return Scaffold(

drawer: Drawer(

child: SafeArea(

child: Column(

children: [

Container(
width: double.infinity,
padding: const EdgeInsets.all(20),
color: Colors.deepPurple,

child: const Text(
"Mes Conversations",
style: TextStyle(
color: Colors.white,
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
),

Padding(
padding: const EdgeInsets.all(12),

child: SizedBox(
width: double.infinity,

child: ElevatedButton.icon(

style: ElevatedButton.styleFrom(
backgroundColor: Colors.deepPurple,
),

onPressed: () {

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const ChatPage(
chatId: null,
title: "Nouveau Chat",
),
),
);
},

icon: const Icon(Icons.add, color: Colors.white),

label: const Text(
"Nouveau Chat",
style: TextStyle(color: Colors.white),
),
),
),
),

Expanded(

child: StreamBuilder<List<ChatModel>>(

stream: _firestoreService.chatsStream(uid),

builder: (context, snapshot) {

if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(),
);
}

final chats = snapshot.data!;

if (chats.isEmpty) {
return const Center(
child: Text("Aucune conversation"),
);
}

return ListView.builder(

itemCount: chats.length,

itemBuilder: (context, index) {

final chat = chats[index];

final isSelected =
chat.id == _currentChatId;

return ListTile(

selected: isSelected,

selectedTileColor:
Colors.deepPurple.shade50,

leading: const Icon(
Icons.chat_bubble_outline,
),

title: Text(
chat.title,
maxLines: 1,
overflow: TextOverflow.ellipsis,
),

subtitle: Text(
chat.lastMessage,
maxLines: 1,
overflow: TextOverflow.ellipsis,
),

trailing: IconButton(

icon: const Icon(
Icons.delete,
color: Colors.red,
),

onPressed: () async {

await _firestoreService.deleteChat(
uid,
chat.id,
);

if (chat.id == _currentChatId) {

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const ChatPage(
chatId: null,
title: "Nouveau Chat",
),
),
);
}
},
),

onTap: () {

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => ChatPage(
chatId: chat.id,
title: chat.title,
),
),
);
},
);
},
);
},
),
),
],
),
),
),

appBar: AppBar(

backgroundColor: Colors.deepPurple,

title: Text(
widget.title,
style: const TextStyle(color: Colors.white),
),
  actions: [
    ElevatedButton(
      onPressed: () {
        Navigator.pushNamed(context, '/home');
      },
      child: const Text("Go Home"),
    ),
  ],
),

body: Column(

children: [

Expanded(

child: _currentChatId == null

? const Center(
child: Text(
"Commencez une conversation",
),
)

    : StreamBuilder<List<MessageModel>>(

stream: _firestoreService.messagesStream(
uid: uid,
chatId: _currentChatId!,
),

builder: (context, snapshot) {

if (!snapshot.hasData) {

return const Center(
child: CircularProgressIndicator(),
);
}

final messages = snapshot.data!;

if (messages.isEmpty) {

return const Center(
child: Text("Aucun message"),
);
}

return ListView.builder(

controller: _scrollController,

padding: const EdgeInsets.all(12),

itemCount: messages.length,

itemBuilder: (context, index) {

return MessageBubble(
message: messages[index],
);
},
);
},
),
),

if (_isLoading)
const Padding(
padding: EdgeInsets.all(10),
child: CircularProgressIndicator(),
),

Container(

padding: const EdgeInsets.all(12),

decoration: BoxDecoration(
color: Colors.white,
boxShadow: [
BoxShadow(
blurRadius: 10,
color: Colors.black12,
)
],
),

child: Row(

children: [

Expanded(

child: TextField(

controller: _controller,

decoration: InputDecoration(

hintText: "Pose une question...",

filled: true,

fillColor: Colors.grey.shade100,

border: OutlineInputBorder(
borderRadius: BorderRadius.circular(20),
borderSide: BorderSide.none,
),
),
),
),

const SizedBox(width: 10),

CircleAvatar(

backgroundColor: Colors.deepPurple,

child: IconButton(

onPressed: _sendMessage,

icon: const Icon(
Icons.send,
color: Colors.white,
),
),
),
],
),
),
],
),
);
}
}
