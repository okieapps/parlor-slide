import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Chats', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w400)),
      ),
      body: StreamBuilder<List<Conversation>>(
        stream: PSChatService.myConversations(),
        builder: (context, snap) {
          // Only spin during the very first connection. Once the stream is
          // active (even with zero results or an error) show the empty state
          // instead of spinning forever.
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: PSColors.ember));
          }
          final convos = snap.data ?? const <Conversation>[];
          if (convos.isEmpty) return _emptyState();
          return ListView.separated(
            itemCount: convos.length,
            separatorBuilder: (_, __) => const Divider(color: PSColors.borderSubtle, height: 1, indent: 72),
            itemBuilder: (_, i) {
              final c = convos[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: PSColors.bgCard,
                  child: Text(c.otherName.isNotEmpty ? c.otherName[0] : '?', style: const TextStyle(color: PSColors.ember)),
                ),
                title: Text(c.otherName, style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  c.lastMessage.isEmpty ? 'Say hello' : c.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(color: PSColors.textMuted),
                ),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ChatScreen(conversationId: c.id, otherName: c.otherName),
                )),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded, color: PSColors.textMuted, size: 40),
            const SizedBox(height: 16),
            Text('No chats yet', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
            const SizedBox(height: 10),
            Text(
              'Conversations unlock once you and someone have both nodded in The Chaise — Parlor Slide\'s deepest room. Explore the rooms, send a nod, and a mutual nod opens the door to chat.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(color: PSColors.textMuted, height: 1.5, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
