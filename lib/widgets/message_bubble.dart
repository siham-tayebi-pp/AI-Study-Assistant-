import 'package:flutter/material.dart';
import '../models/message.model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [

            // Fichier joint (image ou PDF)
            if (message.fileUrl != null) ...[
              if (message.type == MessageType.image)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(message.fileUrl!,
                      width: 220, height: 160, fit: BoxFit.cover),
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.deepPurple.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.red),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(message.fileName ?? 'document.pdf',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
            ],

            // Bulle de texte
            if (message.content.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: isUser ? Colors.deepPurple : Colors.grey.shade200,
                  borderRadius: BorderRadius.only(
                    topLeft:     const Radius.circular(16),
                    topRight:    const Radius.circular(16),
                    bottomLeft:  Radius.circular(isUser ? 16 : 0),
                    bottomRight: Radius.circular(isUser ? 0  : 16),
                  ),
                ),
                child: Text(
                  message.content,
                  style: TextStyle(
                    color:    isUser ? Colors.white : Colors.black87,
                    fontSize: 15,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}