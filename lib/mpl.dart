// lib/mpl.dart
// enotre app theme: cream background + kumkum red (0xFFFFFDD0 and 0xFFC21807)
// Single-file Flutter page converted from a React MPLPlans component
//
// Dependencies (add to pubspec.yaml):
//   file_picker: ^5.2.6
// Optionally (for real payments):
//   razorpay_flutter: ^1.2.7

import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// App-specific colors for enotre app
const Color kCream = Color(0xFFFFFDD0); // Cream background
const Color kKumkum = Color(0xFFC21807); // Red color for Kumkum theme

void main() {
  runApp(const MaterialApp(
    home: MPLPlansPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class MPLPlan {
  final int id;
  final String name;
  final String status;
  final String support;
  final bool paymentDue;
  final int amount; // per month
  final int daysCompleted;
  final int totalDays;
  final String category;

  MPLPlan({
    required this.id,
    required this.name,
    required this.status,
    required this.support,
    required this.paymentDue,
    required this.amount,
    required this.daysCompleted,
    required this.totalDays,
    required this.category,
  });

  MPLPlan copyWith({
    int? id,
    String? name,
    String? status,
    String? support,
    bool? paymentDue,
    int? amount,
    int? daysCompleted,
    int? totalDays,
    String? category,
  }) {
    return MPLPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      support: support ?? this.support,
      paymentDue: paymentDue ?? this.paymentDue,
      amount: amount ?? this.amount,
      daysCompleted: daysCompleted ?? this.daysCompleted,
      totalDays: totalDays ?? this.totalDays,
      category: category ?? this.category,
    );
  }
}

enum ToastType { info, success, error }

class _ToastData {
  final String id;
  final String message;
  final ToastType type;

  _ToastData({required this.id, required this.message, required this.type});
}

class MPLPlansPage extends StatefulWidget {
  const MPLPlansPage({Key? key}) : super(key: key);

  @override
  State<MPLPlansPage> createState() => _MPLPlansPageState();
}

class _MPLPlansPageState extends State<MPLPlansPage> with TickerProviderStateMixin {
  final List<MPLPlan> _mplPlans = [
    MPLPlan(id: 1, name: 'TV Plan', status: 'Active', support: '80%', paymentDue: false, amount: 1200, daysCompleted: 45, totalDays: 365, category: 'Electronics'),
    MPLPlan(id: 2, name: 'Audio System', status: 'Payment Due', support: '70%', paymentDue: true, amount: 800, daysCompleted: 120, totalDays: 365, category: 'Electronics'),
    MPLPlan(id: 3, name: 'Laptop Plan', status: 'Active', support: '85%', paymentDue: false, amount: 2500, daysCompleted: 200, totalDays: 365, category: 'Electronics'),
    MPLPlan(id: 4, name: 'Refrigerator', status: 'Expired', support: '0%', paymentDue: false, amount: 1500, daysCompleted: 365, totalDays: 365, category: 'Appliances'),
    MPLPlan(id: 5, name: 'Washing Machine', status: 'Payment Due', support: '60%', paymentDue: true, amount: 1000, daysCompleted: 30, totalDays: 365, category: 'Appliances'),
    MPLPlan(id: 6, name: 'Mobile Phone', status: 'Active', support: '90%', paymentDue: false, amount: 600, daysCompleted: 150, totalDays: 365, category: 'Electronics'),
  ];

  String _statusFilter = 'all';
  MPLPlan? _selectedPlan;
  final List<_ToastData> _toasts = [];

  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _staggerController.forward();
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _addToast(String message, {ToastType type = ToastType.info}) {
    final toast = _ToastData(id: DateTime.now().millisecondsSinceEpoch.toString(), message: message, type: type);
    setState(() => _toasts.add(toast));

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _toasts.removeWhere((t) => t.id == toast.id));
      }
    });
  }

  /// UPDATED: Removed unwanted info toasts ("Loading...", "Opening payment...")
  Future<void> _handlePayment(MPLPlan plan) async {
    await Future.delayed(const Duration(milliseconds: 700));
    await Future.delayed(const Duration(milliseconds: 900));

    final success = Random().nextBool();
    if (success) {
      _addToast('Payment successful! Payment ID: pay_${DateTime.now().millisecondsSinceEpoch}', type: ToastType.success);
      setState(() {
        final i = _mplPlans.indexWhere((p) => p.id == plan.id);
        if (i != -1) _mplPlans[i] = _mplPlans[i].copyWith(status: 'Active', paymentDue: false);
      });
    } else {
      _addToast('Payment failed. Try again.', type: ToastType.error);
    }
  }

  /// UPDATED: Removed "Opening file picker..." toast
  Future<void> _handleVideoUpload(MPLPlan plan) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.video);
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        _addToast('Video uploaded successfully for ${plan.name}', type: ToastType.success);
        if (kDebugMode) print('Picked video: ${file.name}');
      } else {
        _addToast('No file selected', type: ToastType.info);
      }
    } catch (e) {
      _addToast('Video upload failed', type: ToastType.error);
    }
  }

  void _openServiceRequest(MPLPlan plan) {
    setState(() => _selectedPlan = plan);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: _ServiceRequestSheet(
          plan: plan,
          onSubmit: (serviceType, desc) {
            _addToast('Service request submitted for ${plan.name}', type: ToastType.success);
            Navigator.of(context).pop();
          },
        ),
      ),
    ).whenComplete(() => setState(() => _selectedPlan = null));
  }

  void _openRenewSheet(MPLPlan plan) {
    setState(() => _selectedPlan = plan);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: _RenewRequestSheet(
          plan: plan,
          onSubmit: (months, payerName, contact) async {
            _addToast('Submitting renewal for ${plan.name}...', type: ToastType.info);
            await Future.delayed(const Duration(milliseconds: 900));

            setState(() {
              final i = _mplPlans.indexWhere((p) => p.id == plan.id);
              if (i != -1) _mplPlans[i] =
                  _mplPlans[i].copyWith(status: 'Active', paymentDue: false);
            });

            _addToast('Renewal successful for ${plan.name} ($months months).', type: ToastType.success);
            Navigator.of(context).pop();
          },
        ),
      ),
    ).whenComplete(() => setState(() => _selectedPlan = null));
  }

  List<MPLPlan> get _filteredPlans {
    if (_statusFilter == 'all') return _mplPlans;
    if (_statusFilter == 'active') return _mplPlans.where((p) => p.status == 'Active').toList();
    if (_statusFilter == 'expired') return _mplPlans.where((p) => p.status == 'Expired').toList();
    if (_statusFilter == 'payment-due') return _mplPlans.where((p) => p.status == 'Payment Due').toList();
    return _mplPlans;
  }

  int get _activePlansCount => _mplPlans.where((p) => p.status != 'Expired').length;
  int get _duePaymentsCount => _mplPlans.where((p) => p.paymentDue).length;
  int get _totalSavings => _mplPlans.fold<int>(0, (s, p) => s + p.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(
        title: Text('🔄 MY MPL PLANS ($_activePlansCount)'),
        backgroundColor: kKumkum,
        elevation: 2,
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => _statusFilter = v),
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'all', child: Text('All Plans')),
              PopupMenuItem(value: 'active', child: Text('Active')),
              PopupMenuItem(value: 'expired', child: Text('Expired')),
              PopupMenuItem(value: 'payment-due', child: Text('Payment Due')),
            ],
            icon: const Icon(Icons.filter_list),
          )
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCard(),
                const SizedBox(height: 16),
                _buildPlansGrid(),
                const SizedBox(height: 16),
                _buildBenefitsCard(),
                const SizedBox(height: 40),
              ],
            ),
          ),

          /// Toast overlay
          Positioned(
            top: 20,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _toasts.map((t) => _ToastWidget(
                  key: ValueKey(t.id),
                  data: t,
                  onClose: () => setState(() => _toasts.removeWhere((x) => x.id == t.id))
              )).toList(),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _statBlock('Total Savings', '₹$_totalSavings'),
            _statBlock('Active Plans', '$_activePlansCount'),
            _statBlock('Due Payments', '$_duePaymentsCount'),
            _statBlock('Categories', '3'),
          ],
        ),
      ),
    );
  }

  Widget _statBlock(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kKumkum)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildPlansGrid() {
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount =
                constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
            final list = _filteredPlans;

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3 / 2,
              ),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final plan = list[index];
                final animation = CurvedAnimation(
                  parent: _staggerController,
                  curve: Interval(
                      (index / max(1, list.length)) * 0.6, 1.0,
                      curve: Curves.easeOut),
                );

                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                    child: _PlanCard(
                      plan: plan,
                      onPay: _handlePayment,
                      onUploadVideo: _handleVideoUpload,
                      onService: _openServiceRequest,
                      onRenew: _openRenewSheet,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBenefitsCard() {
    final benefits = [
      'Monthly payment flexibility',
      'Support coverage decreases yearly',
      'Video proof for claims',
      'Pause/resume once per year',
      '24/7 Customer support',
      'Quick service response',
    ];

    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('💡 MPL Benefits',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: benefits.map((b) => Chip(label: Text(b))).toList(),
            )
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatefulWidget {
  final MPLPlan plan;
  final Future<void> Function(MPLPlan) onPay;
  final Future<void> Function(MPLPlan) onUploadVideo;
  final void Function(MPLPlan) onService;
  final void Function(MPLPlan) onRenew;

  const _PlanCard({
    Key? key,
    required this.plan,
    required this.onPay,
    required this.onUploadVideo,
    required this.onService,
    required this.onRenew,
  }) : super(key: key);

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.0,
      upperBound: 6.0,
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _onEnter(bool hover) {
    if (hover)
      _hoverController.forward();
    else
      _hoverController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final progress = plan.totalDays == 0
        ? 0.0
        : (plan.daysCompleted / plan.totalDays).clamp(0.0, 1.0);

    final statusColor = plan.status == 'Payment Due'
        ? Colors.orange
        : (plan.status == 'Expired' ? Colors.redAccent : kKumkum);

    return MouseRegion(
      onEnter: (_) => _onEnter(true),
      onExit: (_) => _onEnter(false),
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          final elevation = _hoverController.value;

          return Transform.translate(
            offset: Offset(0, -elevation),
            child: Material(
              elevation: elevation,
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.name,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(6)),
                              child: Text(plan.category,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                            )
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(plan.status,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor)),
                        )
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text('Support: ${plan.support}',
                        style: const TextStyle(fontSize: 13, color: Colors.black54)),

                    const SizedBox(height: 8),

                    /// PROGRESS BAR
                    LayoutBuilder(builder: (context, constraints) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: progress),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          final barWidth = constraints.maxWidth * value;

                          return Stack(
                            children: [
                              Container(
                                height: 8,
                                decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(6)),
                              ),
                              Container(
                                height: 8,
                                width: barWidth,
                                decoration: BoxDecoration(
                                    color: plan.status == 'Expired'
                                        ? Colors.grey
                                        : kKumkum,
                                    borderRadius: BorderRadius.circular(6)),
                              ),
                            ],
                          );
                        },
                      );
                    }),

                    const SizedBox(height: 6),

                    Text('${plan.daysCompleted}/${plan.totalDays} days completed',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black45)),

                    const Spacer(),

                    /// BUTTON ROW
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: plan.paymentDue
                                ? () => widget.onRenew(plan)
                                : (plan.status == 'Expired'
                                    ? null
                                    : () => widget.onService(plan)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: plan.paymentDue
                                  ? kKumkum.withOpacity(0.9)
                                  : kKumkum,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              elevation: 2,
                            ),
                            child: Text(plan.paymentDue
                                ? 'Renew'
                                : (plan.status == 'Expired'
                                    ? 'Plan Expired'
                                    : 'Service')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: plan.status == 'Expired'
                                ? null
                                : () => widget.onUploadVideo(plan),
                            style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              side:
                                  BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Upload Video'),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ServiceRequestSheet extends StatefulWidget {
  final MPLPlan plan;
  final void Function(String serviceType, String description) onSubmit;

  const _ServiceRequestSheet(
      {Key? key, required this.plan, required this.onSubmit})
      : super(key: key);

  @override
  State<_ServiceRequestSheet> createState() => _ServiceRequestSheetState();
}

class _ServiceRequestSheetState extends State<_ServiceRequestSheet> {
  String _serviceType = 'repair';
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(6)),
            ),
          ),
          const SizedBox(height: 12),

          Text('Service Request - ${widget.plan.name}',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            isExpanded: true,
            value: _serviceType,
            items: const [
              DropdownMenuItem(value: 'repair', child: Text('Repair')),
              DropdownMenuItem(
                  value: 'maintenance', child: Text('Maintenance')),
              DropdownMenuItem(
                  value: 'inspection', child: Text('Inspection')),
            ],
            onChanged: (v) => setState(() => _serviceType = v ?? 'repair'),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _descController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Describe the issue...'),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  widget.onSubmit(
                      _serviceType, _descController.text.trim());
                },
                style:
                    ElevatedButton.styleFrom(backgroundColor: kKumkum),
                child: const Text('Submit Request'),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class _RenewRequestSheet extends StatefulWidget {
  final MPLPlan plan;
  final Future<void> Function(int, String, String) onSubmit;

  const _RenewRequestSheet(
      {Key? key, required this.plan, required this.onSubmit})
      : super(key: key);

  @override
  State<_RenewRequestSheet> createState() => _RenewRequestSheetState();
}

class _RenewRequestSheetState extends State<_RenewRequestSheet> {
  final TextEditingController _monthsController =
      TextEditingController(text: '1');
  final TextEditingController _payerController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _monthsController.dispose();
    _payerController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final months = int.tryParse(_monthsController.text.trim()) ?? 1;
    final payer = _payerController.text.trim();
    final contact = _contactController.text.trim();

    setState(() => _submitting = true);

    try {
      await widget.onSubmit(months, payer, contact);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount =
        (int.tryParse(_monthsController.text.trim()) ?? 1) *
            widget.plan.amount;

    return Container(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
              child: Container(
            width: 40,
            height: 6,
            decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(6)),
          )),

          const SizedBox(height: 12),

          Text('Renewal Application - ${widget.plan.name}',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),

          TextField(
            controller: _monthsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), labelText: 'Months'),
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _payerController,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), labelText: 'Payer name'),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _contactController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), labelText: 'Contact'),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Estimated amount',
                  style: TextStyle(color: Colors.black54)),
              Text('₹$totalAmount',
                  style: const TextStyle(
                      color: kKumkum,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: kKumkum),
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Submit Renewal'),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class _ToastWidget extends StatefulWidget {
  final _ToastData data;
  final VoidCallback onClose;

  const _ToastWidget(
      {Key? key, required this.data, required this.onClose})
      : super(key: key);

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// UPDATED: success → green, error → redAccent, info → green
  Color _bgColor() {
    switch (widget.data.type) {
      case ToastType.success:
        return Colors.green;
      case ToastType.error:
        return Colors.redAccent;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _ctrl,
      child: SlideTransition(
        position: Tween<Offset>(
                begin: const Offset(0.4, -0.3), end: Offset.zero)
            .animate(_ctrl),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: _bgColor(),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6)
              ]),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                  child: Text(widget.data.message,
                      style: const TextStyle(color: Colors.white))),
              const SizedBox(width: 8),
              GestureDetector(
                  onTap: widget.onClose,
                  child: const Icon(Icons.close,
                      color: Colors.white, size: 18)),
            ],
          ),
        ),
      ),
    );
  }
}
