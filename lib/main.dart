import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  @override
  void initState() {
    super.initState();
    _loadHistory();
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
          'text': 'Olá! Eu sou a Brazil IA 🇧🇷.\\n\\n'
              'Esta versão já consegue guardar seu histórico neste aparelho. '
              'O modelo de inteligência artificial ainda precisa ser integrado; '
              'por enquanto, não consigo responder perguntas com conhecimento próprio.',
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
    if (text.isEmpty || _loadingHistory) return;
    _inputController.clear();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({
        'role': 'assistant',
        'text': 'Sua mensagem foi salva neste aparelho. A Brazil IA ainda '
            'não tem um modelo conectado, então esta versão não consegue '
            'gerar uma resposta inteligente. A integração do modelo será '
            'uma próxima etapa do desenvolvimento.',
      });
    });
    await _saveHistory();
    _scrollToBottom();
  }

  Future<void> _newConversation() async {
    setState(() {
      _messages
        ..clear()
        ..add({
          'role': 'assistant',
          'text': 'Nova conversa iniciada. O modelo de IA ainda precisa '
              'ser integrado.',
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
            Text('Brazil IA', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Nova conversa',
            onPressed: _loadingHistory ? null : _newConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            color: const Color(0xFF17232B),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 17, color: Color(0xFF8BD5C5)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Modo de desenvolvimento • IA ainda não conectada',
                    style: TextStyle(fontSize: 12, color: Color(0xFFB8C7C4)),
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
                            maxWidth: MediaQuery.of(context).size.width * 0.82,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF126B59)
                                : const Color(0xFF202837),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            message['text'] ?? '',
                            style: const TextStyle(fontSize: 15, height: 1.4),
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
                      enabled: !_loadingHistory,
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
                    onPressed: _loadingHistory ? null : _sendMessage,
                    icon: const Icon(Icons.send),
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
