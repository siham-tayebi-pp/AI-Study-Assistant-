import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String authProvider;
  final DateTime createdAt;
  final String? photoURL;

  UserModel({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.authProvider,
    required this.createdAt,
    this.photoURL,
  });

  Map<String, dynamic> toMap() => {
    'uid':          uid,
    'email':        email,
    'firstName':    firstName,
    'lastName':     lastName,
    'authProvider': authProvider,
    'createdAt':    Timestamp.fromDate(createdAt),
    'photoURL':     photoURL ?? '',
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    uid:          map['uid'] ?? '',
    email:        map['email'] ?? '',
    firstName:    map['firstName'] ?? '',
    lastName:     map['lastName'] ?? '',
    authProvider: map['authProvider'] ?? 'email',
    createdAt:    (map['createdAt'] as Timestamp).toDate(),
    photoURL:     map['photoURL'],
  );
}