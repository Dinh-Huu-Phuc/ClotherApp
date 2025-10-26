import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/Core/Common/Utils/colors.dart';
import 'package:e_commerce_app/Core/Provider/favorite_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CuratedItems extends ConsumerWidget {
  final DocumentSnapshot<Object?> eCommerceItems;
  final Size size;

  const CuratedItems({
    super.key,
    required this.eCommerceItems,
    required this.size,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(favouriteProvider);

    // ---- Safe reads from Firestore ----
    final data = (eCommerceItems.data() as Map?) ?? const {};
    final String name = (data['name'] as String?)?.trim().isNotEmpty == true
        ? data['name'] as String
        : 'N/A';

    final double price = _toDouble(data['price']);
    final double discountPct = _toDouble(data['discountPercentage']);
    final bool isDiscounted = (data['isDiscounted'] as bool?) ?? false;

    // Nếu không giảm giá thì giá cuối = giá gốc
    final double finalPrice =
        isDiscounted ? price * (1 - (discountPct / 100)) : price;

    final String imageUrl = (data['image'] as String?) ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Hero(
          tag: eCommerceItems.id,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: fbackgroundColor2,
              image: imageUrl.isNotEmpty
                  ? DecorationImage(
                      fit: BoxFit.cover,
                      image: CachedNetworkImageProvider(imageUrl),
                    )
                  : null,
            ),
            height: size.height * 0.25,
            width: size.width * 0.5,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.topRight,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: provider.isExist(eCommerceItems)
                      ? Colors.white
                      : Colors.black26,
                  child: GestureDetector(
                    onTap: () => ref
                        .read(favouriteProvider)
                        .toggleFavorite(eCommerceItems),
                    child: Icon(
                      provider.isExist(eCommerceItems)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: provider.isExist(eCommerceItems)
                          ? Colors.red
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),

        // brand + rating fake
        Row(
          children: [
            const Text(
              "H&M",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black26,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.star, color: Colors.amber, size: 17),
            Text("${Random().nextInt(2) + 3}.${Random().nextInt(5) + 4}"),
            Text(
              " (${Random().nextInt(300) + 25})",
              style: const TextStyle(color: Colors.black26),
            ),
          ],
        ),

        // name
        SizedBox(
          width: size.width * 0.5,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),

        // price row
        Row(
          children: [
            Text(
              "\$${finalPrice.toStringAsFixed(2)}",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Colors.pink,
                height: 1.5,
              ),
            ),
            const SizedBox(width: 5),
            if (isDiscounted && price > 0)
              Text(
                "\$${price.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Colors.black26,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.black26,
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Convert dynamic numeric to double safely (null -> 0)
  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}
