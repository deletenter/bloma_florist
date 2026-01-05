class Products {
  final String productid;
  final String image;
  final String name;
  final double price;
  final String description;
  bool isFavorite;

  Products({
    required this.productid,
    required this.image,
    required this.name,
    required this.price,
    required this.description,
    this.isFavorite = false,
  });
}
