import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String otherName;
  const ChatScreen({super.key, required this.conversationId, required this.otherName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    await PSChatService.send(widget.conversationId, text);
  }

  @override
  Widget build(BuildContext context) {
    final myUid = PSChatService.currentUid;
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text(widget.otherName, style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(icon: Icon(Icons.arrow_back, color: PSColors.cream), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: PSChatService.messages(widget.conversationId),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: PSColors.ember));
                }
                final msgs = snap.data ?? const <ChatMessage>[];
                if (msgs.isEmpty) {
                  return Center(child: Text('Say hello 👋', style: TextStyle(color: PSColors.textMuted)));
                }
                return ListView.builder(
                  reverse: false,
                  padding: const EdgeInsets.all(16),
                  itemCount: msgs.length,
                  itemBuilder: (_, i) {
                    final m = msgs[i];
                    final mine = m.from == myUid;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                        decoration: BoxDecoration(
                          color: mine ? PSColors.ember : PSColors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(m.text, style: GoogleFonts.dmSans(color: mine ? const Color(0xFF2A1206) : PSColors.textPrimary)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: const BoxDecoration(
                color: PSColors.bgElevated,
                border: Border(top: BorderSide(color: PSColors.borderSubtle)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: PSColors.textPrimary),
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Message…',
                        hintStyle: const TextStyle(color: PSColors.textPlaceholder),
                        filled: true,
                        fillColor: PSColors.bgInput,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(icon: const Icon(Icons.send_rounded, color: PSColors.ember), onPressed: _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
