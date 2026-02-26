import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final Timestamp createdAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });
  factory NoteModel.fromjson(Map<String, dynamic> json, String docId) {
    return NoteModel(
      id: docId,
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      createdAt: (json['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }
  Map<String, dynamic> tojson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt,
    };
  }
}
