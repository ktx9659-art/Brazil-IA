import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String apiBaseUrl = 'https://brazil-ia.onrender.com';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrazilIA());
}

class BrazilIA extends StatelessWidget {
  const BrazilIA({super.key});

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF16A085);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brazil IA',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const _historyKey = 'brazil_ia_chat_history_v1';
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _loadingHistory = true;
  bool _sending = false;
  String _status = 'Conectando ao servidor...';

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _checkServer();
  }

  Future<void> _checkServer() async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/health'))
          .timeout(const Duration(seconds: 25));
      if (!mounted) return;
      setState(() {
        _status = response.statusCode == 200
            ? 'Servidor conectado'
            : 'Servidor indisponível';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = 'Não foi possível conectar ao servidor');
    }
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_historyKey);
    if (saved != null) {
      try {
        final decoded = jsonDecode(saved) as List<dynamic>;
        _messages.addAll(
          decoded.map((item) => Map<String, String>.from(item as Map)),
        );
      } catch (_) {
        await prefs.remove(_historyKey);
      }
    }

    if (!mounted) return;
    setState(() {
      _loadingHistory = false;
      if (_messages.isEmpty) {
        _messages.add({
          'role': 'assistant',
          'text': 'Olá! Eu sou a Brazil IA 🇧🇷. Como posso ajudar você?',
        });
      }
    });
    _scrollToBottom();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, jsonEncode(_messages));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _loadingHistory || _sending) return;

    _inputController.clear();
    setState(() {
      _sending = true;
      _messages.add({'role': 'user', 'text': text});
      _messages.add({'role': 'assistant', 'text': 'Pensando...'});
    });
    _scrollToBottom();

    try {
      final conversation = _messages
          .where((message) => message['text'] != 'Pensando...')
          .toList();

      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'messages': conversation}),
          )
          .timeout(const Duration(seconds: 90));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw Exception(
          data['error']?.toString() ??
              'Erro HTTP ${response.statusCode}',
        );
      }

      final reply = data['reply']?.toString().trim();
      if (reply == null || reply.isEmpty) {
        throw Exception('A IA não retornou uma resposta.');
      }

      if (!mounted) return;
      setState(() {
        _messages.removeWhere(
          (message) => message['text'] == 'Pensando...',
        );
        _messages.add({'role': 'assistant', 'text': reply});
        _sending = false;
      });
      await _saveHistory();
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _messages.removeWhere(
          (message) => message['text'] == 'Pensando...',
        );
        _messages.add({
          'role': 'assistant',
          'text': 'Não consegui obter resposta: $error',
        });
        _sending = false;
      });
      await _saveHistory();
      _scrollToBottom();
    }
  }

  Future<void> _newConversation() async {
    if (_sending) return;
    setState(() {
      _messages
        ..clear()
        ..add({
          'role': 'assistant',
          'text': 'Nova conversa iniciada. Como posso ajudar?',
        });
    });
    await _saveHistory();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFF16A085)),
            SizedBox(width: 10),
            Text(
              'Brazil IA',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Nova conversa',
            onPressed: (_loadingHistory || _sending)
                ? null
                : _newConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            color: const Color(0xFF17232B),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_done_outlined,
                  size: 17,
                  color: Color(0xFF8BD5C5),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _status,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFB8C7C4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loadingHistory
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(15),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isUser = message['role'] == 'user';
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.82,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF126B59)
                                : const Color(0xFF202837),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            message['text'] ?? '',
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            color: const Color(0xFF161B22),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      enabled: !_loadingHistory && !_sending,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Pergunte alguma coisa...',
                        filled: true,
                        fillColor: const Color(0xFF252E3D),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Enviar mensagem',
                    onPressed: (_loadingHistory || _sending)
                        ? null
                        : _sendMessage,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF16A085),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
