import 'package:flutter/material.dart';

class UserContact {
  const UserContact({
    required this.name,
    required this.email,
    required this.initials,
    required this.color,
  });

  final String name;
  final String email;
  final String initials;
  final Color color;
}