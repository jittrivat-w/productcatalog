import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productcatalog/presentation/bloc/chat/chat_cubit.dart';

void main() {
  group('ChatCubit.replyFor', () {
    test('replies with pricing info for price-related keywords', () {
      expect(ChatCubit.replyFor('ราคาเท่าไหร่'), contains('ราคา'));
      expect(ChatCubit.replyFor('what is the price'), contains('ราคา'));
    });

    test('replies with shipping info for shipping-related keywords', () {
      expect(ChatCubit.replyFor('จัดส่งกี่วัน'), contains('จัดส่ง'));
    });

    test('replies with return-policy info for return-related keywords', () {
      expect(ChatCubit.replyFor('อยากคืนสินค้า'), contains('คืนสินค้า'));
    });

    test('replies with a greeting for greeting keywords', () {
      expect(ChatCubit.replyFor('สวัสดีครับ'), isNotEmpty);
      expect(ChatCubit.replyFor('hello'), isNotEmpty);
    });

    test('falls back to a generic reply for unrecognized messages', () {
      final reply = ChatCubit.replyFor('asdkjhaskjdh random gibberish');
      expect(reply, isNotEmpty);
    });
  });

  group('ChatCubit', () {
    blocTest<ChatCubit, ChatState>(
      'starts with a single greeting message from the assistant',
      build: ChatCubit.new,
      verify: (cubit) {
        expect(cubit.state.messages, hasLength(1));
        expect(cubit.state.messages.single.isFromUser, isFalse);
      },
    );

    blocTest<ChatCubit, ChatState>(
      'sendMessage appends the user message immediately, then an assistant reply',
      build: ChatCubit.new,
      act: (cubit) => cubit.sendMessage('ราคาเท่าไหร่'),
      wait: const Duration(milliseconds: 1000),
      expect: () => [
        predicate<ChatState>(
          (s) => s.isAssistantTyping && s.messages.length == 2 && s.messages.last.isFromUser,
        ),
        predicate<ChatState>(
          (s) => !s.isAssistantTyping && s.messages.length == 3 && !s.messages.last.isFromUser,
        ),
      ],
    );

    blocTest<ChatCubit, ChatState>(
      'sendMessage ignores blank input',
      build: ChatCubit.new,
      act: (cubit) => cubit.sendMessage('   '),
      expect: () => <ChatState>[],
    );
  });
}
