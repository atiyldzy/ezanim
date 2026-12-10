import 'package:flutter/material.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? actionTitle;
  final String? actionType;
  final IconData? actionIcon;
  final bool isNotice;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionTitle,
    this.actionType,
    this.actionIcon,
    this.isNotice = false,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    String? actionTitle,
    String? actionType,
    IconData? actionIcon,
    bool? isNotice,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      actionTitle: actionTitle ?? this.actionTitle,
      actionType: actionType ?? this.actionType,
      actionIcon: actionIcon ?? this.actionIcon,
      isNotice: isNotice ?? this.isNotice,
    );
  }
}
