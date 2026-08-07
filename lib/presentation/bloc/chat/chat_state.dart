part of 'chat_cubit.dart';

final class ChatState extends Equatable {
  const ChatState({this.messages = const [], this.isAssistantTyping = false});

  final List<ChatMessage> messages;
  final bool isAssistantTyping;

  ChatState copyWith({List<ChatMessage>? messages, bool? isAssistantTyping}) {
    return ChatState(
      messages: messages ?? this.messages,
      isAssistantTyping: isAssistantTyping ?? this.isAssistantTyping,
    );
  }

  @override
  List<Object?> get props => [messages, isAssistantTyping];
}
