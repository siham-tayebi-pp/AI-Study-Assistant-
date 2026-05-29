import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NoteCardWidget extends StatelessWidget {
  final String title;
  final String content;
  final Timestamp? updatedAt;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const NoteCardWidget({
    super.key,
    required this.title,
    required this.content,
    required this.updatedAt,
    required this.onDelete,
    required this.onEdit,
  });

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "À l'instant";
    DateTime date = timestamp.toDate();
    // Format : jour/mois/année (tu peux personnaliser ce format selon tes besoins)
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.withOpacity(0.1),
          child: const Icon(Icons.note, color: Colors.deepPurple),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(content, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(
              "Modifié le : ${_formatDate(updatedAt)}",
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text("Modifier")),
            const PopupMenuItem(
              value: 'delete',
              child: Text("Supprimer", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}