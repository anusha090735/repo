// lib/profile.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth_service.dart';

class ProfilePage extends StatefulWidget {
  final AuthService authService;

  const ProfilePage({Key? key, required this.authService}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Tabs: 0 = Profile Info, 1 = Address, 2 = Bank, 3 = Wallet, 4 = Help
  int _selectedTabIndex = 0;

  // Labels & icons for footer tabs
  final List<String> _tabTitles = [
    'Profile',
    'Address',
    'Bank',
    'Wallet',
    'Help',
  ];

  final List<IconData> _tabIcons = [
    Icons.person_rounded,
    Icons.location_on_rounded,
    Icons.account_balance_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.help_outline_rounded,
  ];

  // Profile image
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // Profile info controllers
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  // Address controllers
  final TextEditingController _addressLineController =
      TextEditingController(text: '123, Old Street, Sample Nagar');
  final TextEditingController _cityController =
      TextEditingController(text: 'Hyderabad');
  final TextEditingController _pincodeController =
      TextEditingController(text: '500001');

  // Bank controllers
  final TextEditingController _bankNameController =
      TextEditingController(text: 'Sample Bank');
  final TextEditingController _accountNumberController =
      TextEditingController(text: 'XXXXXX1234');
  final TextEditingController _ifscController =
      TextEditingController(text: 'SAMP0000123');

  // Wallet amount
  double _walletBalance = 12500.50;

  // Profile data
  Map<String, dynamic>? _profileData;

  @override
  void initState() {
    super.initState();

    final String username = widget.authService.currentUsername ?? 'Kumkum';
    final String email = widget.authService.currentUser ?? 'user@example.com';

    _nameController = TextEditingController(text: username);
    _emailController = TextEditingController(text: email);

    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _mobileController.dispose();
    _addressLineController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    if (widget.authService.currentUserId != null) {
      _profileData = await widget.authService.getProfile(widget.authService.currentUserId!);
      if (_profileData != null) {
        setState(() {
          _nameController.text = _profileData!['name'] ?? _nameController.text;
          _emailController.text = _profileData!['email'] ?? _emailController.text;
          _dobController.text = _profileData!['dob'] ?? '';
          _mobileController.text = _profileData!['mobile'] ?? '';
          _addressLineController.text = _profileData!['address'] ?? _addressLineController.text;
          _cityController.text = _profileData!['city'] ?? _cityController.text;
          _pincodeController.text = _profileData!['pincode'] ?? _pincodeController.text;
          _bankNameController.text = _profileData!['bank_name'] ?? _bankNameController.text;
          _accountNumberController.text = _profileData!['account_number'] ?? _accountNumberController.text;
          _ifscController.text = _profileData!['ifsc'] ?? _ifscController.text;
        });
      }
    }
  }

  Future<void> _pickProfileImage() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  void _showSavedSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFC21807),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Future<void> _saveProfileInfo() async {
    if (widget.authService.currentUserId == null) return;

    final Map<String, dynamic> data = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'dob': _dobController.text.trim(),
      'mobile': _mobileController.text.trim(),
    };

    bool success;
    if (_profileData == null) {
      data['user_id'] = widget.authService.currentUserId;
      success = await widget.authService.createProfile(data);
    } else {
      success = await widget.authService.updateProfile(widget.authService.currentUserId!, data);
    }

    if (success) {
      _showSavedSnackBar('Profile details saved successfully');
      _loadProfileData(); // reload to update _profileData
    } else {
      _showSavedSnackBar('Failed to save profile details');
    }
  }

  Future<void> _saveAddress() async {
    if (widget.authService.currentUserId == null) return;

    final Map<String, dynamic> data = {
      'address': _addressLineController.text.trim(),
      'city': _cityController.text.trim(),
      'pincode': _pincodeController.text.trim(),
    };

    bool success;
    if (_profileData == null) {
      data['user_id'] = widget.authService.currentUserId;
      success = await widget.authService.createProfile(data);
    } else {
      success = await widget.authService.updateProfile(widget.authService.currentUserId!, data);
    }

    if (success) {
      _showSavedSnackBar('Address updated successfully');
      _loadProfileData();
    } else {
      _showSavedSnackBar('Failed to update address');
    }
  }

  Future<void> _saveBankDetails() async {
    if (widget.authService.currentUserId == null) return;

    final Map<String, dynamic> data = {
      'bank_name': _bankNameController.text.trim(),
      'account_number': _accountNumberController.text.trim(),
      'ifsc': _ifscController.text.trim(),
    };

    bool success;
    if (_profileData == null) {
      data['user_id'] = widget.authService.currentUserId;
      success = await widget.authService.createProfile(data);
    } else {
      success = await widget.authService.updateProfile(widget.authService.currentUserId!, data);
    }

    if (success) {
      _showSavedSnackBar('Bank details saved successfully');
      _loadProfileData();
    } else {
      _showSavedSnackBar('Failed to save bank details');
    }
  }

  Future<void> _callSupport() async {
    // change number to your real support number
    final Uri uri = Uri(scheme: 'tel', path: '9676324754');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showSavedSnackBar('Unable to open dialer');
    }
  }

  // ---------------- DOB DATE PICKER ----------------

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String year = date.year.toString();
    return '$day/$month/$year';
  }

  Future<void> _selectDob() async {
    // default initial date
    DateTime initialDate = DateTime(2000, 1, 1);
    final DateTime firstDate = DateTime(1900, 1, 1);
    final DateTime lastDate = DateTime.now();

    // Try to parse existing value in controller (DD/MM/YYYY)
    if (_dobController.text.isNotEmpty) {
      try {
        final parts = _dobController.text.split('/');
        if (parts.length == 3) {
          final int day = int.parse(parts[0]);
          final int month = int.parse(parts[1]);
          final int year = int.parse(parts[2]);
          initialDate = DateTime(year, month, day);
        }
      } catch (_) {
        // if parsing fails, keep default initialDate
      }
    }

    // Make sure initialDate is within range
    if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Select Date of Birth',
      builder: (context, child) {
        // Optional: theme the date picker with your red color
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFC21807), // header background color & buttons
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = _formatDate(picked);
      });
    }
  }

  // ---------- FOOTER NAVIGATION ----------

  Widget _buildBottomFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_tabTitles.length, (index) {
          final bool isActive = index == _selectedTabIndex;
          return _buildFooterItem(
            icon: _tabIcons[index],
            label: _tabTitles[index],
            isActive: isActive,
            onTap: () {
              setState(() {
                _selectedTabIndex = index;
              });
            },
          );
        }),
      ),
    );
  }

  Widget _buildFooterItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final Color activeColor = const Color(0xFFC21807);
    final Color inactiveColor = Colors.grey.shade600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDD0),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: SingleChildScrollView(
                  key: ValueKey<int>(_selectedTabIndex),
                  child: _buildTabContent(),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomFooter(),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildProfileInfoTab();
      case 1:
        return _buildAddressTab();
      case 2:
        return _buildBankTab();
      case 3:
        return _buildWalletTab();
      case 4:
        return _buildHelpTab();
      default:
        return const SizedBox.shrink();
    }
  }

  // 1️⃣ PROFILE INFO TAB
  Widget _buildProfileInfoTab() {
    return Column(
      children: [
        const SizedBox(height: 10),

        // PROFILE IMAGE WITH EDIT ICON
        Center(
          child: Stack(
            children: [
              GestureDetector(
                onTap: _pickProfileImage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        _profileImage != null ? FileImage(_profileImage!) : null,
                    child: _profileImage == null
                        ? const Icon(
                            Icons.person_rounded,
                            size: 50,
                            color: Color(0xFFC21807),
                          )
                        : null,
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _pickProfileImage,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC21807),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // NAME
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            prefixIcon: Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        // EMAIL
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email ID',
            prefixIcon: Icon(Icons.email_outlined),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        // DOB with Date Picker
        TextField(
          controller: _dobController,
          readOnly: true, // prevent keyboard
          decoration: const InputDecoration(
            labelText: 'Date of Birth',
            hintText: 'DD/MM/YYYY',
            prefixIcon: Icon(Icons.calendar_today_rounded),
            border: OutlineInputBorder(),
          ),
          onTap: _selectDob,
        ),
        const SizedBox(height: 14),

        // MOBILE
        TextField(
          controller: _mobileController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Mobile Number',
            prefixIcon: Icon(Icons.phone_android_rounded),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 24),

        // SAVE BUTTON
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveProfileInfo,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC21807),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  // 2️⃣ ADDRESS TAB
  Widget _buildAddressTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Your Address',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8B0000),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _addressLineController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Address',
            prefixIcon: Icon(Icons.home_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'City',
            prefixIcon: Icon(Icons.location_city_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _pincodeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Pincode',
            prefixIcon: Icon(Icons.local_post_office_rounded),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveAddress,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC21807),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Save Address',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  // 3️⃣ BANK TAB
  Widget _buildBankTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Bank Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8B0000),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _bankNameController,
          decoration: const InputDecoration(
            labelText: 'Bank Name',
            prefixIcon: Icon(Icons.account_balance_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _accountNumberController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Account Number',
            prefixIcon: Icon(Icons.confirmation_number_rounded),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _ifscController,
          decoration: const InputDecoration(
            labelText: 'IFSC Code',
            prefixIcon: Icon(Icons.code_rounded),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveBankDetails,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC21807),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Save Bank Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  // 4️⃣ WALLET TAB (no GIF, clean UI)
  Widget _buildWalletTab() {
    return Column(
      children: [
        const SizedBox(height: 16),

        // Decorative wallet header card
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 3,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFD54F),
                  Color(0xFFFFB300),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 40,
                  color: Colors.white,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Your Kumkum & Papusu Wallet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          child: Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: const Color(0xFFC21807).withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 24.0, horizontal: 20.0),
              child: Column(
                children: [
                  const Text(
                    'Wallet Balance',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Animated amount counter
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _walletBalance),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Text(
                        '₹ ${value.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF8B0000),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 8),
                  const Text(
                    'Amount available in your Kumkum & Papusu wallet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // 5️⃣ HELP TAB
  Widget _buildHelpTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 30),
        const Icon(
          Icons.support_agent_rounded,
          size: 60,
          color: Color(0xFFC21807),
        ),
        const SizedBox(height: 16),
        const Text(
          'Need Help?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8B0000),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'If you have any questions about\nschemes, payments or wallet,\ncall our support team.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _callSupport,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC21807),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.call),
            label: const Text(
              'Call Support',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
