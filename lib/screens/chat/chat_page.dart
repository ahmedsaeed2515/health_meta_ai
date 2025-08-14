import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
import '../../models/chat/chat_message_model.dart';
import '../../services/api/chat_service.dart';

class SmartAIChatPage extends StatefulWidget {
  const SmartAIChatPage({super.key});

  @override
  State<SmartAIChatPage> createState() => _SmartAIChatPageState();
}

class _SmartAIChatPageState extends State<SmartAIChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  List<ChatMessage> _messages = <ChatMessage>[];
  final String _language = 'ar'; // استخدم Provider لاحقًا

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    // جلب الرسائل من ChatService
    final ChatService service = ChatService();
    // Use stream to get messages
    service.streamChatHistory().listen((List<ChatMessage> msgs) {
      setState(() {
        _messages = msgs;
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final ChatMessage msg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: 'user',
      timestamp: DateTime.now(),
      language: _language,
    );
    setState(() {
      _messages.add(msg);
      _isTyping = true;
    });
    _scrollToBottom();
    // حفظ الرسالة
    await ChatService().sendMessage(msg.text);
    // استدعاء API للرد
    await Future.delayed(const Duration(seconds: 2)); // محاكاة انتظار الرد
    final ChatMessage aiMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: _language == 'ar'
          ? 'هذا رد ذكي من المساعد.'
          : 'This is a smart assistant reply.',
      sender: 'ai',
      timestamp: DateTime.now(),
      language: _language,
    );
    setState(() {
      _messages.add(aiMsg);
      _isTyping = false;
    });
    await ChatService().sendMessage(aiMsg.text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = _language == 'ar';
    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Icon(Icons.smart_toy,
              color: Theme.of(context).colorScheme.primary),
          title: Text(
            isRtl ? 'المساعد الذكي' : 'Smart Assistant',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 22,
              shadows: <Shadow>[
                Shadow(
                    color: Theme.of(context).colorScheme.primary,
                    blurRadius: 12)
              ],
            ),
          ),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.settings,
                  color: Theme.of(context).colorScheme.onSurface),
              onPressed: () {},
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surfaceContainerHighest,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (BuildContext context, int index) {
                    if (_isTyping && index == _messages.length) {
                      return _buildTypingIndicator(isRtl);
                    }
                    final ChatMessage msg = _messages[index];
                    return _buildMessageBubble(msg, isRtl);
                  },
                ),
              ),
              _buildInputArea(isRtl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isRtl) {
    final bool isUser = msg.sender == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: isUser
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                  : Theme.of(context).colorScheme.shadow.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              msg.text,
              style: TextStyle(
                color: isUser
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                shadows: <Shadow>[
                  Shadow(
                    color: isUser
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.secondary,
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(msg.timestamp),
              style: TextStyle(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(bool isRtl) {
    return Align(
      alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: Theme.of(context).colorScheme.primary, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _animatedDots(),
            const SizedBox(width: 8),
            Text(
              isRtl ? 'يكتب...' : 'Typing...',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _animatedDots() {
    return SizedBox(
      width: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (int i) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + i * 100),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 8 + (i % 2 == 0 ? 4 : 0),
            width: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                    color: Theme.of(context).colorScheme.primary, blurRadius: 8)
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildInputArea(bool isRtl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.7),
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.26),
              blurRadius: 8)
        ],
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
            onPressed: _showShortcuts,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText:
                    isRtl ? 'اكتب سؤالك هنا...' : 'Type your question here...',
                hintStyle: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6)),
                filled: true,
                fillColor:
                    Theme.of(context).colorScheme.surface.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          IconButton(
            icon:
                Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
            onPressed: () => _sendMessage(_controller.text),
          ),
          IconButton(
            icon: Icon(Icons.mic, color: Theme.of(context).colorScheme.primary),
            onPressed: () {}, // دعم تحويل الصوت إلى نص
          ),
        ],
      ),
    );
  }

  void _showShortcuts() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext ctx) {
        return Container(
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(
                  Icons.medical_services,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  _language == 'ar' ? 'تشخيص الأعراض' : 'Symptom Checker',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _sendMessage(
                    _language == 'ar'
                        ? 'ما هي أعراض مرض ...؟'
                        : 'What are the symptoms of ...?',
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.local_hospital,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  _language == 'ar'
                      ? 'اقتراح أطباء أو مستشفيات'
                      : 'Suggest doctors or hospitals',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _sendMessage(
                    _language == 'ar'
                        ? 'اقترح لي طبيب أو مستشفى قريب.'
                        : 'Suggest a nearby doctor or hospital.',
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.shield,
                    color: Theme.of(context).colorScheme.primary),
                title: Text(
                  _language == 'ar' ? 'خطوات وقاية' : 'Prevention steps',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _sendMessage(
                    _language == 'ar'
                        ? 'ما هي خطوات الوقاية من ...؟'
                        : 'What are the prevention steps for ...?',
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.tips_and_updates,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  _language == 'ar' ? 'نصائح عامة' : 'General tips',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _sendMessage(
                    _language == 'ar'
                        ? 'أعطني نصائح صحية عامة.'
                        : 'Give me general health tips.',
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
