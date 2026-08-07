import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  const ChatMessage({required this.text, required this.isFromUser, required this.timestamp});

  final String text;
  final bool isFromUser;
  final DateTime timestamp;

  @override
  List<Object?> get props => [text, isFromUser, timestamp];
}
