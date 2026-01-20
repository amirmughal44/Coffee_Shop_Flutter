import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../models/order.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Hello! Welcome to Brew Dream Coffee. How can I help you today?',
      'isUser': false,
      'time': '10:00 AM',
    },
  ];
  final _orderService = OrderService();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _getAIResponse(String userMessage) {
    final message = userMessage.toLowerCase();

    // Order status queries
    if (message.contains('order') && message.contains('status')) {
      return 'To check your order status, please visit the History section. You can see all your orders with their current status (Pending, Completed, or Cancelled).';
    }

    if (message.contains('delivery') || message.contains('arrive')) {
      return 'For home delivery orders, your coffee will arrive in approximately 30 minutes. For pickup orders, your coffee will be ready in 5 minutes. You can track the countdown timer on your order confirmation page.';
    }

    if (message.contains('time') || message.contains('when')) {
      return 'Home delivery takes 30 minutes, and pickup orders are ready in 5 minutes. The timer starts from when your order is confirmed.';
    }

    // Help queries
    if (message.contains('help') || message.contains('support')) {
      return 'I\'m here to help! I can assist you with:\n• Order status\n• Delivery times\n• Product information\n• Payment methods\n• General support\n\nWhat would you like to know?';
    }

    // Payment queries
    if (message.contains('payment') || message.contains('pay')) {
      return 'We currently accept Cash on Delivery. Other payment methods (Credit Card, Debit Card, Digital Wallet) are coming soon!';
    }

    // Menu queries
    if (message.contains('menu') || message.contains('coffee') || message.contains('drink')) {
      return 'We offer a wide variety of coffees:\n• Espresso\n• Latte\n• Cold Coffee\n• Special Blends\n\nYou can browse all categories in the Categories section. Each coffee can be customized with different milk types, sugar levels, and extras!';
    }

    // Customization queries
    if (message.contains('customize') || message.contains('options')) {
      return 'You can customize your coffee with:\n• Coffee Type: Beans or Powder\n• Milk Type: Whole milk, Oat milk, Almond milk, or None\n• Sugar Level: No sugar, Low, Medium, or Extra\n• Extras: Cream, Chocolate, or Caramel\n\nJust select any coffee and tap "Customize"!';
    }

    // Default responses
    if (message.contains('hello') || message.contains('hi') || message.contains('hey')) {
      return 'Hello! How can I assist you today?';
    }

    if (message.contains('thank')) {
      return 'You\'re welcome! Is there anything else I can help you with?';
    }

    // Generic response
    return 'Thank you for your message! I can help you with order status, delivery times, menu information, and general support. What would you like to know?';
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    setState(() {
      _messages.add({
        'text': userMessage,
        'isUser': true,
        'time': DateTime.now().toString().substring(11, 16),
      });
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate AI response
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'text': _getAIResponse(userMessage),
            'isUser': false,
            'time': DateTime.now().toString().substring(11, 16),
          });
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Support'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: Colors.brown.shade300,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Start a conversation',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ask me about orders, delivery, or menu',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _buildMessageBubble(message, index);
                    },
                  ),
          ),
          // Input Field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, int index) {
    final isUser = message['isUser'] as bool;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: FadeIn(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(20).copyWith(
                bottomRight: isUser ? const Radius.circular(4) : null,
                bottomLeft: !isUser ? const Radius.circular(4) : null,
              ),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message['text'],
                  style: TextStyle(
                    color: isUser ? Colors.white : Colors.black87,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message['time'],
                  style: TextStyle(
                    color: isUser
                        ? Colors.white.withOpacity(0.7)
                        : Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FadeIn extends StatefulWidget {
  final Widget child;

  const FadeIn({super.key, required this.child});

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: widget.child,
    );
  }
}
