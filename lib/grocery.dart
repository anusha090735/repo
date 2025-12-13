import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: GroceryPage(),
  ));
}
class Product {
  final String id;
  String name;
  String description;
  double price;
  double mrp;
  String category;
  String kitSize; 
  String unit;
  double quantity;
  bool isVegetarian;
  bool isAvailable;
  double rating; 
  String? imageUrl;
  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.mrp,
    required this.category,
    this.kitSize = 'none',
    required this.unit,
    required this.quantity,
    this.isVegetarian = true,
    this.isAvailable = true,
    this.rating = 4.0,
    this.imageUrl,
  });
  double get discountPercentage {
    if (mrp <= 0) return 0.0;
    return ((mrp - price) / mrp) * 100;
  }
  bool get isInKit => kitSize != 'none';
}

/// Add-on model (kept for compatibility)
class AddOn {
  final String id;
  final String name;
  final String description;
  final double price;
  final String unit;
  final double quantity;

  AddOn({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.unit,
    required this.quantity,
  });
}

/// Cart item
class CartItem {
  final Product product;
  int quantity;
  final List<AddOn>? addOns;
  final double? customKitPrice;

  CartItem({
    required this.product,
    required this.quantity,
    this.addOns,
    this.customKitPrice,
  });

  double get totalPrice {
    if (customKitPrice != null) return customKitPrice! * quantity;
    double total = product.price * quantity;
    if (addOns != null) {
      for (var a in addOns!) total += a.price * quantity;
    }
    return total;
  }
}

/// GroceryPage
class GroceryPage extends StatefulWidget {
  const GroceryPage({Key? key}) : super(key: key);

  @override
  State<GroceryPage> createState() => _GroceryPageState();
}
enum KitFilter { all, small, medium, large }
enum SortOption { none, priceLowToHigh, priceHighToLow, nameAZ, nameZA }
class _GroceryPageState extends State<GroceryPage> {
  // Theme
  static const Color kumkumRed = Color(0xFFC21807);
  static const Color cream = Color(0xFFFFFDD0);
  static const Color lightGreen = Color(0xFF4CAF50);
  static const Color accentOrange = Color(0xFFFF9800);

  KitFilter _activeFilter = KitFilter.all;

  // cart
  List<CartItem> _cartItems = [];

  // kit customizations
  final Map<String, List<String>> _kitCustomizations = {};

  // image picker
  final ImagePicker _picker = ImagePicker();
  File? _customizationImage;

  Product? _selectedProduct;

  // Sample products (trimmed but representative)
  final List<Product> _products = [
    // Small kit
    Product(
      id: 's1',
      name: 'Basmati Rice',
      description: 'Premium quality long grain rice',
      price: 300.0,
      mrp: 350.0,
      category: 'staples',
      kitSize: 'S',
      unit: 'kg',
      quantity: 5.0,
      rating: 4.5,
    ),
    Product(
      id: 's2',
      name: 'Sunflower Oil',
      description: 'Refined sunflower cooking oil',
      price: 140.0,
      mrp: 160.0,
      category: 'staples',
      kitSize: 'S',
      unit: 'L',
      quantity: 1.0,
      rating: 4.2,
    ),
    Product(
      id: 's3',
      name: 'Toor Dal',
      description: 'Protein-rich split pigeon peas',
      price: 120.0,
      mrp: 140.0,
      category: 'staples',
      kitSize: 'S',
      unit: 'kg',
      quantity: 0.5,
      rating: 4.4,
    ),

    // Medium kit
    Product(
      id: 'm1',
      name: 'Basmati Rice (10kg)',
      description: 'Family pack long grain rice',
      price: 550.0,
      mrp: 650.0,
      category: 'staples',
      kitSize: 'M',
      unit: 'kg',
      quantity: 10.0,
      rating: 4.5,
    ),
    Product(
      id: 'm2',
      name: 'Sunflower Oil (2L)',
      description: 'Refined sunflower cooking oil',
      price: 270.0,
      mrp: 320.0,
      category: 'staples',
      kitSize: 'M',
      unit: 'L',
      quantity: 2.0,
      rating: 4.2,
    ),

    // Large kit
    Product(
      id: 'l1',
      name: 'Basmati Rice (15kg)',
      description: 'Bulk premium basmati rice',
      price: 750.0,
      mrp: 900.0,
      category: 'staples',
      kitSize: 'L',
      unit: 'kg',
      quantity: 15.0,
      rating: 4.5,
    ),

    // Individual
    Product(
      id: 'i1',
      name: 'Fresh Milk',
      description: 'Pasteurized toned milk',
      price: 28.0,
      mrp: 30.0,
      category: 'dairy',
      kitSize: 'none',
      unit: 'L',
      quantity: 1.0,
      rating: 4.0,
    ),
    Product(
      id: 'i2',
      name: 'Paneer',
      description: 'Fresh homemade cottage cheese',
      price: 200.0,
      mrp: 240.0,
      category: 'dairy',
      kitSize: 'none',
      unit: 'kg',
      quantity: 0.5,
      rating: 4.4,
    ),
    Product(
      id: 'i3',
      name: 'Bread',
      description: 'Fresh whole wheat bread',
      price: 35.0,
      mrp: 40.0,
      category: 'bakery',
      kitSize: 'none',
      unit: 'pack',
      quantity: 1.0,
      rating: 4.2,
    ),
  ];

  // Add-ons (kept)
  final List<AddOn> _addOns = [
    AddOn(id: 'ao1', name: 'Extra Rice', description: 'Additional rice 2kg', price: 150.0, unit: 'kg', quantity: 2.0),
    AddOn(id: 'ao2', name: 'Extra Oil', description: 'Additional 1L oil', price: 120.0, unit: 'L', quantity: 1.0),
    AddOn(id: 'ao3', name: 'Cleaning Kit', description: 'Detergent & soap pack', price: 200.0, unit: 'kit', quantity: 1.0),
  ];

  // Kits
  final Map<String, Map<String, dynamic>> _kits = {
    'S': {'name': 'Small Kit', 'description': 'For 2-3 members', 'basePrice': 499.0, 'serves': '2-3'},
    'M': {'name': 'Medium Kit', 'description': 'For 4-5 members', 'basePrice': 899.0, 'serves': '4-5'},
    'L': {'name': 'Large Kit', 'description': 'For 6+ members', 'basePrice': 1299.0, 'serves': '6+'},
  };

  

  List<Product> _getKitItems(String kitSize) {
    return _products.where((p) => p.kitSize == kitSize).toList();
  }

  double _calculateKitTotal(String kitSize, List<String> selectedAddOns) {
    double total = _kits[kitSize]!['basePrice'] as double;
    for (var id in selectedAddOns) {
      final a = _addOns.firstWhere((x) => x.id == id, orElse: () => _addOns.first);
      total += a.price;
    }
    return total;
  }

  List<AddOn> _getAddOnsFromIds(List<String> ids) {
    return ids.map((id) => _addOns.firstWhere((a) => a.id == id, orElse: () => _addOns.first)).toList();
  }

  int get _cartCount {
    int sum = 0;
    for (var it in _cartItems) sum += it.quantity;
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: kumkumRed,
        title: const Text('Grocery Store'),
        elevation: 6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          PopupMenuButton<KitFilter>(
            tooltip: 'Filter kits',
            onSelected: (sel) => setState(() => _activeFilter = sel),
            itemBuilder: (ctx) => <PopupMenuEntry<KitFilter>>[
              PopupMenuItem(
                value: KitFilter.all,
                child: Row(
                  children: [
                    if (_activeFilter == KitFilter.all) const Icon(Icons.check, size: 18) else const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('All Products')
                  ],
                ),
              ),
              PopupMenuItem(
                value: KitFilter.small,
                child: Row(
                  children: [
                    if (_activeFilter == KitFilter.small) const Icon(Icons.check, size: 18) else const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Small Kit (S)')
                  ],
                ),
              ),
              PopupMenuItem(
                value: KitFilter.medium,
                child: Row(
                  children: [
                    if (_activeFilter == KitFilter.medium) const Icon(Icons.check, size: 18) else const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Medium Kit (M)')
                  ],
                ),
              ),
              PopupMenuItem(
                value: KitFilter.large,
                child: Row(
                  children: [
                    if (_activeFilter == KitFilter.large) const Icon(Icons.check, size: 18) else const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Large Kit (L)')
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.filter_list_rounded),
          ),
        ],
      ),
      body: _selectedProduct != null
    ? _buildProductDetails(_selectedProduct!)
    : _buildBodyWithControls(),

      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }


  Widget _buildKitSummary(String kitSize) {
    final kitInfo = _kits[kitSize]!;
    final kitItems = _getKitItems(kitSize);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kumkumRed.withOpacity(0.08), kumkumRed.withOpacity(0.03)]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: kumkumRed, borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(kitSize, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(kitInfo['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kumkumRed)),
              Text('${kitInfo['description']} • Serves: ${kitInfo['serves']}', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _openKitCustomization(kitSize),
              style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 12)),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Customize Kit'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _addKitToCart(kitSize),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: kumkumRed), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 12)),
              icon: const Icon(Icons.add_shopping_cart_rounded, color: kumkumRed),
              label: Text('Add Kit ₹${(kitInfo['basePrice'] as double).toStringAsFixed(0)}', style: const TextStyle(color: kumkumRed, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text('Includes ${kitItems.length} essential items • Price includes delivery', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
      ]),
    );
  }

  Widget _buildProductGrid(List<Product> products) {
    if (products.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('No products found', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          TextButton(onPressed: () => setState(() => _activeFilter = KitFilter.all), child: const Text('View All Products')),
        ]),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: LayoutBuilder(builder: (context, constraints) {
        int crossAxis = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 600 ? 3 : 2);
        double childAspect = (constraints.maxWidth / crossAxis) / 300;
        childAspect = childAspect.clamp(0.7, 1.0);

        return GridView.builder(
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxis, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: childAspect),
          itemBuilder: (context, index) {
            final product = products[index];
            return _buildProductCard(product);
          },
        );
      }),
    );
  }

  Widget _buildProductCard(Product product) {
    final inCartQty = _cartItems.firstWhere((it) => it.product.id == product.id, orElse: () => CartItem(product: product, quantity: 0)).quantity;

    return InkWell(
  borderRadius: BorderRadius.circular(16),
  onTap: () => setState(() => _selectedProduct = product),
  child: Card(

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        shadowColor: Colors.black26,
        color: Colors.white,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Image area (bigger)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? (product.imageUrl!.startsWith('http')
                          ? Image.network(product.imageUrl!, height: 170, width: 170, fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(Icons.image_not_supported_rounded, size: 80, color: Colors.grey.shade400))
                          : Image.file(File(product.imageUrl!), height: 170, width: 170, fit: BoxFit.cover))
                      : Icon(_getCategoryIcon(product.category), size: 150, color: kumkumRed),
                ),
              ),
            ),
          ),

          // Name & description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
  product.name,
  style: const TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 14, // 👈 smaller
  ),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
),

              const SizedBox(height: 4),
              
              if (inCartQty > 0) Text('In cart: $inCartQty', style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
            ]),
          ),

          // Price row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
             Text(
  '₹${product.price.toStringAsFixed(0)}',
  style: const TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
    color: kumkumRed,
  ),
),


              const Spacer(),
              Text('${product.quantity} ${product.unit}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ]),
          ),

          const SizedBox(height: 8),

          // Action row (updated)
Padding(
  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
  child: Row(
    children: [
      // ADD TO CART — icon only, smaller
      SizedBox(
        width: 44,
        height: 44,
        child: ElevatedButton(
          onPressed: () => _addToCart(product),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            elevation: 0,
            side: BorderSide(color: kumkumRed.withOpacity(0.2)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.zero,
          ),
          child: Icon(
            Icons.add_shopping_cart_rounded,
            color: kumkumRed,
            size: 22,
          ),
        ),
      ),

      const SizedBox(width: 8),

      // BUY NOW — text button
      Expanded(
        child: SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: () => _buyNow(product),
            style: ElevatedButton.styleFrom(
              backgroundColor: kumkumRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
  'BUY NOW',
  style: TextStyle(
    fontSize: 12, // 👈 smaller
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  ),
),

          ),
        ),
      ),
    ],
  ),
),

        ]),
      ),
    );
  }

  // ---------------- PRODUCT DETAILS ----------------
  Widget _buildProductDetails(Product product) {
    final isInCart = _cartItems.any((item) => item.product.id == product.id);
    final cartItem = isInCart ? _cartItems.firstWhere((item) => item.product.id == product.id) : null;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with back + actions
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kumkumRed.withOpacity(0.06)),
              child: Row(
                children: [
                  IconButton(onPressed: () => setState(() => _selectedProduct = null), icon: const Icon(Icons.arrow_back_rounded)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  IconButton(onPressed: () => _promptSetImageUrl(product), icon: const Icon(Icons.link_rounded)),
                  IconButton(onPressed: () => _pickAndSetLocalImage(product), icon: const Icon(Icons.camera_alt_rounded)),
                ],
              ),
            ),

            // Big image
            Container(
              height: 260,
              color: kumkumRed.withOpacity(0.04),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? (product.imageUrl!.startsWith('http')
                          ? Image.network(product.imageUrl!, fit: BoxFit.cover, width: double.infinity, height: 260, errorBuilder: (c, e, s) => Icon(Icons.image_not_supported_rounded, size: 80, color: Colors.grey.shade400))
                          : Image.file(File(product.imageUrl!), fit: BoxFit.cover, width: double.infinity, height: 260))
                      : Icon(_getCategoryIcon(product.category), size: 100, color: kumkumRed),
                ),
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [Text(product.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(width: 6), Icon(Icons.star_rounded, size: 16, color: accentOrange)]),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(product.description, style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.4)),
                const SizedBox(height: 16),

                // Quantity box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [Icon(Icons.scale_rounded, color: kumkumRed), const SizedBox(width: 12), Text('Quantity: ${product.quantity} ${product.unit}', style: const TextStyle(fontSize: 16))]),
                ),
                const SizedBox(height: 16),

                // Price box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(children: [
                    if (product.mrp > product.price)
                      Row(children: [
                        Text('MRP: ₹${product.mrp.toStringAsFixed(0)}', style: TextStyle(fontSize: 16, color: Colors.grey.shade600, decoration: TextDecoration.lineThrough)),
                        const SizedBox(width: 12),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: lightGreen.withOpacity(0.18), borderRadius: BorderRadius.circular(6)), child: Text('Save ${product.discountPercentage.toStringAsFixed(0)}%', style: TextStyle(color: lightGreen, fontWeight: FontWeight.bold, fontSize: 12))),
                      ]),
                    const SizedBox(height: 8),
                    Text('₹${product.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kumkumRed)),
                    if (product.mrp > product.price) Text('You save: ₹${(product.mrp - product.price).toStringAsFixed(0)}', style: TextStyle(fontSize: 14, color: lightGreen)),
                  ]),
                ),
                const SizedBox(height: 20),

                // Actions
                Row(children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _addToCart(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        side: BorderSide(color: kumkumRed.withOpacity(0.12)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_shopping_cart_rounded, color: kumkumRed),
                        const SizedBox(width: 8),
                        Text('Add to cart', style: TextStyle(color: kumkumRed, fontWeight: FontWeight.bold)),
                        if (cartItem != null) ...[const SizedBox(width: 8), Text('(${cartItem!.quantity})', style: TextStyle(color: Colors.grey.shade700))],
                      ]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _buyNow(product),
                      style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: EdgeInsets.zero),
                      child: const Icon(Icons.flash_on, color: Colors.white),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  // --------------- KIT CUSTOMIZATION ----------------
  void _openKitCustomization(String kitSize) {
    final kitInfo = _kits[kitSize]!;
    final kitItems = _getKitItems(kitSize);
    final selectedAddOns = _kitCustomizations[kitSize] ?? [];
    int quantity = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          double getTotal() {
            final base = _kits[kitSize]!['basePrice'] as double;
            double addOnTotal = 0.0;
            for (var id in selectedAddOns) {
              final a = _addOns.firstWhere((x) => x.id == id, orElse: () => _addOns.first);
              addOnTotal += a.price;
            }
            return (base + addOnTotal) * quantity;
          }

          Future<void> pickImage() async {
            try {
              final file = await _picker.pickImage(source: ImageSource.gallery);
              if (file != null) {
                setModalState(() => _customizationImage = File(file.path));
              }
            } catch (e) {
              _showSnackBar('Failed to pick image: $e');
            }
          }

          Widget _smallCard(Product product) {
            final inCartQty = _cartItems.firstWhere((it) => it.product.id == product.id, orElse: () => CartItem(product: product, quantity: 0)).quantity;
            return SizedBox(
              width: 150,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: product.imageUrl!.startsWith('http')
                            ? Image.network(product.imageUrl!, height: 60, width: 60, fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(Icons.image_not_supported_rounded, size: 60, color: Colors.grey.shade400))
                            : Image.file(File(product.imageUrl!), height: 60, width: 60, fit: BoxFit.cover),
                      )
                    else
                      Icon(_getCategoryIcon(product.category), size: 44, color: kumkumRed),
                    const SizedBox(height: 6),
                    Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('₹${product.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: kumkumRed)),
                    const SizedBox(height: 6),
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() => _addToCart(product));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                      child: const Text('ADD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                    if (inCartQty > 0) Text('In cart: $inCartQty', style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                  ]),
                ),
              ),
            );
          }

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.92,
              child: Column(children: [
                // header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [kumkumRed.withOpacity(0.12), kumkumRed.withOpacity(0.06)])),
                  child: Row(children: [
                    Container(width: 50, height: 50, decoration: BoxDecoration(color: kumkumRed, borderRadius: BorderRadius.circular(12)), child: Center(child: Text(kitSize, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)))),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(kitInfo['name'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kumkumRed)), Text(kitInfo['description'], style: const TextStyle(fontSize: 14, color: Colors.grey))])),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
                  ]),
                ),

                // content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Included Items:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...kitItems.map((item) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(_getCategoryIcon(item.category), color: kumkumRed), title: Text(item.name), subtitle: Text('${item.quantity} ${item.unit}'), trailing: Text('₹${item.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: kumkumRed)))).toList(),

                      const SizedBox(height: 12),
                      const Divider(),

                      // quantity
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Quantity:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Row(children: [
                          IconButton(onPressed: () => setModalState(() => quantity = quantity > 1 ? quantity - 1 : 1), icon: Icon(Icons.remove_circle_outline, color: kumkumRed)),
                          Container(width: 40, alignment: Alignment.center, child: Text('$quantity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kumkumRed))),
                          IconButton(onPressed: () => setModalState(() => quantity++), icon: Icon(Icons.add_circle_outline, color: kumkumRed)),
                        ]),
                      ]),

                      const SizedBox(height: 12),
                      const Text('Special Instructions (Optional):', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: ElevatedButton.icon(onPressed: pickImage, icon: const Icon(Icons.camera_alt_rounded), label: const Text('Upload Image'), style: ElevatedButton.styleFrom(backgroundColor: kumkumRed)),
                        ),
                        if (_customizationImage != null) Padding(padding: const EdgeInsets.only(left: 12), child: SizedBox(width: 80, height: 80, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(_customizationImage!, fit: BoxFit.cover)))),
                      ]),

                      const SizedBox(height: 24),

                      // price summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: kumkumRed.withOpacity(0.12))),
                        child: Column(children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Kit Price:', style: TextStyle(color: Colors.grey.shade600)), Text('₹${(kitInfo['basePrice'] as double).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold))]),
                          const SizedBox(height: 8),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Quantity:', style: TextStyle(color: Colors.grey.shade600)), Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold))]),
                          const Divider(height: 20),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Amount:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text('₹${getTotalLocal(kitSize, selectedAddOns, quantity).toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kumkumRed))]),
                        ]),
                      ),

                      const SizedBox(height: 24),
                      const Text('Add other items to kit:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),

                      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: _products.map((p) => Padding(padding: const EdgeInsets.only(right: 8), child: _smallCard(p))).toList())),

                      const SizedBox(height: 24),

                      Row(children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final total = getTotalLocal(kitSize, selectedAddOns, quantity);
                              _addCustomizedKitToCart(kitSize, quantity, selectedAddOns, total);
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            child: const Text('ADD TO CART', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              final total = getTotalLocal(kitSize, selectedAddOns, quantity);
                              _addCustomizedKitToCart(kitSize, quantity, selectedAddOns, total);
                              Navigator.of(context).pop();
                              _buyNowKit(kitSize, quantity, selectedAddOns);
                            },
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: kumkumRed), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            child: Text('BUY NOW', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kumkumRed)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
              ]),
            ),
          );
        });
      },
    );
  }

  double getTotalLocal(String kitSize, List<String> selectedAddOns, int quantity) {
    double base = _kits[kitSize]!['basePrice'] as double;
    double addOnTotal = 0.0;
    for (var id in selectedAddOns) {
      addOnTotal += _addOns.firstWhere((a) => a.id == id, orElse: () => _addOns.first).price;
    }
    return (base + addOnTotal) * quantity;
  }

  // --------------- CART ----------------
  void _openCart() {
    if (_cartItems.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cart'),
          content: const Text('Your cart is empty. Add some products!'),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Continue Shopping'))],
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          double getCartTotal() {
            double total = 0.0;
            for (var it in _cartItems) total += it.totalPrice;
            return total;
          }

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    const Icon(Icons.shopping_cart_rounded, color: kumkumRed),
                    const SizedBox(width: 12),
                    const Text('My Cart', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('${_cartCount} items', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(width: 12),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
                  ]),
                ),
                const Divider(height: 1),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return _buildCartItem(index, item, setModalState);
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -5))
                  ]),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Subtotal', style: TextStyle(color: Colors.grey.shade600)), Text('₹${getCartTotal().toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold))]),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Delivery', style: TextStyle(color: Colors.grey.shade600)), Text('FREE', style: TextStyle(color: lightGreen))]),
                    const Divider(height: 20),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text('₹${getCartTotal().toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kumkumRed))]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final total = getCartTotal();
                          setState(() => _cartItems.clear());
                          Navigator.of(context).pop();
                          _showSnackBar('Order placed successfully! Total: ₹${total.toStringAsFixed(0)}');
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: const Text('PROCEED TO CHECKOUT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          );
        });
      },
    );
  }

  Widget _buildCartItem(int index, CartItem item, StateSetter setModalState) {
    final product = item.product;
    final itemTotal = item.totalPrice;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 50, height: 50, decoration: BoxDecoration(color: kumkumRed.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(_getCategoryIcon(product.category), color: kumkumRed)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${product.quantity} ${product.unit}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text('₹${itemTotal.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: kumkumRed)),
                if (item.addOns != null && item.addOns!.isNotEmpty) Text('+${item.addOns!.length} add-ons', style: TextStyle(fontSize: 11, color: Colors.green.shade700, fontStyle: FontStyle.italic)),
              ]),
            ),

            Column(children: [
              Container(
                decoration: BoxDecoration(color: kumkumRed.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: kumkumRed.withOpacity(0.12))),
                child: Row(children: [
                  IconButton(
                    onPressed: () {
                      setModalState(() {
                        if (item.quantity > 1) {
                          _updateCartQuantity(index, item.quantity - 1);
                        } else {
                          _removeFromCart(index);
                        }
                      });
                    },
                    icon: Icon(Icons.remove_rounded, size: 18, color: kumkumRed),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, color: kumkumRed))),
                  IconButton(
                    onPressed: () {
                      setModalState(() => _updateCartQuantity(index, item.quantity + 1));
                    },
                    icon: Icon(Icons.add_rounded, size: 18, color: kumkumRed),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              IconButton(
                onPressed: () {
                  _removeFromCart(index);
                  Navigator.of(context).pop();
                  _openCart(); // reopen to refresh
                },
                icon: Icon(Icons.delete_rounded, size: 20, color: Colors.red.shade600),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ]),
          ]),

          if (item.addOns != null && item.addOns!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 62),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Add-ons included:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                ...item.addOns!.map((addOn) => Padding(padding: const EdgeInsets.only(left: 8, top: 2), child: Text('• ${addOn.name} (+₹${addOn.price.toStringAsFixed(0)})', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)))).toList(),
              ]),
            ),
        ]),
      ),
    );
  }

 double _getCartTotal() {
  double total = 0.0;
  for (var item in _cartItems) total += item.totalPrice;
  return total;
}



  // --------------- ACTIONS & HELPERS ----------------
  String _getCurrentKitSize() {
    switch (_activeFilter) {
      case KitFilter.small:
        return 'S';
      case KitFilter.medium:
        return 'M';
      case KitFilter.large:
        return 'L';
      default:
        return '';
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'staples':
        return Icons.shopping_basket_rounded;
      case 'vegetables':
        return Icons.eco_rounded;
      case 'fruits':
        return Icons.local_grocery_store_rounded;
      case 'dairy':
        return Icons.agriculture_rounded;
      case 'bakery':
        return Icons.bakery_dining_rounded;
      case 'poultry':
        return Icons.egg_rounded;
      case 'kit':
        return Icons.shopping_basket_outlined;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  void _addToCart(Product product) {
  setState(() {
    final existingIndex =
        _cartItems.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity++;
    } else {
      _cartItems.add(CartItem(product: product, quantity: 1));
      _showSnackBar('${product.name} added to cart');
    }
  });
}


  void _removeFromCart(int index) {
    if (index >= 0 && index < _cartItems.length) {
      final productName = _cartItems[index].product.name;
      setState(() {
        _cartItems.removeAt(index);
      });
      _showSnackBar('$productName removed from cart');
    }
  }

  void _updateCartQuantity(int index, int newQuantity) {
    if (index >= 0 && index < _cartItems.length) {
      setState(() {
        if (newQuantity <= 0) {
          _cartItems.removeAt(index);
        } else {
          _cartItems[index].quantity = newQuantity;
        }
      });
    }
  }

  void _buyNow(Product product) {
    final isInCart = _cartItems.any((item) => item.product.id == product.id);
    if (!isInCart) {
      _addToCart(product);
    }

    Future.delayed(const Duration(milliseconds: 200), () {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Buy Now - ${product.name}'),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              ListTile(leading: Icon(_getCategoryIcon(product.category), color: kumkumRed), title: Text(product.name), subtitle: Text('${product.quantity} ${product.unit}')),
              const Divider(),
              Text('Price: ₹${product.price.toStringAsFixed(0)}'),
              if (product.mrp > product.price) Text('You save: ₹${(product.mrp - product.price).toStringAsFixed(0)}', style: TextStyle(color: lightGreen)),
              const SizedBox(height: 16),
              const Text('Proceed to checkout?'),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Continue Shopping')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kumkumRed),
                onPressed: () {
                  Navigator.of(context).pop();
                  _showSnackBar('Order placed for ${product.name}!');
                },
                child: const Text('Proceed to Pay'),
              ),
            ],
          );
        },
      );
    });
  }

  void _addKitToCart(String kitSize) {
    final kitPrice = _kits[kitSize]!['basePrice'] as double;

    setState(() {
      final kitProduct = Product(
        id: 'kit_$kitSize',
        name: '${kitSize} Kit',
        description: 'Complete kit for ${kitSize == 'S' ? '2-3' : kitSize == 'M' ? '4-5' : '6+'} members',
        price: kitPrice,
        mrp: kitPrice * 1.2,
        category: 'kit',
        kitSize: kitSize,
        unit: 'kit',
        quantity: 1.0,
        rating: 4.5,
      );

      _cartItems.add(CartItem(product: kitProduct, quantity: 1, customKitPrice: kitPrice));
    });

    final kitInfo = _kits[kitSize]!;
    _showSnackBar('${kitInfo['name']} added to cart');
  }

  void _addCustomizedKitToCart(String kitSize, int quantity, List<String> selectedAddOns, double totalPrice) {
    setState(() {
      final kitInfo = _kits[kitSize]!;
      final kitProduct = Product(
        id: 'kit_custom_${kitSize}_${DateTime.now().millisecondsSinceEpoch}',
        name: '${kitSize} Kit (Customized)',
        description: '${kitInfo['description']} with ${selectedAddOns.length} add-ons',
        price: totalPrice / quantity,
        mrp: (totalPrice / quantity) * 1.2,
        category: 'kit',
        kitSize: kitSize,
        unit: 'kit',
        quantity: 1.0,
        rating: 4.5,
      );

      _cartItems.add(CartItem(product: kitProduct, quantity: quantity, addOns: _getAddOnsFromIds(selectedAddOns), customKitPrice: totalPrice / quantity));
    });

    final kitInfo = _kits[kitSize]!;
    _showSnackBar('Customized ${kitInfo['name']} x$quantity added to cart');
  }

  double _calculateAddOnsTotal(List<String> addOnIds) {
    double total = 0.0;
    for (var id in addOnIds) {
      final addOn = _addOns.firstWhere((a) => a.id == id, orElse: () => _addOns.first);
      total += addOn.price;
    }
    return total;
  }

  void _buyNowKit(String kitSize, int quantity, List<String> selectedAddOns) {
    final kitInfo = _kits[kitSize]!;
    final total = _calculateKitTotal(kitSize, selectedAddOns) * quantity;

    _addCustomizedKitToCart(kitSize, quantity, selectedAddOns, total);

    Future.delayed(const Duration(milliseconds: 200), () {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Buy Now - ${kitInfo['name']}'),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kit: ${kitInfo['name']}'),
              Text('Quantity: $quantity'),
              if (selectedAddOns.isNotEmpty) Text('Add-ons: ${selectedAddOns.length} selected'),
              const SizedBox(height: 8),
              const Divider(),
              Text('Total: ₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kumkumRed)),
              const SizedBox(height: 16),
              const Text('Proceed to checkout?'),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kumkumRed),
                onPressed: () {
                  Navigator.of(context).pop();
                  _showSnackBar('Order placed for ${kitInfo['name']}! Total: ₹${total.toStringAsFixed(0)}');
                },
                child: const Text('Proceed to Pay'),
              ),
            ],
          );
        },
      );
    });
  }

  // IMAGE HELPERS
  void _promptSetImageUrl(Product product) {
    final controller = TextEditingController(text: product.imageUrl ?? '');
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Set image URL'),
          content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'https://example.com/image.jpg'), keyboardType: TextInputType.url),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kumkumRed),
              onPressed: () {
                setState(() => product.imageUrl = controller.text.trim());
                Navigator.of(ctx).pop();
                _showSnackBar('Image URL updated for ${product.name}');
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickAndSetLocalImage(Product product) async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        setState(() => product.imageUrl = file.path);
        _showSnackBar('Local image set for ${product.name}');
      }
    } catch (e) {
      _showSnackBar('Failed to pick image: $e');
    }
  }

  // bottom nav
  Widget _buildBottomNavigationBar() {
    if (_cartItems.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))]),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('$_cartCount items', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text('₹${_getCartTotal().toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kumkumRed)),
              ]),
            ),
            ElevatedButton(
              onPressed: _openCart,
              style: ElevatedButton.styleFrom(backgroundColor: kumkumRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
              child: Row(children: const [Text('VIEW CART', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 18)]),
            ),
          ]),
        ),
      ),
    );
  }

 

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: kumkumRed, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))));
  }

  String _searchQuery = '';
  SortOption _sortOption = SortOption.none;
  bool _showOnlyAvailable = false;
  bool _isRefreshing = false;

 List<Product> get _filteredProducts {
    // Start from base filter (kit filter)
    Iterable<Product> base;
    switch (_activeFilter) {
      case KitFilter.small:
        base = _products.where((p) => p.kitSize == 'S');
        break;
      case KitFilter.medium:
        base = _products.where((p) => p.kitSize == 'M');
        break;
      case KitFilter.large:
        base = _products.where((p) => p.kitSize == 'L');
        break;
      case KitFilter.all:
      default:
        base = _products;
    }

    // Availability filter
    if (_showOnlyAvailable) {
      base = base.where((p) => p.isAvailable);
    }

    // Search filter (case-insensitive on name & description)
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      base = base.where((p) => p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q));
    }

    // Sorting
    final list = base.toList();
    switch (_sortOption) {
      case SortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAZ:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOption.nameZA:
        list.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case SortOption.none:
      default:
        break;
    }

    return list;
  }

  // --- Search bar widget to insert above grid ---
  Widget _buildSearchAndControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          // Search + clear
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('productSearchField'),
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search products, e.g. rice, milk...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchQuery = ''),
                            tooltip: 'Clear search',
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Refresh icon (pull-to-refresh alternative)
              SizedBox(
                width: 48,
                height: 48,
                child: ElevatedButton(
                  onPressed: _onManualRefresh,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(color: kumkumRed.withOpacity(0.08)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: EdgeInsets.zero,
                  ),
                  child: _isRefreshing ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh, color: kumkumRed),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row: sort + availability toggle
          Row(
            children: [
              // Sort dropdown
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: DropdownButton<SortOption>(
                    value: _sortOption,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    onChanged: (s) => setState(() => _sortOption = s ?? SortOption.none),
                    items: const [
                      DropdownMenuItem(value: SortOption.none, child: Text('Sort: Default')),
                      DropdownMenuItem(value: SortOption.priceLowToHigh, child: Text('Price: Low → High')),
                      DropdownMenuItem(value: SortOption.priceHighToLow, child: Text('Price: High → Low')),
                      DropdownMenuItem(value: SortOption.nameAZ, child: Text('Name: A → Z')),
                      DropdownMenuItem(value: SortOption.nameZA, child: Text('Name: Z → A')),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Availability toggle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: Row(children: [
                  Switch(
                    value: _showOnlyAvailable,
                    onChanged: (v) => setState(() => _showOnlyAvailable = v),
                    activeColor: kumkumRed,
                    inactiveThumbColor: Colors.grey.shade300,
                  ),
                  const SizedBox(width: 4),
                  const Text('Available'),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Pull-to-refresh wrapper used around product grid ---
  Widget _buildRefreshableGrid(List<Product> products) {
    return RefreshIndicator(
      color: kumkumRed,
      onRefresh: () async {
        await _onManualRefresh();
      },
      child: _buildProductGrid(products),
    );
  }

  // manual refresh function (fake refresh to show spinner & UX)
  Future<void> _onManualRefresh() async {
    setState(() => _isRefreshing = true);
    // Simulate fetch delay (no network). Replace with real fetch if needed.
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() => _isRefreshing = false);
    _showSnackBar('Products refreshed');
  }

  // Accessibility helper — increase tap target with semantics
  Widget _withA11y({required Widget child, required String label}) {
    return Semantics(button: true, label: label, child: child);
  }

  // Helper: clear all product images (reset to null) — useful during development/testing
  void _clearAllProductImages() {
    setState(() {
      for (var p in _products) p.imageUrl = null;
    });
    _showSnackBar('All product images cleared');
  }

  Widget _buildBodyWithControls() {
    final products = _filteredProducts;
    final kitSize = _getCurrentKitSize();

    // If kit filter selected, keep kit summary first
    if (kitSize.isNotEmpty) {
      return Column(
        children: [
          _buildKitSummary(kitSize),
          const SizedBox(height: 8),
          _buildSearchAndControls(),
          Expanded(child: _buildRefreshableGrid(products)),
        ],
      );
    }

    // default all products
    return Column(
      children: [
        _buildSearchAndControls(),
        Expanded(child: _buildRefreshableGrid(products)),
      ],
    );
  }



}
