import 'package:flutter/material.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final List<FAQItem> _faqs = [
    FAQItem(
      question: 'What are your opening hours?',
      answer: 'Brew Dream Coffee Shop is open Monday to Sunday from 8:00 AM to 10:00 PM.',
    ),
    FAQItem(
      question: 'Can I order online?',
      answer: 'Yes! You can place your order through the Brew Dream Coffee app for delivery or in-store pickup.',
    ),
    FAQItem(
      question: 'Do you offer delivery?',
      answer: 'Absolutely! We deliver to selected areas. Delivery times depend on your location and order size.',
    ),
    FAQItem(
      question: 'Can I customize my coffee?',
      answer: 'Of course! You can choose milk types, sugar levels, flavors, and toppings to make your coffee perfect.',
    ),
    FAQItem(
      question: 'Do you offer vegan or dairy-free options?',
      answer: 'Yes! Brew Dream Coffee offers soy milk, almond milk, and oat milk alternatives for a plant-based experience.',
    ),
    FAQItem(
      question: 'How can I make a table reservation?',
      answer: 'Reservations can be made directly in the app or by calling our store.',
    ),
    FAQItem(
      question: 'Do you have a rewards or loyalty program?',
      answer: 'Yes! Every order earns points that you can redeem for discounts or free drinks.',
    ),
    FAQItem(
      question: 'How do I report an issue with my order?',
      answer: 'If there\'s an issue, contact us through the app Help section, email, or phone, and we\'ll resolve it promptly.',
    ),
    FAQItem(
      question: 'Are your drinks and snacks freshly made?',
      answer: 'Absolutely! All our coffee and baked goods are made fresh daily using high-quality ingredients.',
    ),
    FAQItem(
      question: 'Can I cancel or change my order?',
      answer: 'Orders can be modified or canceled within 10 minutes of placement through the app. After that, changes may not be possible.',
    ),
    FAQItem(
      question: 'Does Brew Dream Coffee sell gift cards?',
      answer: 'Yes! Gift cards are available digitally through the app or in-store.',
    ),
    FAQItem(
      question: 'How can I provide feedback or suggestions?',
      answer: 'We love hearing from our customers! Use the Feedback option in the app or email us directly with your suggestions.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Frequently Asked Questions',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.brown.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _faqs.length,
        itemBuilder: (context, index) {
          return _FAQExpansionTile(faq: _faqs[index]);
        },
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({
    required this.question,
    required this.answer,
  });
}

class _FAQExpansionTile extends StatefulWidget {
  final FAQItem faq;

  const _FAQExpansionTile({required this.faq});

  @override
  State<_FAQExpansionTile> createState() => _FAQExpansionTileState();
}

class _FAQExpansionTileState extends State<_FAQExpansionTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            widget.faq.question,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.brown,
            ),
          ),
          leading: Icon(
            Icons.help_outline,
            color: Colors.brown.shade700,
          ),
          trailing: Icon(
            _isExpanded ? Icons.expand_less : Icons.expand_more,
            color: Colors.brown.shade700,
          ),
          onExpansionChanged: (expanded) {
            setState(() {
              _isExpanded = expanded;
            });
          },
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.faq.answer,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

