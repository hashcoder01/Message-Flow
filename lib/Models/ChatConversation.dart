import 'package:flutter/material.dart';

class ChatConversation {
  const ChatConversation({
    required this.name,
    required this.message,
    required this.time,
    required this.date,
    required this.unread,
    required this.initials,
    required this.color,
    this.isGroup = false,
    this.conversationId,
    this.peerUid,
    this.lastMessageAt,
  });

  final String name;
  final String message;
  final String time;
  final String date;
  final int unread;
  final String initials;
  final Color color;
  final bool isGroup;
  final String? conversationId;
  final String? peerUid;
  final DateTime? lastMessageAt;
}
