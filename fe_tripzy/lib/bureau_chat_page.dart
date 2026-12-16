import 'package:flutter/material.dart';
import 'services/bureau_operations_service.dart';

class BureauChatPage extends StatefulWidget {
  const BureauChatPage({super.key});

  @override
  State<BureauChatPage> createState() => _BureauChatPageState();
}

class _BureauChatPageState extends State<BureauChatPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color bgColor = const Color(0xFFF5F8FA);
  final _service = BureauOperationsService();

  List<JsonMap> _rooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() => _isLoading = true);
    try {
      final rooms = await _service.getChatRooms();
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Chat Wisatawan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _loadRooms,
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : _rooms.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'Belum ada pesan masuk dari wisatawan.',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _rooms.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final room = _rooms[i];
                      final customerName = room['customer']?['name'] ?? room['title'] ?? 'Wisatawan';
                      final lastMsg = room['lastMessage'] ?? 'Ketuk untuk membuka percakapan';
                      return ListTile(
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFEBF5FA),
                          child: Icon(Icons.person, color: primaryColor),
                        ),
                        title: Text(
                          customerName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Text(
                          lastMsg,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => _BureauChatRoomScreen(
                                roomId: room['id'].toString(),
                                title: customerName,
                              ),
                            ),
                          ).then((_) => _loadRooms());
                        },
                      );
                    },
                  ),
      ),
    );
  }
}

class _BureauChatRoomScreen extends StatefulWidget {
  final String roomId;
  final String title;

  const _BureauChatRoomScreen({required this.roomId, required this.title});

  @override
  State<_BureauChatRoomScreen> createState() => _BureauChatRoomScreenState();
}

class _BureauChatRoomScreenState extends State<_BureauChatRoomScreen> {
  final Color primaryColor = const Color(0xFF00647B);
  final _service = BureauOperationsService();
  final _msgCtrl = TextEditingController();

  List<JsonMap> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final msgs = await _service.getRoomMessages(widget.roomId);
      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _msgCtrl.clear();
    try {
      await _service.sendMessage(widget.roomId, text);
      await _loadMessages();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (ctx, i) {
                      final m = _messages[i];
                      final isBureau = m['senderRole'] == 'BIRO';
                      return Align(
                        alignment: isBureau ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: isBureau ? primaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: isBureau ? null : Border.all(color: Colors.grey.shade200),
                          ),
                          child: Text(
                            m['content'] ?? '',
                            style: TextStyle(
                              fontSize: 13,
                              color: isBureau ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: InputDecoration(
                      hintText: 'Tulis balasan untuk wisatawan...',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFFF5F8FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _send,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}