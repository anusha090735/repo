// lib/cashback.dart
import 'package:flutter/material.dart';

class CashbackPage extends StatefulWidget {
  const CashbackPage({Key? key}) : super(key: key);

  @override
  State<CashbackPage> createState() => _CashbackPageState();
}

class _CashbackOffer {
  final String title;
  final String subtitle;
  final String cashbackText; // e.g. "Up to 10% cashback"
  final String validTill;
  final String minSpend;
  final String terms;
  final Color startColor;
  final Color endColor;

  _CashbackOffer({
    required this.title,
    required this.subtitle,
    required this.cashbackText,
    required this.validTill,
    required this.minSpend,
    required this.terms,
    required this.startColor,
    required this.endColor,
  });
}

class _CashbackPageState extends State<CashbackPage> {
  final List<_CashbackOffer> _offers = [
    _CashbackOffer(
      title: 'On-time Scheme Payment Bonus',
      subtitle: 'Pay your monthly scheme on or before due date.',
      cashbackText: 'Flat 5% cashback',
      validTill: 'Valid on this month\'s payment',
      minSpend: 'Min payment: Full instalment amount',
      terms:
          '• Applicable only on on-time scheme payments.\n'
          '• Cashback will be added to your scheme wallet within 24 hours.\n'
          '• Not valid if payment is made after the due date.\n',
      startColor: const Color(0xFFFFC107),
      endColor: const Color(0xFFFF9800),
    ),
    _CashbackOffer(
      title: 'Festival Shopping Cashback',
      subtitle: 'Use your scheme balance to buy products in FLH store.',
      cashbackText: 'Up to 10% cashback',
      validTill: 'Valid till: 31 March',
      minSpend: 'Min spend: ₹2,000',
      terms:
          '• Cashback percentage depends on your total bill amount.\n'
          '• Max cashback per user: ₹500.\n'
          '• Cashback will be credited as FLH wallet balance.\n',
      startColor: const Color(0xFFC21807),
      endColor: const Color(0xFFFF9800),
    ),
    _CashbackOffer(
      title: 'New Scheme Joining Offer',
      subtitle: 'Start any new daily/weekly/monthly FLH scheme.',
      cashbackText: 'Flat ₹100 cashback',
      validTill: 'Valid for first instalment only',
      minSpend: 'Min first payment: ₹500',
      terms:
          '• Cashback applicable only for brand new schemes.\n'
          '• Not valid if you cancel within first month.\n'
          '• Cashback will reflect in your scheme account.\n',
      startColor: const Color(0xFF8B0000),
      endColor: const Color(0xFFFFC107),
    ),
    _CashbackOffer(
      title: 'UPI Payment Reward',
      subtitle: 'Pay using UPI apps linked to your bank.',
      cashbackText: 'Scratch card rewards',
      validTill: 'Valid on all festival days',
      minSpend: 'Min payment: ₹300',
      terms:
          '• You will receive a digital scratch card in the app.\n'
          '• Reward value is random between ₹10 – ₹200.\n'
          '• Can be used on future purchases or scheme payments.\n',
      startColor: const Color(0xFF4CAF50),
      endColor: const Color(0xFF03A9F4),
    ),
  ];

  void _showOfferDetails(_CashbackOffer offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.45,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.savings_rounded,
                        color: Color(0xFFC21807),
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          offer.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8B0000),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      offer.cashbackText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFC21807),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        offer.validTill,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.currency_rupee_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        offer.minSpend,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Text(
                        offer.terms,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'Cashback offer applied (demo only).'),
                              backgroundColor: const Color(0xFFC21807),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC21807),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Apply Now'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOfferCard(_CashbackOffer offer, int index) {
    // Animation: slide from bottom to top + fade in
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 40, end: 0),
      duration: Duration(milliseconds: 450 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, offset, child) {
        final opacity = 1 - (offset / 40).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, offset), // <-- from bottom to top
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [offer.startColor, offer.endColor],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: offer.startColor.withOpacity(0.25),
              blurRadius: 14,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: offer.startColor.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.savings_rounded,
                color: Color(0xFFC21807),
                size: 28,
              ),
            ),
            // ✅ Only show the name (title) in the list
            title: Text(
              offer.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8B0000),
              ),
            ),
            trailing: ElevatedButton(
              onPressed: () => _showOfferDetails(offer),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC21807),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                elevation: 0,
              ),
              child: const Text('Redeem'),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5DE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          'Cashback Offers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Redeem your rewards',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8B0000),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Get cashback for on-time payments, shopping\n'
              'with schemes, and special festival offers.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: _offers.length,
              itemBuilder: (context, index) {
                final offer = _offers[index];
                return _buildOfferCard(offer, index);
              },
            ),
          ),
        ],
      ),
    );
  }
}
