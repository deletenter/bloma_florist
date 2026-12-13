import 'package:bloma_florist/customer/home/product/product.dart';
import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/product/product_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';

class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool isFav = false;

  void toggleFavourite() {
    setState(() {
      isFav = !isFav;
    });
  }

  void productDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetails(product: widget.product),
      ),
    );
  }

  Widget _buildProductImage(String value) {
    final v = value.trim();

    // 1) Base64 data URI: data:image/jpeg;base64,xxxx
    if (v.startsWith('data:image')) {
      try {
        final base64Str = v.split(',').last;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imageFallback(),
        );
      } catch (_) {
        return _imageFallback();
      }
    }

    // 2) Network URL
    if (v.startsWith('http://') || v.startsWith('https://')) {
      return Image.network(
        v,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        },
        errorBuilder: (_, __, ___) => _imageFallback(),
      );
    }

    // 3) Asset path
    return Image.asset(
      v,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _imageFallback(),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        size: 36,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // SIMULATED CR-01: Renders validated product name and price from Product model
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        onTap: productDetails,
        child: Container(
          width: MediaQuery.of(context).size.width / 2,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: Colors.grey, width: 1),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: toggleFavourite,
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border_outlined,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 130,
                width: 130,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildProductImage(widget.product.imageUrl),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.product.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'RM ${widget.product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
