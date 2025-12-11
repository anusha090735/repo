// lib/entities.dart
import 'package:flutter/material.dart';

class EntitiesPage extends StatelessWidget {
  const EntitiesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sample entries – you can later replace with real data
    final List<Map<String, String>> entries = [
      {
        'title': 'Pongal Special Scheme',
        'date': '05 Dec 2025',
        'status': 'Active',
        'details': 'Monthly savings ₹1000 • 12 months',
      },
      {
        'title': 'Daily Gold Saver',
        'date': '28 Nov 2025',
        'status': 'Completed',
        'details': 'Daily savings ₹100 • 30 days',
      },
      {
        'title': 'Festival Gift Entry',
        'date': '10 Nov 2025',
        'status': 'Pending',
        'details': 'Lucky draw coupon • Diwali offer',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDD0), // same cream as home
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          'My Entries',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your recent entries',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8B0000),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track your schemes, lucky draws and offers here.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];

                  final bool isActive = entry['status'] == 'Active';
                  final bool isCompleted = entry['status'] == 'Completed';

                  Color statusColor;
                  if (isActive) {
                    statusColor = const Color(0xFF4CAF50); // green
                  } else if (isCompleted) {
                    statusColor = Colors.blueGrey;
                  } else {
                    statusColor = const Color(0xFFFF9800); // pending
                  }

                  IconData leadingIcon;
                  if (entry['title']!.toLowerCase().contains('scheme')) {
                    leadingIcon = Icons.event_note_rounded;
                  } else if (entry['title']!
                      .toLowerCase()
                      .contains('lucky')) {
                    leadingIcon = Icons.card_giftcard_rounded;
                  } else {
                    leadingIcon = Icons.bookmark_rounded;
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: const Color(0xFFC21807).withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (_) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  20, 16, 20, 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: Container(
                                      width: 40,
                                      height: 4,
                                      margin:
                                          const EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    entry['title'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF8B0000),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 16,
                                        color: Color(0xFFC21807),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        entry['date'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.info_rounded,
                                        size: 16,
                                        color: Color(0xFFC21807),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Status: ${entry['status']}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: statusColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    entry['details'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'More options for "${entry['title']}" coming soon ✨',
                                            ),
                                            backgroundColor:
                                                const Color(0xFFC21807),
                                            behavior: SnackBarBehavior
                                                .floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFC21807),
                                        foregroundColor: Colors.white,
                                        padding:
                                            const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: const Text(
                                        'OK',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC21807)
                                    .withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                leadingIcon,
                                color: const Color(0xFFC21807),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry['title'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF8B0000),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry['details'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_month_rounded,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            entry['date'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          entry['status'] ?? '',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // small footer text
            const SizedBox(height: 4),
            Center(
              child: Text(
                'More detailed entries & filters can be added later.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add entry flow can be implemented later ✍️'),
              backgroundColor: Color(0xFFC21807),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        backgroundColor: const Color(0xFFC21807),
        icon: const Icon(Icons.add),
        label: const Text('Add Entry'),
      ),
    );
  }
}
