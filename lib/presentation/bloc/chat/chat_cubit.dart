import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/chat_message.dart';

part 'chat_state.dart';

const _assistantReplyDelay = Duration(milliseconds: 900);

/// Simulated store-assistant chat: replies are canned/keyword-based and
/// generated entirely on-device — there is no live chat backend to talk to.
class ChatCubit extends Cubit<ChatState> {
  ChatCubit()
      : super(
          ChatState(
            messages: [
              ChatMessage(
                text: 'สวัสดีค่ะ ยินดีต้อนรับ 😊 มีอะไรให้ผู้ช่วยร้านค้าช่วยไหมคะ',
                isFromUser: false,
                timestamp: DateTime.now(),
              ),
            ],
          ),
        );

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMessage = ChatMessage(text: trimmed, isFromUser: true, timestamp: DateTime.now());
    emit(state.copyWith(messages: [...state.messages, userMessage], isAssistantTyping: true));

    await Future.delayed(_assistantReplyDelay);
    if (isClosed) return;

    final reply = ChatMessage(
      text: replyFor(trimmed),
      isFromUser: false,
      timestamp: DateTime.now(),
    );
    emit(state.copyWith(messages: [...state.messages, reply], isAssistantTyping: false));
  }

  /// Exposed as a static, pure function so the reply logic can be unit
  /// tested without driving the async typing-indicator flow.
  static String replyFor(String message) {
    final text = message.toLowerCase();

    if (_containsAny(text, ['สวัสดี', 'หวัดดี', 'hello', 'hi'])) {
      return 'สวัสดีค่ะ มีสินค้าตัวไหนที่สนใจเป็นพิเศษไหมคะ';
    }
    if (_containsAny(text, ['ราคา', 'price', 'ถูก', 'แพง', 'ส่วนลด', 'discount'])) {
      return 'ดูราคาและส่วนลดของสินค้าแต่ละชิ้นได้ที่หน้ารายละเอียดสินค้าเลยค่ะ อัปเดตตามหน้าร้านจริง';
    }
    if (_containsAny(text, ['จัดส่ง', 'ส่งของ', 'shipping', 'delivery', 'ส่งกี่วัน'])) {
      return 'ระยะเวลาจัดส่งของแต่ละสินค้าดูได้ในหน้ารายละเอียดสินค้า ช่อง "การจัดส่ง" เลยค่ะ';
    }
    if (_containsAny(text, ['คืนสินค้า', 'คืนของ', 'return', 'refund', 'เปลี่ยนสินค้า'])) {
      return 'นโยบายการคืนสินค้าของแต่ละชิ้นระบุไว้ในหน้ารายละเอียดสินค้า ช่อง "นโยบายการคืนสินค้า" ค่ะ';
    }
    if (_containsAny(text, ['ตะกร้า', 'cart', 'สั่งซื้อ', 'checkout', 'ชำระเงิน'])) {
      return 'กดปุ่ม "เพิ่มลงตะกร้า" ที่หน้ารายละเอียดสินค้า แล้วไปที่แท็บตะกร้าเพื่อกดสั่งซื้อได้เลยค่ะ';
    }
    if (_containsAny(text, ['ขอบคุณ', 'thank'])) {
      return 'ยินดีค่ะ ขอบคุณที่ใช้บริการนะคะ 🙏';
    }
    return 'ขอบคุณสำหรับข้อความค่ะ ทีมงานได้รับเรื่องแล้ว หากต้องการสอบถามเรื่องสินค้า ลองพิมพ์คำว่า "ราคา" "จัดส่ง" หรือ "คืนสินค้า" ได้เลยค่ะ';
  }

  static bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }
}
