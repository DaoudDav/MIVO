import 'dart:async';
import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> contact;
  const ChatScreen({super.key, required this.contact});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _poll;
  List<Map<String, dynamic>> _messages = [];
  String? _conversationId;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  String get _friendId => widget.contact['friend_id'].toString();
  Map<String, dynamic> get _profile =>
      (widget.contact['profiles'] as Map?)?.cast<String, dynamic>() ?? {};
  String get _name =>
      '${_profile['display_name'] ?? _profile['username'] ?? 'مستخدم'}';

  @override
  void initState() {
    super.initState();
    _load();
    _poll =
        Timer.periodic(const Duration(seconds: 3), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      _conversationId ??= await Repo.startDirectConversation(_friendId);
      final rows = await Repo.conversationMessages(_conversationId!);
      await Repo.markConversationRead(_conversationId!);
      if (!mounted) return;
      final wasAtBottom = !_scroll.hasClients ||
          _scroll.position.maxScrollExtent - _scroll.position.pixels < 80;
      setState(() {
        _messages = rows;
        _loading = false;
        _error = null;
      });
      if (wasAtBottom) _scrollToBottom();
    } catch (_) {
      if (mounted && !silent) {
        setState(() {
          _loading = false;
          _error = 'تعذر تحميل المحادثة. اسحب للتحديث.';
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    _input.clear();
    setState(() => _sending = true);
    try {
      _conversationId ??= await Repo.startDirectConversation(_friendId);
      await Repo.sendConversationMessage(_conversationId!, body);
      await _load(silent: true);
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        _input.text = body;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر إرسال الرسالة')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final online = Repo.isOnline(_profile['last_seen_at'] as String?);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          CircleAvatar(
              radius: 19,
              backgroundColor: p.row,
              child: Text(_name.isEmpty ? '?' : _name.characters.first,
                  style: TextStyle(color: p.ink, fontWeight: FontWeight.w800))),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_name,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(online ? 'متصل الآن' : 'غير متصل',
                style: TextStyle(fontSize: 11, color: online ? emerald : p.mut))
          ])
        ]),
        actions: [
          IconButton(onPressed: () => _load(), icon: const Icon(Icons.refresh))
        ],
      ),
      body: Column(children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ListView(children: [
                        Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(child: Text(_error!)))
                      ])
                    : _messages.isEmpty
                        ? ListView(children: [
                            SizedBox(height: 110),
                            Icon(Icons.forum_outlined, size: 54, color: p.mut),
                            const SizedBox(height: 12),
                            Center(
                                child: Text('ابدأ محادثة حقيقية مع $_name',
                                    style: TextStyle(
                                        color: p.mut,
                                        fontWeight: FontWeight.w700))),
                            const SizedBox(height: 4),
                            Center(
                                child: Text('لا توجد رسائل تجريبية هنا',
                                    style:
                                        TextStyle(color: p.mut, fontSize: 12)))
                          ])
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                            itemCount: _messages.length,
                            itemBuilder: (_, index) {
                              final message = _messages[index];
                              final mine = message['sender_id'] == Repo.myId;
                              return _bubble(message, mine, p);
                            }),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                  child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                    hintText: 'اكتب رسالة...',
                    prefixIcon: Icon(Icons.chat_bubble_outline)),
                onSubmitted: (_) => _send(),
              )),
              const SizedBox(width: 8),
              IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send_rounded))
            ]),
          ),
        )
      ]),
    );
  }

  Widget _bubble(Map<String, dynamic> message, bool mine, Pal p) {
    final time = DateTime.tryParse('${message['created_at']}')?.toLocal();
    final label = time == null
        ? ''
        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
        decoration: BoxDecoration(
            color: mine ? p.ink : p.card,
            borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(18),
                topEnd: const Radius.circular(18),
                bottomStart: Radius.circular(mine ? 18 : 5),
                bottomEnd: Radius.circular(mine ? 5 : 18))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('${message['body']}',
                  style:
                      TextStyle(color: mine ? p.onInk : p.tx, fontSize: 14))),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  color: mine ? p.onInk.withOpacity(.65) : p.mut, fontSize: 9))
        ]),
      ),
    );
  }
}
