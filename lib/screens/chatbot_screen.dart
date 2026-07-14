import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class Disease {
  final String disease;
  final String symptoms;
  final String precautions;

  Disease({
    required this.disease,
    required this.symptoms,
    required this.precautions,
  });

  factory Disease.fromJson(Map<String, dynamic> json) => Disease(
    disease: json['disease'] ?? '',
    symptoms: json['symptoms'] ?? '',
    precautions: json['precautions'] ?? '',
  );
}

// ─── Data Loader ──────────────────────────────────────────────────────────────

class DataLoader {
  static Future<List<Disease>> loadDiseases(String path) async {
    try {
      final String response = await rootBundle.loadString(path);
      final List<dynamic> data = json.decode(response);
      return data
          .map((e) => Disease.fromJson(e))
          .where((d) => d.disease.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('DataLoader error: $e');
      return [];
    }
  }
}

// ─── Rule Bot ─────────────────────────────────────────────────────────────────

class RuleBot {
  static String reply(String input, List<Disease> diseases) {
    if (diseases.isEmpty) {
      return "Sorry, I couldn't load the disease database. Please try again later.";
    }

    final query = input.toLowerCase().trim();

    final greetings = ['hi', 'hello', 'hey', 'helo', 'hii'];
    if (greetings.any((g) => query.contains(g))) {
      return "Hello! 👋 I'm your SkinCare AI assistant. Please describe your skin symptoms and I'll help identify the condition and provide precautions.";
    }

    if (query.contains('help') || query.contains('what can you do')) {
      return "I can help you identify skin conditions based on your symptoms!\n\nJust type what you're experiencing, for example:\n• 'I have red itchy patches'\n• 'My skin is dry and flaking'\n• 'I have small bumps on my arms'\n\nI'll suggest possible conditions and precautions.";
    }

    Disease? bestMatch;
    int bestScore = 0;

    for (final disease in diseases) {
      final symptomWords = disease.symptoms
          .toLowerCase()
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.length > 3)
          .toList();

      int score = 0;
      for (final word in symptomWords) {
        if (query.contains(word)) score++;
      }
      if (query.contains(disease.disease.toLowerCase())) score += 5;

      if (score > bestScore) {
        bestScore = score;
        bestMatch = disease;
      }
    }

    if (bestMatch != null && bestScore > 0) {
      return "🔍 Based on your symptoms, this may be:\n\n"
          "🏷️ ${bestMatch.disease}\n\n"
          "🩺 Common Symptoms:\n${bestMatch.symptoms}\n\n"
          "✅ Precautions:\n${bestMatch.precautions}\n\n"
          "⚠️ Note: This is not a medical diagnosis. Please consult a dermatologist for proper treatment.";
    }

    return "I couldn't find a matching condition for your symptoms. Could you describe them in more detail? For example, mention if you have redness, itching, dry skin, rashes, or bumps.";
  }
}

// ─── Chat Message Model ───────────────────────────────────────────────────────

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}

// ─── Chatbot Screen ───────────────────────────────────────────────────────────

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  late AnimationController _typingAnimController;

  final List<String> _quickPrompts = [
    'Dry & flaky skin',
    'Red itchy rash',
    'Pimples & acne',
    'Dark spots',
    'Rough bumpy skin',
    'Oily skin',
  ];

  @override
  void initState() {
    super.initState();
    _typingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _messages.add(ChatMessage(
      text:
      "Hi there! 👋 I'm your personal SkinCare AI assistant.\n\nDescribe your skin symptoms and I'll help identify the condition and suggest precautions.\n\nYou can type your symptoms or tap a quick prompt below!",
      isUser: false,
      time: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _typingAnimController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    final q = text.trim();
    if (q.isEmpty || _isTyping) return;

    setState(() {
      _messages.add(ChatMessage(text: q, isUser: true, time: DateTime.now()));
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 900));

    try {
      final data = await DataLoader.loadDiseases('assets/data/disease.json');
      final reply = RuleBot.reply(q, data);

      if (!mounted) return;
      setState(() {
        _messages
            .add(ChatMessage(text: reply, isUser: false, time: DateTime.now()));
        _isTyping = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          text: 'Something went wrong. Please try again.',
          isUser: false,
          time: DateTime.now(),
        ));
        _isTyping = false;
      });
    }
    _scrollToBottom();
  }

  String _formatTime(DateTime time) {
    final h = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final m = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          _buildAppBar(cs, tt),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (_isTyping && i == _messages.length) {
                  return _buildTypingIndicator(cs);
                }
                return _buildMessageBubble(_messages[i], cs, tt);
              },
            ),
          ),
          _buildQuickPrompts(cs, tt),
          _buildInputBar(cs, tt),
        ],
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────
  Widget _buildAppBar(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        bottom: 14,
        left: 16,
        right: 16,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          bottom: BorderSide(color: cs.outline.withOpacity(0.4), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Back button
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cs.outline.withOpacity(0.5)),
              ),
              child: Icon(Icons.arrow_back_ios_new,
                  color: cs.onSurface, size: 16),
            ),
          ),
          const SizedBox(width: 12),

          // Bot avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.health_and_safety_rounded,
                color: cs.onPrimaryContainer,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Title & online status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SkinCare AI',
                  style: tt.titleMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: cs.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online • Always here to help',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Info button
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.outline.withOpacity(0.5)),
            ),
            child: Icon(Icons.info_outline_rounded,
                color: cs.primary, size: 20),
          ),
        ],
      ),
    );
  }

  // ── Message Bubble ─────────────────────────────────────────────────────────
  Widget _buildMessageBubble(
      ChatMessage message, ColorScheme cs, TextTheme tt) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Bot avatar
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.health_and_safety_rounded,
                  color: cs.onPrimaryContainer,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Bubble
          Flexible(
            child: Column(
              crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 11),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? cs.primary : cs.surfaceContainerLow,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                    border: isUser
                        ? null
                        : Border.all(
                        color: cs.outline.withOpacity(0.5), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: cs.shadow.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.text,
                    style: tt.bodyMedium?.copyWith(
                      color: isUser ? cs.onPrimary : cs.onSurface,
                      height: 1.55,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.time),
                  style: tt.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // User avatar
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Icons.person_rounded,
                    color: cs.secondary, size: 18),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Typing Indicator ───────────────────────────────────────────────────────
  Widget _buildTypingIndicator(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(Icons.health_and_safety_rounded,
                  color: cs.onPrimaryContainer, size: 16),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              border:
              Border.all(color: cs.outline.withOpacity(0.5), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _typingAnimController,
                  builder: (_, __) {
                    final delay = i * 0.25;
                    final val =
                    (_typingAnimController.value - delay).clamp(0.0, 1.0);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          cs.primary.withOpacity(0.2),
                          cs.primary,
                          val,
                        ),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick Prompts ──────────────────────────────────────────────────────────
  Widget _buildQuickPrompts(ColorScheme cs, TextTheme tt) {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _quickPrompts.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () => _sendMessage(_quickPrompts[i]),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: cs.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                _quickPrompts[i],
                style: tt.labelMedium?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Input Bar ──────────────────────────────────────────────────────────────
  Widget _buildInputBar(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outline.withOpacity(0.4), width: 1),
        ),
      ),
      child: Row(
        children: [
          // TextField uses AppTheme's inputDecorationTheme automatically
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: _sendMessage,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 1,
              style: tt.bodyMedium?.copyWith(color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Describe your skin symptoms...',
                hintStyle: tt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant.withOpacity(0.6),
                ),
                // Inherits filled, fillColor, border from AppTheme
                // Override border-radius slightly for chat aesthetic
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: cs.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: cs.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: cs.primary, width: 2),
                ),
                filled: true,
                fillColor: cs.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Send button — uses FilledButton style from AppTheme
          SizedBox(
            width: 50,
            height: 50,
            child: FilledButton(
              onPressed: () => _sendMessage(_controller.text),
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Icon(Icons.send_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}