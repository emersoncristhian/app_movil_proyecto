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
}
