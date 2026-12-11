class StoreOffer {
  final String storeName;
  final double price;
  final String distance;
  final bool inStock;
  final double rating;

  StoreOffer({
    required this.storeName,
    required this.price,
    required this.distance,
    required this.inStock,
    required this.rating,
  });

  factory StoreOffer.fromMap(Map<String, dynamic> map) {
    return StoreOffer(
      storeName: map['store_name'] as String? ?? 'Tienda',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      distance: map['distance'] as String? ?? '',
      inStock: map['in_stock'] == true || map['in_stock'] == 1,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
    );
  }
}

class SparePart {
  final String id;
  final String name;
  final String category;
  final String compatibility;
  final double bestPrice;
  final int storesCount;
  final List<StoreOffer> offers;

  SparePart({
    required this.id,
    required this.name,
    required this.category,
    required this.compatibility,
    required this.bestPrice,
    required this.storesCount,
    required this.offers,
  });

  factory SparePart.fromMap(Map<String, dynamic> map) {
    final rawOffers = (map['store_offers'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final offers = rawOffers.map(StoreOffer.fromMap).toList()
      ..sort((a, b) => a.price.compareTo(b.price));

    final bestPrice = offers.isNotEmpty ? offers.first.price : 0.0;

    return SparePart(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Repuesto',
      category: map['category'] as String? ?? 'General',
      compatibility: map['compatibility'] as String? ?? 'Universal',
      bestPrice: bestPrice,
      storesCount: offers.length,
      offers: offers,
    );
  }
}
