import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import '../../services/moderation_service.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});
  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  bool _loading = true;
  List<BlockedUser> _blocked = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await PSModerationService.blockedList();
    if (!mounted) return;
    setState(() {
      _blocked = b;
      _loading = false;
    });
  }

  Future<void> _unblock(BlockedUser u) async {
    await PSModerationService.unblock(u.uid);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${u.name} unblocked.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Blocked users', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(icon: Icon(Icons.arrow_back, color: PSColors.cream), onPressed: () => Navigator.pop(context)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : _blocked.isEmpty
              ? Center(child: Text('You have not blocked anyone.', style: TextStyle(color: PSColors.textMuted)))
              : ListView.separated(
                  itemCount: _blocked.length,
                  separatorBuilder: (_, __) => const Divider(color: PSColors.borderSubtle, height: 1),
                  itemBuilder: (_, i) {
                    final u = _blocked[i];
                    return ListTile(
                      title: Text(u.name.isEmpty ? 'User' : u.name, style: const TextStyle(color: PSColors.textPrimary)),
                      trailing: TextButton(
                        onPressed: () => _unblock(u),
                        child: Text('Unblock', style: TextStyle(color: PSColors.copper)),
                      ),
                    );
                  },
                ),
    );
  }
}
