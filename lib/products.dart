// lib/products.dart
import 'package:flutter/material.dart';
import 'dart:math';


import 'wishlist_store.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({Key? key}) : super(key: key);

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Local wishlist set to show ❤️ on cards
  final Set<String> _wishlistNames = <String>{};

  // Local cart set to show 🛒 count
  final Set<String> _cartNames = <String>{};

  final List<ProductModel> _products = [
    ProductModel(
      name: "24K Gold Coin (1g)",
      price: "₹6,200",
      description:
          "Pure 24K BIS Hallmarked gold coin. Best for gifting and investment.",
      emoji: "🪙",
    ),
    ProductModel(
      name: "Mixer Grinder 750W",
      price: "₹3,499",
      description:
          "High-speed motor mixer grinder with 3 stainless steel jars.",
      emoji: "🔌",
    ),
    ProductModel(
      name: "Pressure Cooker 5L",
      price: "₹2,199",
      description: "Aluminium outer lid cooker suitable for all kitchens.",
      emoji: "🍲",
    ),
    ProductModel(
      name: "Pure Silk Saree",
      price: "₹8,999",
      description: "Traditional silk saree with rich zari border.",
      emoji: "👗",
    ),
    ProductModel(
      name: "Organic Turmeric 1kg",
      price: "₹299",
      description: "Pure organic turmeric directly from farmers.",
      emoji: "🌾",
    ),
    ProductModel(
      name: "Steel Water Bottle",
      price: "₹499",
      description:
          "Double-wall insulated bottle that keeps drinks hot/cold.",
      emoji: "🥤",
    ),
    ProductModel(
      name: "Dinner Set (24 Pcs)",
      price: "₹1,999",
      description: "Elegant stainless steel dinner set for daily use.",
      emoji: "🍽️",
    ),
    ProductModel(
      name: "Smartwatch",
      price: "₹1,499",
      description: "Fitness tracking smartwatch with heart monitor.",
      emoji: "⌚",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    // Load initial wishlist items into local set
    for (final item in WishlistStore.instance.items) {
      final name = item['name'];
      if (name != null) {
        _wishlistNames.add(name);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDetails(ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: Text(
                  product.emoji,
                  style: const TextStyle(fontSize: 60),
                ),
              ),
              const SizedBox(height: 10),

              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF8B0000),
                ),
              ),
              const SizedBox(height: 6),

              Text(
                product.price,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 14),

              Text(
                product.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${product.name} added to cart 🛒"),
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
                  child: const Text("Add to Cart"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleWishlist(ProductModel product) {
    final name = product.name;
    final alreadyIn = _wishlistNames.contains(name);

    setState(() {
      if (alreadyIn) {
        _wishlistNames.remove(name);
        WishlistStore.instance.removeItem(name);
      } else {
        _wishlistNames.add(name);
        WishlistStore.instance.addItem(
          name: product.name,
          price: product.price,
          emoji: product.emoji,
        );
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadyIn
              ? '${product.name} removed from wishlist'
              : '${product.name} added to wishlist ❤️',
        ),
        backgroundColor: const Color(0xFFC21807),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _addToCart(ProductModel product) {
    final name = product.name;
    final alreadyIn = _cartNames.contains(name);

    if (alreadyIn) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} is already in cart 🛒'),
          backgroundColor: const Color(0xFFC21807),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _cartNames.add(name);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart 🛒'),
        backgroundColor: const Color(0xFFC21807),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = const Color(0xFFFFF5DE);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          "Products",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: GridView.builder(
          itemCount: _products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.78,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final product = _products[index];
            final bool isFav = _wishlistNames.contains(product.name);

            // Entry animation: fade + slide upward
            final animation = Tween<double>(begin: 20, end: 0)
                .animate(CurvedAnimation(
              parent: _controller,
              curve: Interval(index * 0.08, 1, curve: Curves.easeOut),
            ));

            return AnimatedBuilder(
              animation: animation,
              builder: (_, child) {
                return Transform.translate(
                  offset: Offset(0, animation.value),
                  child: Opacity(
                    opacity: (1 - (animation.value / 20)).clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: LongPressDraggable<ProductModel>(
                data: product,
                feedback: Material(
                  color: Colors.transparent,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.35,
                    child: _buildProductCard(product, isFav),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _buildProductCard(product, isFav),
                ),
                child: _buildProductCard(product, isFav),
              ),
            );
          },
        ),
      ),

      // Bottom navigation bar with Wishlist & Cart
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildBottomIcon(
              icon: Icons.favorite_rounded,
              label: 'Wishlist',
              count: _wishlistNames.length,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Wishlist items: ${_wishlistNames.isEmpty ? 'No items yet' : _wishlistNames.join(', ')}'),
                    backgroundColor: const Color(0xFFC21807),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),

            // Drag target for Cart
            DragTarget<ProductModel>(
              onWillAccept: (product) => true,
              onAccept: (product) {
                _addToCart(product);
              },
              builder: (context, candidateData, rejectedData) {
                final bool isActive = candidateData.isNotEmpty;
                return _buildBottomIcon(
                  icon: Icons.shopping_cart_rounded,
                  label: isActive ? 'Drop to add' : 'Cart',
                  count: _cartNames.length,
                  highlight: isActive,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Cart items: ${_cartNames.isEmpty ? 'No items yet' : _cartNames.join(', ')}'),
                        backgroundColor: const Color(0xFFC21807),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, bool isFav) {
    return GestureDetector(
      onTap: () => _showDetails(product),
      onDoubleTap: () => _toggleWishlist(product), // ❤️ double tap
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFC21807).withOpacity(0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              spreadRadius: 2,
            )
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.emoji,
                  style: const TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 6),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8B0000),
                  ),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  product.price,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),

            // Heart icon (top-right)
            Positioned(
              top: 0,
              right: 0,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: isFav ? 1.1 : 1.0,
                child: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border,
                  color: isFav ? const Color(0xFFC21807) : Colors.grey,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomIcon({
    required IconData icon,
    required String label,
    required int count,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFFFFE5E0) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: const Color(0xFFC21807).withOpacity(0.25),
          ),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 26,
                  color: const Color(0xFFC21807),
                ),
                if (count > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC21807),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF8B0000),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductModel {
  final String name;
  final String price;
  final String description;
  final String emoji;

  ProductModel({
    required this.name,
    required this.price,
    required this.description,
    required this.emoji,
  });
}
