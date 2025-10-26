import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/Core/Common/cart_order_count.dart';
import 'package:e_commerce_app/Core/Common/payment_method_list.dart';
import 'package:e_commerce_app/Core/Model/model.dart';
import 'package:e_commerce_app/Core/Common/Utils/colors.dart';
import 'package:e_commerce_app/Core/Provider/cart_provider.dart';
import 'package:e_commerce_app/Core/Provider/favorite_provider.dart';
import 'package:e_commerce_app/Widgets/show_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../Controller/place_order_controller.dart';
import '../Widgets/size_and_color.dart';

class ItemsDetailScreen extends ConsumerStatefulWidget {
  final DocumentSnapshot<Object?> productItems;
  const ItemsDetailScreen({super.key, required this.productItems});

  @override
  ConsumerState<ItemsDetailScreen> createState() => _ItemsDetailScreenState();
}

class _ItemsDetailScreenState extends ConsumerState<ItemsDetailScreen> {
  int currentIndex = 0;
  int selectedColorIndex = 0;
  int selectedSizeIndex = 0;

  String? selectedPaymentMethodId;
  double? selectedPaymentBalance;

  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cp = ref.watch(cartService);
    final provider = ref.watch(favouriteProvider);

    // ---- đọc dữ liệu an toàn ----
    final data = (widget.productItems.data() as Map?) ?? const {};
    final name = (data['name'] as String?) ?? 'Product';
    final imageUrl = (data['image'] as String?) ?? '';

    final price = _toDouble(data['price']);
    final discountPct = _toDouble(data['discountPercentage']);
    final isDiscounted = (data['isDiscounted'] as bool?) ?? false;

    final double finalPrice =
        isDiscounted ? price * (1 - discountPct / 100) : price;

    final List colors =
        (data['fcolor'] is List) ? (data['fcolor'] as List) : const [];
    final List sizes =
        (data['size'] is List) ? (data['size'] as List) : const [];

    // bảo vệ index
    if (selectedColorIndex >= colors.length) selectedColorIndex = 0;
    if (selectedSizeIndex >= sizes.length) selectedSizeIndex = 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: fbackgroundColor2,
        title: const Text("Detail Product"),
        actions: const [CartOrderCount(), SizedBox(width: 20)],
      ),
      body: ListView(
        children: [
          Container(
            color: fbackgroundColor2,
            height: size.height * 0.46,
            width: size.width,
            child: PageView.builder(
              onPageChanged: (value) => setState(() => currentIndex = value),
              itemCount: 3,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    Hero(
                      tag: widget.productItems.id,
                      child: imageUrl.isEmpty
                          ? const SizedBox(height: 220)
                          : CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: size.height * 0.4,
                              width: size.width * 0.85,
                              fit: BoxFit.cover,
                            ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 4),
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color:
                                index == currentIndex ? Colors.blue : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    )
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                    Text(" (${Random().nextInt(300) + 55})"),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => provider.toggleFavorite(widget.productItems),
                      child: Icon(
                        provider.isExist(widget.productItems)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: provider.isExist(widget.productItems)
                            ? Colors.red
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
                Text(
                  name,
                  maxLines: 1,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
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
                const SizedBox(height: 15),
                Text(
                  "$myDescription1 $name$myDescription2",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black38,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 20),

                // chọn màu & size
                SizeAndColor(
                  colors: colors,
                  sizes: sizes,
                  onColorSelected: (index) =>
                      setState(() => selectedColorIndex = index),
                  onSizeSelected: (index) =>
                      setState(() => selectedSizeIndex = index),
                  selectedColorIndex: selectedColorIndex,
                  selectedSizeIndex: selectedSizeIndex,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: Colors.white,
        elevation: 0,
        label: SizedBox(
          width: size.width * 0.9,
          child: Row(
            children: [
              // ADD TO CART
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      if (colors.isEmpty || sizes.isEmpty) {
                        showSnackBar(context, "This product has no options.");
                        return;
                      }
                      final productId = widget.productItems.id;
                      final productData =
                          widget.productItems.data() as Map<String, dynamic>;

                      final selectedColor = colors[selectedColorIndex];
                      final selectedSize = sizes[selectedSizeIndex]; // ✅ sửa index size

                      cp.addCart(
                        productId,
                        productData,
                        selectedColor.toString(),
                        selectedSize.toString(),
                      );
                      showSnackBar(context, "${productData['name']} added to cart!");
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.shopping_bag, color: Colors.black),
                        SizedBox(width: 5),
                        Text(
                          "ADD TO CART",
                          style: TextStyle(color: Colors.black, letterSpacing: -1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // BUY NOW
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    if (colors.isEmpty || sizes.isEmpty) {
                      showSnackBar(context, "This product has no options.");
                      return;
                    }
                    final productId = widget.productItems.id;
                    final productData =
                        widget.productItems.data() as Map<String, dynamic>;

                    final selectedColor = colors[selectedColorIndex];
                    final selectedSize = sizes[selectedSizeIndex];

                    _showOrderConfirmationDialog(
                      cp,
                      context,
                      productId,
                      productData,
                      selectedColor.toString(),
                      selectedSize.toString(),
                      finalPrice + 4.99,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    color: Colors.black,
                    child: const Center(
                      child: Text(
                        "BUY NOW",
                        style: TextStyle(color: Colors.white, letterSpacing: -1),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOrderConfirmationDialog(
    CartProvider cp,
    BuildContext context,
    String productId,
    Map<String, dynamic> productData,
    String selectedColor,
    String selectedSize,
    double finalPrice,
  ) {
    String? addressError;
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text("Confirm Your Order"),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Product Name: ${productData['name']}"),
                  const Text("Quantity: 1"),
                  Text("Selected Color: $selectedColor"),
                  Text("Selected Size: $selectedSize"),
                  Text("Total Price: \$${finalPrice.toStringAsFixed(2)}"),
                  const SizedBox(height: 10),

                  const Text(
                    "Select Payment Method",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  PaymentMethodList(
                    selectedPaymentMethodId: selectedPaymentMethodId,
                    selectedPaymentBalance: selectedPaymentBalance,
                    finalAmount: finalPrice,
                    onPaymentMethodSelected: (id, balance) {
                      setDialogState(() {
                        selectedPaymentMethodId = id;
                        selectedPaymentBalance = balance;
                      });
                    },
                  ),

                  const SizedBox(height: 10),
                  const Text(
                    "Add your Delivery Address",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      hintText: "Enter your address",
                      errorText: addressError,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          // validate
                          if (selectedPaymentMethodId == null ||
                              selectedPaymentBalance == null) {
                            showSnackBar(
                                context, "Please select a payment method!");
                            return;
                          }
                          if (selectedPaymentBalance! < finalPrice) {
                            showSnackBar(context,
                                "Insufficient balance in selected payment method!");
                            return;
                          }
                          if (addressController.text.trim().length < 8) {
                            setDialogState(() {
                              addressError =
                                  "Your address must reflect your address identity";
                            });
                            return;
                          }

                          // place single-item order
                          placeOrder(
                            productId,
                            productData,
                            selectedColor,
                            selectedSize,
                            selectedPaymentMethodId!,
                            finalPrice,
                            addressController.text.trim(),
                            context,
                          );
                        },
                        child: const Text("Confirm"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("Cancel"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}
