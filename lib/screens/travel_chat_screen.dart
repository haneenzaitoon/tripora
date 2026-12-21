import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';

import '../models/travel_message.dart';
import '../services/travel_chat_service.dart';
import '../theme.dart';
import '../widgets/trip_panel.dart';

// Bonus - Travel Chat Screen: شاشة محادثة جماعية بين الحسابات المسجلة.
class TravelChatScreen extends StatefulWidget {
  const TravelChatScreen({super.key});

  @override
  State<TravelChatScreen> createState() => _TravelChatScreenState();
}

// State: الاحتفاظ بنص الرسالة ورقم المستخدم والـ Stream وحالة الإرسال.
class _TravelChatScreenState extends State<TravelChatScreen> {
  final _controller = TextEditingController();
  final _service = TravelChatService();
  final _imagePicker = ImagePicker();
  late final String? _uid;
  late Stream<List<TravelMessage>> _messages;
  bool _sending = false;

  // عند فتح الشات نقرأ UID للحساب الحالي ونبدأ متابعة الرسائل.
  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid;
    _messages = _service.watchMessages();
  }

  // Send Message: قراءة النص، منع الإرسال الفارغ أو المتكرر وإرساله باستخدام الـ Service.
  Future<void> _send() async {
    final text = _controller.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() => _sending = true);
    try {
      // حفظ الرسالة في Firestore ثم مسح النص من حقل الكتابة بعد النجاح.
      await _service.sendMessage(text);
      if (mounted) _controller.clear();
    // Error Handling: إظهار رسالة خطأ لو الإرسال فشل.
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send message. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendImage() async {
    if (_sending) return;
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (image == null) return;
      setState(() => _sending = true);
      final extension = image.name.split('.').last.toLowerCase();
      await _service.sendImageMessage(
        bytes: await image.readAsBytes(),
        fileName: image.name,
        contentType: switch (extension) {
          'png' => 'image/png',
          'webp' => 'image/webp',
          'gif' => 'image/gif',
          'heic' || 'heif' => 'image/heic',
          _ => 'image/jpeg',
        },
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send image: $error')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // تنظيف TextEditingController بعد إغلاق الشاشة.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // UI: تصميم شاشة الشات الجماعي وإظهار رسالة لو المستخدم مش مسجل دخول.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Chat')),
      body: _uid == null
          ? const Center(child: Text('Please sign in to join the chat.'))
          : SafeArea(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.yellow,
                      border: Border.all(color: AppTheme.ink, width: 2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Group chat • All signed-in travelers can read messages.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.ink),
                    ),
                  ),
                  Expanded(
                    // Real-Time Chatting: StreamBuilder يعرض الرسائل الجديدة تلقائياً بدون Refresh.
                    child: StreamBuilder<List<TravelMessage>>(
                      stream: _messages,
                      builder: (context, snapshot) {
                        // Error / Retry: عرض خطأ تحميل الرسائل مع إعادة المحاولة.
                        if (snapshot.hasError) {
                          return TripsError(
                            message: 'Could not load messages.',
                            onRetry: () => setState(
                              () => _messages = _service.watchMessages(),
                            ),
                          );
                        }
                        // Loading: إظهار مؤشر تحميل قبل وصول الرسائل.
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final messages = snapshot.data!;
                        // Empty State: رسالة تشجع المستخدم يبدأ المحادثة لو مفيش رسائل.
                        if (messages.isEmpty) {
                          return const Center(child: Text('Start the conversation!'));
                        }
                        // عرض الرسائل في ListView مع وضع الأحدث في أسفل المحادثة.
                        return ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            return _messageBubble(message);
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          // حقل كتابة رسالة جديدة، بحد أقصى 500 حرف.
                          child: TextField(
                            controller: _controller,
                            readOnly: _sending,
                            maxLength: 500,
                            maxLines: 3,
                            minLines: 1,
                            decoration: const InputDecoration(
                              hintText: 'Type a message...',
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Attach photo',
                          onPressed: _sending ? null : _sendImage,
                          icon: const Icon(Icons.attach_file_rounded),
                        ),
                        // زر إرسال الرسالة؛ يتعطل أثناء الإرسال لحد ما العملية تخلص.
                        IconButton.filled(
                          tooltip: 'Send message',
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.violet,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _sending ? null : _send,
                          icon: _sending
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // تصميم فقاعة الرسالة: تحديد صاحب الرسالة والاسم والتوقيت وحالة الإرسال.
  Widget _messageBubble(TravelMessage message) {
    // مقارنة UID المرسل بالحساب الحالي: رسالتي يمين وأخضر، ورسائل الآخرين شمال وأبيض.
    final mine = message.senderId == _uid;
    final time = message.sentAt == null
        ? ''
        : MaterialLocalizations.of(context)
            .formatTimeOfDay(TimeOfDay.fromDateTime(message.sentAt!));
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mine ? AppTheme.mint : Colors.white,
          border: Border.all(color: AppTheme.ink, width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.hardShadow(2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mine ? 'You' : message.senderName,
                style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.violet,
                )),
            if (message.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  message.imageUrl,
                  width: MediaQuery.sizeOf(context).width * 0.58,
                  height: 180,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : SizedBox(
                          width: MediaQuery.sizeOf(context).width * 0.58,
                          height: 150,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                  errorBuilder: (_, __, ___) => SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.58,
                    height: 90,
                    child: const Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              ),
            ],
            if (message.text.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(message.text, style: const TextStyle(fontSize: 16, color: AppTheme.ink)),
            ],
            const SizedBox(height: 4),
            // لو الحفظ لم يتأكد بعد، نعرض Sending بدلاً من وقت الإرسال.
            Text(message.pending ? 'Sending...' : time,
                style: const TextStyle(fontSize: 11, color: AppTheme.ink)),
          ],
        ),
      ),
    );
  }
}
