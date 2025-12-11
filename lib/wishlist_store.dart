// lib/wishlist_store.dart

class WishlistItem {
  final String name;
  final String price;
  final String description;
  final String emoji;

  WishlistItem({
    required this.name,
    required this.price,
    this.description = '',
    this.emoji = '',
  });

  /// Allow using item['name'] style like a Map
  dynamic operator [](String key) {
    switch (key) {
      case 'name':
        return name;
      case 'price':
        return price;
      case 'description':
        return description;
      case 'emoji':
        return emoji;
      default:
        return null;
    }
  }
}

class WishlistStore {
  WishlistStore._();

  /// Singleton instance
  static final WishlistStore instance = WishlistStore._();

  final List<WishlistItem> _items = [];

  /// Read-only list for UI
  List<WishlistItem> get items => List.unmodifiable(_items);

  /// Check if product already in wishlist (based on name)
  bool isInWishlist(String name) {
    return _items.any((item) => item.name == name);
  }

  /// Add a product to wishlist
  /// description & emoji are optional so that old calls still work.
  void addItem({
    required String name,
    required String price,
    String description = '',
    String emoji = '',
  }) {
    // avoid duplicates
    if (isInWishlist(name)) return;

    _items.add(
      WishlistItem(
        name: name,
        price: price,
        description: description,
        emoji: emoji,
      ),
    );
  }

  /// Remove a product by name
  void removeItem(String name) {
    _items.removeWhere((item) => item.name == name);
  }

  /// Clear all items
  void clear() {
    _items.clear();
  }
}
