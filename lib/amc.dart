// lib/amc.dart
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_selector/file_selector.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// AMCPage - standalone StatefulWidget implementing AMC features
class AMCPage extends StatefulWidget {
  const AMCPage({Key? key}) : super(key: key);

  @override
  State<AMCPage> createState() => _AMCPageState();
}

class _AMCPageState extends State<AMCPage> {
  // --- UI state ---
  String searchTerm = '';
  String filterStatus = 'all'; // all, active, expiring
  int hoveredIndex = -1;

  // Modal flags
  bool showServiceForm = false;
  bool showRenewForm = false;
  bool showDetails = false;
  bool showEnrollForm = false;
  bool showTracking = false;

  // Selected plan/service
  Map<String, dynamic>? selectedPlan;
  Map<String, dynamic>? selectedService;

  // Image/invoice temp storage
  Uint8List? pickedImageBytes;
  XFile? pickedImageFile;
  XFile? pickedInvoiceFile;
  Uint8List? pickedInvoiceBytes;

  final ImagePicker _picker = ImagePicker();

  // Form controllers
  final TextEditingController serviceIssueTypeController = TextEditingController();
  final TextEditingController serviceDescriptionController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController productBrandController = TextEditingController();

  // Form state
  DateTime? preferredDate;
  String selectedRenewalPeriod = '1';
  String selectedPaymentMethod = 'upi';
  String selectedProductCategory = 'Air Conditioner';
  String selectedPlatformType = 'in_platform';
  String selectedAmcPlan = 'basic';
  bool agreedToTerms = false;
  bool emergencyService = false;

  // --- Sample data (in-memory) ---
  List<Map<String, dynamic>> plans = [];

  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }

  void _loadSampleData() {
    plans = [
      {
        'name': 'AC Unit',
        'status': 'Active',
        'visits': '1/3',
        'expiring': false,
        'image':
            'https://images.unsplash.com/photo-1560184897-6a8b5f9c8b7a?auto=format&fit=crop&w=800&q=60',
        'model': 'Split AC 1.5 Ton',
        'purchaseDate': '15 Jan 2024',
        'expiryDate': '14 Jan 2025',
        'savings': '₹8,000',
        'category': 'Cooling',
        'serialNo': 'AC789456123',
        'coverage': 'Full Maintenance',
        'serviceHistory': ['15 Mar 2024 - Cooling Issue Fixed'],
        'serviceRequests': [
          {
            'id': 'SR001',
            'date': '20 Nov 2024',
            'issue': 'Not Cooling Properly',
            'status': 'completed',
            'technician': 'Rajesh Kumar',
            'technicianPhone': '+91 98765 43210',
            'scheduledDate': '21 Nov 2024',
            'completedDate': '21 Nov 2024',
            'tracking': [
              {
                'step': 'Request Registered',
                'timestamp': '20 Nov 2024, 10:30 AM',
                'completed': true
              },
              {
                'step': 'Technician Assigned',
                'timestamp': '20 Nov 2024, 11:15 AM',
                'completed': true
              },
              {
                'step': 'Service Completed',
                'timestamp': '21 Nov 2024, 12:30 PM',
                'completed': true
              }
            ],
            'cost': '₹0',
            'partsUsed': ['Gas Refill', 'Filter Cleaning'],
          }
        ],
      },
      {
        'name': 'Washing Machine',
        'status': 'Expiring',
        'visits': '1/3',
        'expiring': true,
        'image':
            'https://images.unsplash.com/photo-1581578017427-22f9f1a6c6df?auto=format&fit=crop&w=800&q=60',
        'model': 'Front Load 8kg',
        'purchaseDate': '20 Dec 2023',
        'expiryDate': '19 Dec 2024',
        'savings': '₹5,500',
        'category': 'Laundry',
        'serialNo': 'WM456123789',
        'coverage': 'Parts & Labor',
        'serviceHistory': ['10 Feb 2024 - Motor Repair', '15 Jan 2024 - Drain Issue'],
        'serviceRequests': [
          {
            'id': 'SR003',
            'date': '18 Nov 2024',
            'issue': 'Motor Making Noise',
            'status': 'scheduled',
            'technician': 'Vikram Singh',
            'technicianPhone': '+91 98765 43212',
            'scheduledDate': '19 Nov 2024',
            'completedDate': '',
            'tracking': [
              {
                'step': 'Request Registered',
                'timestamp': '18 Nov 2024, 02:45 PM',
                'completed': true
              },
              {'step': 'Technician Assigned', 'timestamp': '', 'completed': false},
              {'step': 'Service Scheduled', 'timestamp': '', 'completed': false}
            ],
            'cost': '₹0',
            'partsUsed': [],
          }
        ],
      },
      {
        'name': 'Refrigerator',
        'status': 'Active',
        'visits': '0/3',
        'expiring': false,
        'image':
            'https://images.unsplash.com/photo-1605902711622-cfb43c44367e?auto=format&fit=crop&w=800&q=60',
        'model': 'Double Door 300L',
        'purchaseDate': '10 Feb 2024',
        'expiryDate': '09 Feb 2025',
        'savings': '₹6,200',
        'category': 'Cooling',
        'serialNo': 'RF123789456',
        'coverage': 'Compressor & Gas',
        'serviceHistory': [],
        'serviceRequests': [],
      },
    ];
  }

  // --- Filtering logic ---
  List<Map<String, dynamic>> get filteredPlans {
    final term = searchTerm.trim().toLowerCase();
    return plans.where((p) {
      final matchesStatus = filterStatus == 'all' ||
          (filterStatus == 'active' && p['status'] == 'Active') ||
          (filterStatus == 'expiring' && p['expiring'] == true);
      final matchesSearch = term.isEmpty ||
          (p['name'] as String).toLowerCase().contains(term) ||
          (p['model'] as String).toLowerCase().contains(term) ||
          (p['category'] as String).toLowerCase().contains(term);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  // --- File / image helpers ---
  Future<void> pickProductImage() async {
    try {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          pickedImageFile = picked;
          pickedImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to pick image')));
    }
  }

  Future<void> pickInvoiceFile() async {
    try {
      final XTypeGroup groups = XTypeGroup(extensions: ['pdf', 'jpg', 'jpeg', 'png']);
      final XFile? file = await openFile(acceptedTypeGroups: [groups]);
      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          pickedInvoiceFile = file;
          pickedInvoiceBytes = bytes;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice selected')));
      }
    } catch (e) {
      debugPrint('Error picking invoice: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to pick invoice')));
    }
  }

  // --- Service request handling ---
  void openServiceForm(Map<String, dynamic> plan) {
    setState(() {
      selectedPlan = plan;
      serviceIssueTypeController.clear();
      serviceDescriptionController.clear();
      preferredDate = null;
      emergencyService = false;
    });
    _showServiceFormModal();
  }

  void submitServiceRequest() {
    if (selectedPlan == null) return;
    if (serviceIssueTypeController.text.isEmpty || serviceDescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in issue type and description')));
      return;
    }

   final newRequest = {
  'id': 'SR${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  'date': '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
  'issue': '${serviceIssueTypeController.text} - ${serviceDescriptionController.text}',
  'status': 'registered',
  'technician': 'Awaiting Assignment',
  'technicianPhone': '',
  'scheduledDate': preferredDate != null
      ? '${preferredDate!.day}/${preferredDate!.month}/${preferredDate!.year}'
      : 'To be scheduled',
  'completedDate': '',
  'tracking': [
    {
      'step': 'Request Registered',
      'timestamp':
          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${DateTime.now().hour}:${DateTime.now().minute}',
      'completed': true
    },
    {'step': 'Technician Assigned', 'timestamp': '', 'completed': false},
    {'step': 'Visit Scheduled', 'timestamp': '', 'completed': false},
    {'step': 'Service In Progress', 'timestamp': '', 'completed': false},
    {'step': 'Service Completed', 'timestamp': '', 'completed': false},
  ],
  'cost': emergencyService ? '₹500' : '₹0',
  'partsUsed': [],
  'counted': false, // <-- NEW (VERY IMPORTANT)
};


    setState(() {
      selectedPlan!['serviceRequests'] = [newRequest, ...selectedPlan!['serviceRequests']];
      
      // Clear form
      serviceIssueTypeController.clear();
      serviceDescriptionController.clear();
      preferredDate = null;
      emergencyService = false;
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service request submitted successfully!')));
    });
  }

  // --- Renew handling ---
  void openRenewModal(Map<String, dynamic> plan) {
    setState(() {
      selectedPlan = plan;
      selectedRenewalPeriod = '1';
      selectedPaymentMethod = 'upi';
    });
    _showRenewModal();
  }

  void submitRenew() {
    if (selectedPlan == null) return;
    
    setState(() {
      // Calculate new expiry date
      final currentExpiry = selectedPlan!['expiryDate'] as String;
      final yearsToAdd = int.tryParse(selectedRenewalPeriod) ?? 1;
      final newExpiryDate = 'Extended by $yearsToAdd year(s)';
      
      selectedPlan!['expiryDate'] = newExpiryDate;
      selectedPlan!['status'] = 'Active';
      selectedPlan!['expiring'] = false;
      
      final idx = plans.indexWhere((p) => p['name'] == selectedPlan!['name']);
      if (idx >= 0) plans[idx] = selectedPlan!;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Renewal successful! Payment method: ${getPaymentMethodText(selectedPaymentMethod)}'))
      );
    });
  }

  String getPaymentMethodText(String method) {
    switch (method) {
      case 'credit': return 'Credit Card';
      case 'debit': return 'Debit Card';
      case 'upi': return 'UPI';
      case 'netbanking': return 'Net Banking';
      default: return method;
    }
  }

  // --- Enrollment handling ---
  void openEnrollModal() {
    setState(() {
      pickedImageBytes = null;
      pickedImageFile = null;
      pickedInvoiceBytes = null;
      pickedInvoiceFile = null;
      userNameController.clear();
      phoneController.clear();
      productNameController.clear();
      productBrandController.clear();
      selectedProductCategory = 'Air Conditioner';
      selectedPlatformType = 'in_platform';
      selectedAmcPlan = 'basic';
      agreedToTerms = false;
    });
    _showEnrollModal();
  }

  void submitEnroll() {
    // validate required fields
    final userName = userNameController.text.trim();
    final phone = phoneController.text.trim();
    final productName = productNameController.text.trim();
    final productBrand = productBrandController.text.trim();

    if (userName.isEmpty ||
        phone.isEmpty ||
        productName.isEmpty ||
        productBrand.isEmpty ||
        !agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields and accept Terms & Conditions')));
      return;
    }

    final newProduct = {
      'name': productName,
      'status': 'Active',
    'visits': '0/3',  // Always give 3 visits for new enrollments

      'expiring': false,
      'image': pickedImageBytes != null ? null : 'https://picsum.photos/seed/${plans.length + 1}/800/600',
      'imageBytes': pickedImageBytes,
      'model': productBrand,
      'purchaseDate': '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      'expiryDate': '${DateTime.now().add(const Duration(days: 365)).day}/${DateTime.now().add(const Duration(days: 365)).month}/${DateTime.now().add(const Duration(days: 365)).year}',
      'savings': '₹0',
      'category': selectedProductCategory,
      'serialNo': 'SN${DateTime.now().millisecondsSinceEpoch}',
      'coverage': getPlanCoverage(selectedAmcPlan),
      'serviceHistory': [],
      'serviceRequests': [],
      'invoiceFileName': pickedInvoiceFile?.name,
    };
    
    setState(() {
      plans.insert(0, newProduct);
      pickedImageBytes = null;
      pickedInvoiceBytes = null;
      pickedImageFile = null;
      pickedInvoiceFile = null;
      userNameController.clear();
      phoneController.clear();
      productNameController.clear();
      productBrandController.clear();
      agreedToTerms = false;
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product enrolled successfully!')));
    });
  }

  String getPlanCoverage(String plan) {
    switch (plan) {
      case 'premium': return 'Premium Coverage (5 visits + parts)';
      case 'comprehensive': return 'Comprehensive Coverage (Unlimited visits)';
      default: return 'Basic Coverage (3 visits)';
    }
  }

  // --- Tracking view ---
  void openTracking() {
    setState(() {
      showTracking = true;
    });
    _showTrackingModal();
  }

  void openServiceDetail(Map<String, dynamic> plan, Map<String, dynamic> service) {
    setState(() {
      selectedPlan = plan;
      selectedService = service;
    });
    _showServiceDetailModal();
  }

  // --- Details view ---
  void openDetailsModal(Map<String, dynamic> plan) {
    setState(() {
      selectedPlan = plan;
    });
    _showDetailsModal();
  }

  // --- PDF Certificate generation ---
  Future<void> downloadCertificate(Map<String, dynamic> plan) async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          build: (pw.Context ctx) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('AMC CERTIFICATE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Text('Product: ${plan['name']}'),
              pw.Text('Model: ${plan['model']}'),
              pw.Text('Serial No: ${plan['serialNo']}'),
              pw.Text('Category: ${plan['category']}'),
              pw.SizedBox(height: 8),
              pw.Text('Purchase Date: ${plan['purchaseDate']}'),
              pw.Text('Expiry Date: ${plan['expiryDate']}'),
              pw.Text('Status: ${plan['status']}'),
              pw.SizedBox(height: 8),
              pw.Text('Coverage: ${plan['coverage']}'),
              pw.Text('Visits Used: ${plan['visits']}'),
              pw.Text('Total Savings: ${plan['savings']}'),
              pw.SizedBox(height: 12),
              pw.Text('Service History:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ...((plan['serviceHistory'] as List<dynamic>).map((s) => pw.Text('- $s'))),
              pw.Spacer(),
              pw.Text('Generated on: ${DateTime.now().toString().split(' ').first}', style: pw.TextStyle(fontSize: 10)),
            ],
          ),
        ),
      );

      // Save as PDF file
      final bytes = await pdf.save();
      
      if (kIsWeb) {
        // For web: use printing plugin
        await Printing.layoutPdf(onLayout: (format) async => bytes);
      } else {
        // For mobile: save to downloads directory
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/AMC_Certificate_${plan['name']}.pdf');
        await file.writeAsBytes(bytes);
        
        // Open the file
        await Printing.layoutPdf(onLayout: (format) async => bytes);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Certificate saved to ${file.path}'))
        );
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Certificate generated for ${plan['name']}'))
      );
    } catch (e) {
      debugPrint('PDF error: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to generate certificate')));
    }
  }

  // --- Helpers for status color/text ---
  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      case 'scheduled':
        return Colors.blue;
      case 'registered':
        return Colors.grey;
      default:
        return Colors.grey.shade700;
    }
  }

  String statusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Completed';
      case 'in_progress':
        return 'In Progress';
      case 'scheduled':
        return 'Scheduled';
      case 'registered':
        return 'Registered';
      default:
        return status;
    }
  }

  // --- Modal Show Methods ---
  void _showServiceFormModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.all(16),
              contentPadding: const EdgeInsets.all(16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('🛠️ Service', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Info
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDD0), // Cream background
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Product: ${selectedPlan?['name'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text('Model: ${selectedPlan?['model'] ?? ''}'),
                            const SizedBox(height: 4),
                            Text('Serial No: ${selectedPlan?['serialNo'] ?? ''}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Issue Type Dropdown
                      const Text('Issue Type', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: serviceIssueTypeController.text.isNotEmpty ? serviceIssueTypeController.text : null,
                        decoration: InputDecoration(
                          hintText: 'Select issue type',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: const Color(0xFFFFFDD0), // Cream background
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Not Working', child: Text('Not Working', style: TextStyle(color: Colors.black))),
                          DropdownMenuItem(value: 'Performance', child: Text('Performance', style: TextStyle(color: Colors.black))),
                          DropdownMenuItem(value: 'Noise', child: Text('Noise', style: TextStyle(color: Colors.black))),
                          DropdownMenuItem(value: 'Leakage', child: Text('Leakage', style: TextStyle(color: Colors.black))),
                          DropdownMenuItem(value: 'Other', child: Text('Other', style: TextStyle(color: Colors.black))),
                        ],
                        onChanged: (value) {
                          setState(() {
                            serviceIssueTypeController.text = value ?? '';
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      const Text('Issue Description', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: serviceDescriptionController,
                        decoration: InputDecoration(
                          hintText: 'Describe the issue in detail...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: const Color(0xFFFFFDD0), // Cream background
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Preferred Date
                      const Text('Preferred Date', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() {
                              preferredDate = date;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(preferredDate != null 
                            ? '${preferredDate!.day}/${preferredDate!.month}/${preferredDate!.year}'
                            : 'Select Date'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: Color(0xFFC21807)), // Red border
                          backgroundColor: const Color(0xFFFFFDD0), // Cream background
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Emergency Service (Fixed overflow)
                      SizedBox(
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            color: emergencyService ? const Color(0xFFFFFDD0) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: emergencyService ? const Color(0xFFC21807) : Colors.grey.shade300,
                            ),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: emergencyService,
                                onChanged: (value) {
                                  setState(() {
                                    emergencyService = value ?? false;
                                  });
                                },
                              ),
                              const Flexible(
                                child: Text(
                                  'Emergency Service (24-48 hrs response)',
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              submitServiceRequest();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC21807), // Red color
                            ),
                            child: const Text('Submit Request'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRenewModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.all(16),
              contentPadding: const EdgeInsets.all(16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('🔄 Renew AMC', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Info
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDD0), // Cream background
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.inventory, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Product: ${selectedPlan?['name'] ?? ''}')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Current Expiry: ${selectedPlan?['expiryDate'] ?? ''}')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Renewal Period (dropdown)
const Text('Renewal Period', style: TextStyle(fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
DropdownButtonFormField<String>(
  value: selectedRenewalPeriod,
  decoration: InputDecoration(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    filled: true,
    fillColor: const Color(0xFFFFFDD0), // Cream background
  ),
  items: const [
    DropdownMenuItem(value: '1', child: Text('1 Year - ₹2,999', style: TextStyle(color: Colors.black))),
    DropdownMenuItem(value: '2', child: Text('2 Years - ₹5,499', style: TextStyle(color: Colors.black))),
    DropdownMenuItem(value: '3', child: Text('3 Years - ₹7,999', style: TextStyle(color: Colors.black))),
  ],
  onChanged: (value) {
    setState(() {
      selectedRenewalPeriod = value ?? '1';
    });
  },
),
const SizedBox(height: 16),


                      // Benefits
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDD0), // Cream background
                          borderRadius: BorderRadius.circular(8),
                        ),
                        
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              submitRenew();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC21807), // Red color
                            ),
                            child: const Text('Proceed to Pay'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlanOption(String title, String price, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFFDD0) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFFC21807) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(price, style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.bold,
            )),
          ],
        ),
      ),
    );
  }

  void _showDetailsModal() {
    final plan = selectedPlan;
    if (plan == null) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.all(16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('📋 ${plan['name']} Details', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFFFFFDD0), // Cream background
                    ),
                    child: plan['imageBytes'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(plan['imageBytes'] as Uint8List, fit: BoxFit.cover),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              plan['image'] as String,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => const Center(child: Icon(Icons.image, size: 48, color: Colors.grey)),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Product Information (Simplified without highlights)
                  const Text('Product Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSimpleDetailRow('Model', plan['model']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Serial No', plan['serialNo']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Category', plan['category']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Purchase Date', plan['purchaseDate']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Expiry Date', plan['expiryDate']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Visits', plan['visits']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Savings', plan['savings']),
                      const SizedBox(height: 8),
                      _buildSimpleDetailRow('Status', plan['status']),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Service History
                  if ((plan['serviceHistory'] as List).isNotEmpty) ...[
                    const Text('Service History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    LimitedBox(
                      maxHeight: 150,
                      child: ListView(
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: (plan['serviceHistory'] as List).map<Widget>((s) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                const SizedBox(width: 12),
                                Expanded(child: Text(s.toString())),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => downloadCertificate(plan),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC21807), // Red color
                        ),
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Certificate'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC21807), // Red color
                        ),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSimpleDetailRow(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$title:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _showEnrollModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.all(16),
              contentPadding: const EdgeInsets.all(16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('➕ Enroll New Product', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // User Info
                      TextField(
                        controller: userNameController,
                        decoration: const InputDecoration(
                          labelText: 'User Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),

                      // Product Info
                      TextField(
                        controller: productNameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.inventory),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: productBrandController,
                        decoration: const InputDecoration(
                          labelText: 'Product Brand/Model',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.branding_watermark),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Category Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedProductCategory,
                        decoration: const InputDecoration(
                          labelText: 'Product Category',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Air Conditioner', child: Text('Air Conditioner', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Refrigerator', child: Text('Refrigerator', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Washing Machine', child: Text('Washing Machine', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Television', child: Text('Television', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Microwave Oven', child: Text('Microwave Oven', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Water Purifier', child: Text('Water Purifier', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'Other', child: Text('Other', style: TextStyle(color: Colors.black, fontSize: 14))),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedProductCategory = value ?? 'Air Conditioner';
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Platform Type
                      DropdownButtonFormField<String>(
                        value: selectedPlatformType,
                        decoration: const InputDecoration(
                          labelText: 'Platform Type',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Color(0xFFFFFDD0), // Cream background
                        ),
                        items: const [
                          DropdownMenuItem(value: 'in_platform', child: Text('In Platform', style: TextStyle(color: Colors.black, fontSize: 14))),
                          DropdownMenuItem(value: 'out_platform', child: Text('Out of Platform', style: TextStyle(color: Colors.black, fontSize: 14))),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedPlatformType = value ?? 'in_platform';
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Image Upload
                      const Text('Product Image', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await pickProductImage();
                          setState(() {});
                        },
                        icon: const Icon(Icons.photo),
                        label: const Text('Upload Image'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFFC21807), // Red color
                        ),
                      ),
                      if (pickedImageBytes != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: 160,
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(pickedImageBytes!, fit: BoxFit.cover),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Invoice Upload
                      const Text('Purchase Invoice', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await pickInvoiceFile();
                          setState(() {});
                        },
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Upload Invoice'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFFC21807), // Red color
                        ),
                      ),
                      if (pickedInvoiceFile != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFDD0), // Cream background
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.description, color: Colors.blue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  pickedInvoiceFile!.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // AMC Plan (Fixed overflow)
                      const Text('AMC Plan', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 70, // Fixed height to prevent overflow
                        child: DropdownButtonFormField<String>(
                          value: selectedAmcPlan,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Color(0xFFFFFDD0), // Cream background
                          ),
                          items: const [
                            DropdownMenuItem(value: 'basic', child: Text('Basic Plan - ₹2,999/year (3 visits)', style: TextStyle(color: Colors.black, fontSize: 13))),
                            DropdownMenuItem(value: 'premium', child: Text('Premium Plan - ₹4,999/year (5 visits + parts)', style: TextStyle(color: Colors.black, fontSize: 13))),
                            DropdownMenuItem(value: 'comprehensive', child: Text('Comprehensive Plan - ₹7,999/year (Unlimited visits)', style: TextStyle(color: Colors.black, fontSize: 13))),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedAmcPlan = value ?? 'basic';
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Terms Agreement
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDD0), // Cream background
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: agreedToTerms,
                              onChanged: (value) {
                                setState(() {
                                  agreedToTerms = value ?? false;
                                });
                              },
                            ),
                            const Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: 8.0),
                                child: Text(
                                  'I agree to the Terms & Conditions and Privacy Policy',
                                  style: TextStyle(fontSize: 14),
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Benefits
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDD0), // Cream background
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Benefits:', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            Text('✓ Free service visits'),
                            Text('✓ Priority scheduling'),
                            Text('✓ Genuine parts guarantee'),
                            Text('✓ 24/7 support'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              submitEnroll();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC21807), // Red color
                            ),
                            child: const Text('🎯 Enroll Now'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showTrackingModal() {
    final serviceRequests = <Map<String, dynamic>>[];
    for (var plan in plans) {
      final requests = plan['serviceRequests'] as List<dynamic>;
      for (var request in requests) {
        serviceRequests.add({
          'plan': plan,
          'service': request,
        });
      }
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.all(16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('📊 Service Tracking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (serviceRequests.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(Icons.build, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No Service Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text('You haven\'t raised any service requests yet.', style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC21807), // Red color
                            ),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: serviceRequests.map((entry) {
                        final plan = entry['plan'] as Map<String, dynamic>;
                        final service = entry['service'] as Map<String, dynamic>;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: const Color(0xFFFFFDD0), // Cream background
                                      ),
                                      child: plan['imageBytes'] != null
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.memory(plan['imageBytes'] as Uint8List, fit: BoxFit.cover),
                                            )
                                          : ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.network(
                                                plan['image'] as String,
                                                fit: BoxFit.cover,
                                                errorBuilder: (c, e, s) => const Center(child: Icon(Icons.image, size: 24)),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            plan['name'],
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Service ID: ${service['id']}',
                                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: statusColor(service['status']).withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        statusText(service['status']),
                                        style: TextStyle(
                                          color: statusColor(service['status']),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text('Issue: ${service['issue']}'),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Scheduled: ${service['scheduledDate']}',
                                      style: const TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: (service['tracking'] as List<dynamic>).take(3).map((step) {
                                    final completed = step['completed'] as bool;
                                    return Column(
                                      children: [
                                        Icon(
                                          completed ? Icons.check_circle : Icons.radio_button_unchecked,
                                          color: completed ? Colors.green : Colors.grey,
                                          size: 20,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _getShortStepName(step['step']),
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: completed ? Colors.green : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      openServiceDetail(plan, service);
                                      Navigator.pop(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFC21807), // Red color
                                    ),
                                    child: const Text('Track Service'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getShortStepName(String step) {
    if (step.contains('Registered')) return 'Requested';
    if (step.contains('Assigned')) return 'Assigned';
    if (step.contains('Scheduled')) return 'Scheduled';
    if (step.contains('Progress')) return 'Progress';
    if (step.contains('Completed')) return 'Completed';
    return step;
  }

  void _showServiceDetailModal() {
    if (selectedPlan == null || selectedService == null) return;
    final plan = selectedPlan!;
    final service = selectedService!;
    

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.all(16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('🚚 Service Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Info
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: const Color(0xFFFFFDD0), // Cream background
                        ),
                        child: plan['imageBytes'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(plan['imageBytes'] as Uint8List, fit: BoxFit.cover),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  plan['image'] as String,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Center(child: Icon(Icons.image)),
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('Service ID: ${service['id']}', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor(service['status']).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          statusText(service['status']),
                          style: TextStyle(
                            color: statusColor(service['status']),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Service Details
                  const Text('Service Details', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDD0), // Cream background
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Issue: ${service['issue']}'),
                        const SizedBox(height: 8),
                        Text('Request Date: ${service['date']}'),
                        const SizedBox(height: 8),
                        Text('Scheduled Date: ${service['scheduledDate']}'),
                        if (service['technician'] != 'Awaiting Assignment') ...[
                          const SizedBox(height: 8),
                          Text('Technician: ${service['technician']}'),
                          if (service['technicianPhone'] != null && service['technicianPhone'].isNotEmpty)
                            Text('Phone: ${service['technicianPhone']}'),
                        ],
                        const SizedBox(height: 8),
                        Text('Cost: ${service['cost']}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tracking Timeline
                  const Text('Service Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...(service['tracking'] as List<dynamic>).map((step) {
                    final completed = step['completed'] as bool;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: completed ? Colors.green : Colors.grey.shade300,
                              border: Border.all(
                                color: completed ? Colors.green : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: completed
                                ? const Icon(Icons.check, size: 14, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step['step'],
                                  style: TextStyle(
                                    fontWeight: completed ? FontWeight.bold : FontWeight.normal,
                                    color: completed ? Colors.green : Colors.black87,
                                  ),
                                ),
                                if (step['timestamp'] != null && (step['timestamp'] as String).isNotEmpty)
                                  Text(
                                    step['timestamp'],
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  // Parts Used
                  if ((service['partsUsed'] as List<dynamic>).isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Parts Used', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (service['partsUsed'] as List<dynamic>).map((part) {
                        return Chip(
                          label: Text(part),
                          backgroundColor: const Color(0xFFFFFDD0), // Cream background
                        );
                      }).toList(),
                    ),
                  ],

                  // Support Section
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDD0), // Cream background
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Need Help?', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),
                        ListTile(
                          leading: Icon(Icons.phone, color: Colors.blue),
                          title: Text('Call Support'),
                          subtitle: Text('1800-123-4567'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        ListTile(
                          leading: Icon(Icons.chat, color: Colors.green),
                          title: Text('Chat with us'),
                          subtitle: Text('24x7 available'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        ListTile(
                          leading: Icon(Icons.email, color: Colors.orange),
                          title: Text('Email Support'),
                          subtitle: Text('support@amcservice.com'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC21807), // Red color
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- UI Builders ---
  Widget _buildHeader() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    if (isMobile) {
      return Column(
        children: [
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              filled: true,
              fillColor: const Color(0xFFFFFDD0), // Cream background
            ),
            onChanged: (value) => setState(() => searchTerm = value),
          ),
          const SizedBox(height: 12),
          
          // Buttons Row - All in one row
          Row(
            children: [
              // Filter Dropdown (Fixed black text)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFC21807)), // Red border
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFFFFDD0), // Cream background
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: filterStatus,
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('All', style: TextStyle(color: Colors.black, fontSize: 12))),
                        DropdownMenuItem(value: 'active', child: Text('Active', style: TextStyle(color: Colors.black, fontSize: 12))),
                        DropdownMenuItem(value: 'expiring', child: Text('Expiring', style: TextStyle(color: Colors.black, fontSize: 12))),
                      ],
                      onChanged: (value) => setState(() => filterStatus = value ?? 'all'),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                      iconSize: 16,
                      isExpanded: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Tracking Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: openTracking,
                  icon: const Icon(Icons.track_changes, size: 16),
                  label: const Text('Tracking', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    minimumSize: const Size(0, 36),
                    side: const BorderSide(color: Color(0xFFC21807)), // Red border
                    backgroundColor: const Color(0xFFFFFDD0), // Cream background
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Enroll Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: openEnrollModal,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Enroll', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    minimumSize: const Size(0, 36),
                    backgroundColor: const Color(0xFFC21807), // Red color
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    
    return Row(
      children: [
        // Search Bar
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search products by name, model, category...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              filled: true,
              fillColor: const Color(0xFFFFFDD0), // Cream background
            ),
            onChanged: (value) => setState(() => searchTerm = value),
          ),
        ),
        const SizedBox(width: 12),
        
        // Filter (Fixed black text)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFC21807)), // Red border
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFFFFDD0), // Cream background
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: filterStatus,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Plans', style: TextStyle(color: Colors.black))),
                DropdownMenuItem(value: 'active', child: Text('Active', style: TextStyle(color: Colors.black))),
                DropdownMenuItem(value: 'expiring', child: Text('Expiring', style: TextStyle(color: Colors.black))),
              ],
              onChanged: (value) => setState(() => filterStatus = value ?? 'all'),
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ),
        const SizedBox(width: 12),
        
        // Tracking Button
        OutlinedButton.icon(
          onPressed: openTracking,
          icon: const Icon(Icons.track_changes),
          label: const Text('Service Tracking'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            minimumSize: const Size(0, 48),
            side: const BorderSide(color: Color(0xFFC21807)), // Red border
            backgroundColor: const Color(0xFFFFFDD0), // Cream background
          ),
        ),
        const SizedBox(width: 12),
        
        // Enroll Button
        ElevatedButton.icon(
          onPressed: openEnrollModal,
          icon: const Icon(Icons.add),
          label: const Text('Enroll New'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            minimumSize: const Size(0, 48),
            backgroundColor: const Color(0xFFC21807), // Red color
          ),
        ),
      ],
    );
  }

 Widget _buildPlanCard(Map<String, dynamic> plan, int index) {
  final isMobile = MediaQuery.of(context).size.width < 600;
  final imageBytes = plan['imageBytes'] as Uint8List?;
  final serviceRequests = plan['serviceRequests'] as List<dynamic>;
  
  return Card(
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Image Section
        Container(
          height: isMobile ? 140 : 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDD0), // Cream background
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: imageBytes != null
              ? ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.memory(imageBytes, fit: BoxFit.cover),
                )
              : ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    plan['image'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_not_supported, size: 40, color: Colors.grey.shade400),
                          const SizedBox(height: 8),
                          Text(plan['name'], style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        
        // Content Section
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Name and Status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan['name'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: plan['expiring'] ? Colors.orange.shade100 : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      plan['status'],
                      style: TextStyle(
                        color: plan['expiring'] ? Colors.orange.shade900 : Colors.green.shade900,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Model
              const SizedBox(height: 4),
              Text(
                plan['model'],
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              
              // Details Row
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Visits', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      Text(plan['visits'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Expires', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      Text(plan['expiryDate'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Savings', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      Text(plan['savings'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                ],
              ),
              
              // Progress Bar
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: _getProgressValue(plan['visits'] as String),
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(
                  plan['expiring'] ? Colors.orange : Colors.green,
                ),
              ),
              
              // Expiry Warning (Fixed overflow by removing container padding)
              if (plan['expiring']) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.warning, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Expires in 15 days',
                        style: TextStyle(color: Colors.orange.shade800),
                      ),
                    ),
                  ],
                ),
              ],
              
              // Service Requests Badge (Fixed overflow by removing container)
              if (serviceRequests.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.notifications_active, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${serviceRequests.length} active service ${serviceRequests.length == 1 ? 'request' : 'requests'}',
                        style: const TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ],
              
              // Action Buttons - Fixed overflow
              const SizedBox(height: 16),
              SizedBox(
                height: 50, // Fixed height to prevent overflow
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => openServiceForm(plan),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC21807), // Red color
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.build, size: 20),
                            SizedBox(width: 8),
                            Text('Service'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: isMobile ? 90 : 110,
                      child: plan['expiring']
                          ? OutlinedButton(
                              onPressed: () => openRenewModal(plan),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFC21807), // Red color
                                side: const BorderSide(color: Color(0xFFC21807)), // Red border
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.autorenew, size: 18),
                                  SizedBox(width: 4),
                                  Text('Renew'),
                                ],
                              ),
                            )
                          : OutlinedButton(
                              onPressed: () => openDetailsModal(plan),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: const BorderSide(color: Color(0xFFC21807)), // Red border
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.info, size: 18),
                                  SizedBox(width: 4),
                                  Text('Details'),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  double _getProgressValue(String visits) {
    final parts = visits.split('/');
    if (parts.length != 2) return 0.0;
    final used = int.tryParse(parts[0]) ?? 0;
    final total = parts[1].toLowerCase() == 'unlimited' ? 1 : int.tryParse(parts[1]) ?? 3;
    if (total == 0) return 0.0;
    return (used / total).clamp(0.0, 1.0);
  }

  Widget _buildPlanGrid() {
    final filtered = filteredPlans;
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    if (filtered.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search or filters',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: openEnrollModal,
              icon: const Icon(Icons.add),
              label: const Text('Enroll New Product'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: const Color(0xFFC21807), // Red color
              ),
            ),
          ],
        ),
      );
    }
    
    final crossAxisCount = isMobile ? 1 : (MediaQuery.of(context).size.width / 350).floor().clamp(1, 4);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 0 : 16,
        mainAxisSpacing: isMobile ? 16 : 16,
        childAspectRatio: isMobile ? 0.7 : 0.65,
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildPlanCard(filtered[index], index),
    );
  }

  // --- Main build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807), // Red color
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'AMC PLANS',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        color: const Color(0xFFFFFDD0), // Cream background
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plan count
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      '${filteredPlans.length} product${filteredPlans.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  
                  // Search and Filter Row
                  _buildHeader(),
                  const SizedBox(height: 20),
                  
                  // Plan Grid
                  _buildPlanGrid(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    serviceIssueTypeController.dispose();
    serviceDescriptionController.dispose();
    userNameController.dispose();
    phoneController.dispose();
    productNameController.dispose();
    productBrandController.dispose();
    super.dispose();
  }
}