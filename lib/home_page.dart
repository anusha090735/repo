// lib/home_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

import 'auth_service.dart';
import 'login_page.dart';
import 'profile.dart';
import 'luckydraws.dart';
import 'cashback.dart';
import 'schemes.dart';
import 'products.dart';
import 'entities.dart'; // <-- Entities page import
import 'settings.dart'; // <-- Settings page import
import 'games.dart';    // <-- Games page import

// Import MPL and AMC pages so we can navigate to them from Services page
import 'mpl.dart';
import 'amc.dart';

class HomePage extends StatefulWidget {
  final AuthService authService;
  const HomePage({Key? key, required this.authService}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  static const double _heroHeight = 200;

  late AnimationController _drawerController;
  late Animation<double> _drawerAnimation;
  bool _isDrawerOpen = false;
  int _selectedIndex = 0;
  late String _username;

  bool _notificationsEnabled = false; // notifications flag

  // Video player for banner section (inside hero carousel)
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;
  double _currentVolume = 0.5;

  // Volume UI visibility (like Hotstar)
  bool _showVolumeSlider = false;
  Timer? _volumeUiTimer;

  // Selected offer in "More About Our Offers"
  int _selectedOfferIndex = 0;

  // Hero banners auto cycle
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  late PageController _bannerPageController;

  // Control whether banner auto-cycle is allowed (start it only after video plays 3s)
  bool _allowBannerCycle = false;

  @override
  void initState() {
    super.initState();
    _username = widget.authService.currentUsername ?? 'Kumkum';

    _drawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _drawerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _drawerController,
        curve: Curves.easeInOut,
      ),
    );

    _bannerPageController = PageController(initialPage: 0);

    // --- Video controller setup ---
    _videoController = VideoPlayerController.network(
      // You can replace with your own money-themed video URL later
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    );

    _videoController.setLooping(true);
    _videoController.setVolume(_currentVolume);

    // Initialize video; autoplay when ready; after autoplay for 3 seconds -> enable banner cycle (2s)
    _videoController.initialize().then((_) async {
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = true;
      });

      // Autoplay the video immediately when initialized
      try {
        await _videoController.play();
      } catch (e) {
        // ignore play errors on some platforms
      }

      // Wait 3 seconds of playing (not necessarily continuous playback detection)
      // If you want to ensure actual "3 seconds of playing" you could check position updates.
      Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        // Allow banner auto-cycle and start with 2s interval
        _allowBannerCycle = true;
        _startBannerCycle(intervalSeconds: 2);
      });
    }).catchError((error) {
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = false;
      });

      // As a fallback, start the banner cycle after a safe delay even if video fails,
      // but keep a slightly longer delay to ensure the user sees initial screen:
      Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        _allowBannerCycle = true;
        _startBannerCycle(intervalSeconds: 2);
      });
    });

    // Note: we intentionally DON'T call _startBannerCycle() here — we start it only after the video plays 3s.
  }

  void _startBannerCycle({int intervalSeconds = 2}) {
    // Stop existing timer if any
    _bannerTimer?.cancel();

    // Only start if allowed (this ensures we call this function only when allowedBannerCycle true)
    if (!_allowBannerCycle) return;

    _bannerTimer = Timer.periodic(Duration(seconds: intervalSeconds), (_) {
      if (!mounted) return;
      // Determine number of pages in hero (3 text banners + 1 video banner = 4)
      const int totalPages = 4;
      setState(() {
        _currentBannerIndex = (_currentBannerIndex + 1) % totalPages;
      });
      _bannerPageController.animateToPage(
        _currentBannerIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _showVolumeControls() {
    _volumeUiTimer?.cancel();
    setState(() {
      _showVolumeSlider = true;
    });
    _volumeUiTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _showVolumeSlider = false;
      });
    });
  }

  @override
  void dispose() {
    _drawerController.dispose();
    _videoController.dispose();
    _bannerPageController.dispose();
    _bannerTimer?.cancel();
    _volumeUiTimer?.cancel();
    super.dispose();
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
      if (_isDrawerOpen) {
        _drawerController.forward();
      } else {
        _drawerController.reverse();
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (_isDrawerOpen) _toggleDrawer();
    });
  }

  void _logout() async {
    _toggleDrawer();
    await Future.delayed(const Duration(milliseconds: 400));
    await widget.authService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(authService: widget.authService),
      ),
      (route) => false,
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  void _showNotificationPermissionSnackBar() {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final alreadyOn = _notificationsEnabled;

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFC21807),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                alreadyOn
                    ? 'Notifications are already ON'
                    : 'Allow FLH app notifications?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
            if (!alreadyOn)
              TextButton(
                onPressed: () {
                  setState(() {
                    _notificationsEnabled = true;
                  });
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    SnackBar(
                      content: const Text('Notifications enabled 🎉'),
                      backgroundColor: const Color(0xFFC21807),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFFFC107),
                ),
                child: const Text(
                  'ALLOW',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            TextButton(
              onPressed: () {
                messenger.hideCurrentSnackBar();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'DISMISS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------- BOTTOM FOOTER NAVIGATION --------

  void _onFooterTap(String key) {
    if (key == 'home') {
      setState(() {
        _selectedIndex = 0; // show home tab content
      });
    } else if (key == 'entries') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EntitiesPage(), // <-- no const
        ),
      );
    } else if (key == 'profile') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ProfilePage(authService: widget.authService),
        ),
      );
    }
  }

  Widget _buildBottomFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildFooterItem(
            icon: Icons.home_rounded,
            label: 'Home',
            isActive: true, // home is main
            onTap: () => _onFooterTap('home'),
          ),
          _buildFooterItem(
            icon: Icons.book_rounded,
            label: 'My Entries',
            isActive: false,
            onTap: () => _onFooterTap('entries'),
          ),
          _buildFooterItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            isActive: false,
            onTap: () => _onFooterTap('profile'),
          ),
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------- BUILD -------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDD0), // cream background
      body: Stack(
        children: [
          // Main Content
          Column(
            children: [
              // Top Bar (rectangular, content near bottom)
              Container(
                height: 100,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFC21807), // kumkum red
                      Color(0xFFFF9800), // pasupu orange
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 18,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                padding: const EdgeInsets.only(
                  left: 24,
                  right: 24,
                  bottom: 10, // pushes text and icons just above bottom line
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment:
                      CrossAxisAlignment.end, // icons + text at bottom
                  children: [
                    // Left: Menu button and greeting
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: _toggleDrawer,
                          icon: Icon(
                            _isDrawerOpen
                                ? Icons.menu_open_rounded
                                : Icons.menu_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good ${_getGreeting()},',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Right: Notification and Profile
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Stack(
                          children: [
                            IconButton(
                              onPressed: _showNotificationPermissionSnackBar,
                              icon: const Icon(
                                Icons.notifications_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: _notificationsEnabled
                                      ? const Color(0xFF4CAF50)
                                      : const Color(0xFFFFC107),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _notificationsEnabled
                                      ? Icons.check
                                      : Icons.notifications_active_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfilePage(
                                  authService: widget.authService,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.person_rounded,
                                color: Color(0xFFC21807),
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Main Content Area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildPageContent(_selectedIndex),
                ),
              ),
            ],
          ),

          // Side Navigation Drawer under top bar
          Positioned(
            left: 0,
            top: 100,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _drawerAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(-280 * (1 - _drawerAnimation.value), 0),
                  child: Container(
                    width: 280,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDD0), // CREAM background
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFFC21807).withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: child,
                  ),
                );
              },
              child: _buildSideDrawer(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomFooter(context),
    );
  }

  Widget _buildSideDrawer() {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top menu items in a scrollable area
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(
                    icon: Icons.home_rounded,
                    title: 'Home',
                    index: 0,
                    order: 0,
                  ),
                  _buildDrawerItem(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    index: 1,
                    order: 1,
                  ),
                  _buildDrawerItem(
                    icon: Icons.book_rounded,
                    title: 'My Entries',
                    index: 2,
                    order: 2,
                  ),
                  _buildDrawerItem(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    index: 3,
                    order: 3,
                  ),
                  // Services menu item (new)
                  _buildDrawerItem(
                    icon: Icons.build_circle_rounded,
                    title: 'Services',
                    index: null,
                    order: 4,
                  ),
                  // 🎮 Games instead of Wishlist
                  _buildDrawerItem(
                    icon: Icons.sports_esports_rounded,
                    title: 'Games',
                    index: null,
                    order: 5,
                  ),
                  _buildDrawerItem(
                    icon: Icons.share_rounded,
                    title: 'Share App',
                    index: null,
                    order: 6,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Divider(
              color: const Color(0xFFC21807).withOpacity(0.2),
              thickness: 1,
            ),
            const SizedBox(height: 8),

            // Logout at bottom like footer
            _buildDrawerItem(
              icon: Icons.logout_rounded,
              title: 'Logout',
              isLogout: true,
              order: 7,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    int? index,
    bool isLogout = false,
    required int order, // used to vary slide distance
  }) {
    bool isSelected = index == _selectedIndex;

    return AnimatedBuilder(
      animation: _drawerAnimation,
      builder: (context, child) {
        final slideAmount =
            (1 - _drawerAnimation.value) * 40 * (order + 1).toDouble();
        final opacity = _drawerAnimation.value.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(-slideAmount, 0),
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          onTap: () {
            if (isLogout) {
              _logout();
            } else if (title == 'Profile') {
              if (_isDrawerOpen) _toggleDrawer();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProfilePage(authService: widget.authService),
                ),
              );
            } else if (title == 'My Entries') {
              if (_isDrawerOpen) _toggleDrawer();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EntitiesPage(), // <-- no const
                ),
              );
            } else if (title == 'Settings') {
              if (_isDrawerOpen) _toggleDrawer();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsPage(),
                ),
              );
            } else if (title == 'Games') {
              // ✅ Open GamesPage when clicking Games
              if (_isDrawerOpen) _toggleDrawer();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GamesPage(),
                ),
              );
            } else if (title == 'Share App') {
              if (_isDrawerOpen) _toggleDrawer();
              Share.share(
                'Check out the FLH Kumkum & Pasupu savings app – save daily, win prizes and shop smart! 💰',
                subject: 'Try FLH Kumkum & Pasupu app',
              );
            } else if (title == 'Services') {
              // Open Services page with animated page transition
              if (_isDrawerOpen) _toggleDrawer();
              Navigator.of(context).push(_createRouteToServices());
            } else if (index != null) {
              _onItemTapped(index);
            }
          },
          leading: Icon(
            icon,
            color: const Color(0xFFC21807),
            size: 24,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: const Color(0xFFC21807),
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          trailing: isSelected
              ? const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFC21807))
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Route _createRouteToServices() {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const ServicesPage(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween =
            Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  // ---------------- PAGE CONTENT ----------------

  Widget _buildPageContent(int index) {
    if (index == 0) {
      return _buildHomeContent();
    } else {
      return _buildSimpleSectionContent(index);
    }
  }

  // --- Hero carousel: 3 text banners + 1 video banner ---
  Widget _buildHeroCarousel() {
    return SizedBox(
      height: _heroHeight,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: PageView(
              controller: _bannerPageController,
              onPageChanged: (index) {
                setState(() {
                  _currentBannerIndex = index;
                });
              },
              children: [
                _buildTextBannerCard(
                  title: 'Save Daily, Grow Monthly',
                  subtitle:
                      'Small daily savings turn into big festive shopping power.',
                  icon: Icons.savings_rounded,
                  colors: const [Color(0xFFFFC107), Color(0xFFFF9800)],
                ),
                _buildTextBannerCard(
                  title: 'Festival Bonus Savings',
                  subtitle:
                      'Extra rewards for every on-time scheme payment.',
                  icon: Icons.currency_rupee_rounded,
                  colors: const [Color(0xFFC21807), Color(0xFFFFC107)],
                ),
                _buildTextBannerCard(
                  title: 'Gold & Gifts Rewards',
                  subtitle:
                      'Win gold coins, appliances and surprise hampers.',
                  icon: Icons.card_giftcard_rounded,
                  colors: const [Color(0xFF8B0000), Color(0xFFFF9800)],
                ),
                _buildVideoBannerCard(),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              final bool isActive = i == _currentBannerIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 16 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color:
                      isActive ? Colors.white : Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTextBannerCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoBannerCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFC21807),
            Color(0xFFFF9800),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC21807).withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: _isVideoInitialized && !_videoController.value.hasError
          ? Row(
              children: [
                // Left sound control (icon always, slider only when adjusting)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        _currentVolume == 0
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          if (_currentVolume > 0) {
                            _currentVolume = 0;
                          } else {
                            _currentVolume = 0.5;
                          }
                          _videoController.setVolume(_currentVolume);
                        });
                        _showVolumeControls();
                      },
                    ),
                    if (_showVolumeSlider)
                      SizedBox(
                        height: 100,
                        child: RotatedBox(
                          quarterTurns: -1,
                          child: Slider(
                            value: _currentVolume,
                            min: 0,
                            max: 1,
                            divisions: 10,
                            onChanged: (value) {
                              setState(() {
                                _currentVolume = value;
                                _videoController.setVolume(value);
                              });
                              _showVolumeControls();
                            },
                            activeColor: Colors.white,
                            inactiveColor: Colors.white38,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
                // Video
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Semantics(
                      label: 'Money savings video player',
                      child: AspectRatio(
                        aspectRatio: _videoController.value.aspectRatio,
                        child: VideoPlayer(_videoController),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: Text(
                'Video not available',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }

  // --------- "More About Our Offers" – text row only, highlight selected text ---------
  Widget _buildOfferOptionsRow(
    List<String> offerTitles,
  ) {
    return Row(
      children: List.generate(offerTitles.length, (index) {
        final bool isSelected = index == _selectedOfferIndex;
        return Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedOfferIndex = index;
              });
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Center(
                child: Text(
                  offerTitles[index],
                  textAlign: TextAlign.center,
                  softWrap: false, // keep in single line
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFFC21807)
                        : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHomeContent() {
    final List<String> offerTitles = [
      'Lucky Draws',
      'Cashbacks',
      'Schemes',
      'Products',
    ];

    final List<String> offerDescriptions = [
      'Participate in seasonal lucky draws every month. The more you save in schemes, the more chances you get to win gold coins, home appliances and surprise hampers.',
      'Enjoy cashback on on-time payments and bonus rewards during special festivals like Pongal, Holi and Christmas. Cashback is added directly to your scheme wallet.',
      'Choose daily, weekly or monthly schemes that suit your budget. Track your progress easily and use the collected amount to buy jewellery, appliances or gifts.',
      'Redeem your scheme balance on a wide range of trusted products. From kitchen essentials to festive gifts, shop smartly with the money you have already saved.',
    ];

    final List<IconData> offerIcons = [
      Icons.card_giftcard_rounded,
      Icons.savings_rounded,
      Icons.event_note_rounded,
      Icons.shopping_bag_rounded,
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Hero carousel: banners + video ---
          _buildHeroCarousel(),

          const SizedBox(height: 8),

          // Watch button outside the hero banners, smaller
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              button: true,
              selected: _videoController.value.isPlaying,
              label: _videoController.value.isPlaying
                  ? 'Pause video'
                  : 'Watch video',
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    if (_videoController.value.isPlaying) {
                      _videoController.pause();
                    } else {
                      _videoController.play();
                      // Auto pause after ~3 seconds
                      Future.delayed(const Duration(seconds: 3), () {
                        if (!mounted) return;
                        if (_videoController.value.isPlaying) {
                          setState(() {
                            _videoController.pause();
                          });
                        }
                      });
                    }
                  });
                },
                icon: Icon(
                  _videoController.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 16,
                ),
                label: Text(
                  _videoController.value.isPlaying ? 'Pause' : 'Watch',
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Quick Options',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8B0000),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildOptionCard(
                  title: 'Lucky Draws',
                  icon: Icons.card_giftcard_rounded,
                  color: const Color(0xFFC21807),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LuckyDrawsPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOptionCard(
                  title: 'Cashbacks',
                  icon: Icons.savings_rounded,
                  color: const Color(0xFFFF9800),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CashbackPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOptionCard(
                  title: 'Schemes',
                  icon: Icons.event_note_rounded,
                  color: const Color(0xFF8B0000),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SchemesPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOptionCard(
                  title: 'Products',
                  icon: Icons.shopping_bag_rounded,
                  color: const Color(0xFFFFC107),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductsPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          const Text(
            'More About Our Offers',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8B0000),
            ),
          ),
          const SizedBox(height: 16),

          // text row only, highlight selected text (no wrapping)
          _buildOfferOptionsRow(offerTitles),

          const SizedBox(height: 16),

          _buildDetailCard(
            title: offerTitles[_selectedOfferIndex],
            text: offerDescriptions[_selectedOfferIndex],
            icon: offerIcons[_selectedOfferIndex],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 28,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String text,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFC21807).withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFC21807).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: const Color(0xFFC21807),
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8B0000),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleSectionContent(int index) {
    final titles = ['Home', 'Profile', 'My Entries', 'Settings'];
    final icons = [
      Icons.home_rounded,
      Icons.person_rounded,
      Icons.book_rounded,
      Icons.settings_rounded,
    ];
    final descriptions = [
      'Home dashboard.',
      'View and edit your profile details.',
      'See all your saved entries and memories.',
      'Manage app preferences and notifications.',
    ];

    return Center(
      child: Card(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFFC21807).withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFC21807).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icons[index],
                  color: const Color(0xFFC21807),
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                titles[index],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B0000),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                descriptions[index],
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Content for this section can be added later.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ServicesPage: shows MPL and AMC and navigates to respective pages.
/// Kept inside this file as a const StatelessWidget for convenience.
class ServicesPage extends StatelessWidget {
  const ServicesPage({Key? key}) : super(key: key);

  Route _createSlideRouteTo(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween =
            Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDD0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        title: const Text('Services'),
        elevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(12),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'Choose a service plan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () {
                // Navigate to the converted MPL page (MPLPlansPage)
                Navigator.of(context).push(_createSlideRouteTo(const MPLPlansPage()));
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFC107), Color(0xFFFF9800)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 36, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'MPL — Monthly Product Life',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Monthly subscription support for eligible products.',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () {
                Navigator.of(context).push(_createSlideRouteTo(AMCPage()));
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC21807), Color(0xFFFF9800)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.assignment_rounded, size: 36, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'AMC — Annual Maintenance Contract',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Yearly maintenance plan with up to 3 free visits per year.',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
