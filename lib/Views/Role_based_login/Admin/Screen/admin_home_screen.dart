// ignore_for_file: use_build_context_synchronously

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/Core/Provider/cart_provider.dart';
import 'package:e_commerce_app/Core/Provider/favorite_provider.dart';
import 'package:e_commerce_app/Services/auth_service.dart';
import 'package:e_commerce_app/Views/Role_based_login/Admin/Screen/add_items.dart';
import 'package:e_commerce_app/Views/Role_based_login/Admin/Screen/order_screen.dart';
import 'package:e_commerce_app/Views/Role_based_login/login_screen.dart';
import 'package:e_commerce_app/Widgets/show_snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final AuthService _authService = AuthService();

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  final CollectionReference items =
      FirebaseFirestore.instance.collection("items");

  String? selectedCategory;
  List<String> categories = [];

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("Category").get();
      if (!mounted) return;
      setState(() {
        categories = snapshot.docs.map((doc) => doc['name'] as String).toList();
      });
    } catch (e) {
      if (!mounted) return;
      // có thể log / hiển thị thông báo
      showSnackBar(context, 'Lỗi tải danh mục: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;

    // Query stream: nếu chưa chọn category -> không lọc theo category
    final baseQuery = items.where("uploadedBy", isEqualTo: uid);
    final Stream<QuerySnapshot> stream = (selectedCategory == null)
        ? baseQuery.snapshots()
        : baseQuery.where('category', isEqualTo: selectedCategory).snapshots();

    return Scaffold(
      backgroundColor: Colors.blue[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    "Các mục đã tải lên của bạn",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),

                  // Nút Order + hiển thị số đơn
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminOrderScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.receipt_long),
                      ),
                      Positioned(
                        top: 6,
                        right: 8,
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection("Orders")
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final orderCount = snapshot.data!.docs.length;
                            if (orderCount == 0) return const SizedBox();
                            return CircleAvatar(
                              radius: 9,
                              backgroundColor: Colors.red,
                              child: Text(
                                orderCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Sign out
                  IconButton(
                    icon: const Icon(Icons.exit_to_app),
                    onPressed: () async {
                      await _authService.signOut();
                      ref.invalidate(cartService);
                      ref.invalidate(favouriteProvider);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                  ),

                  // Dropdown Category (filter)
                  const SizedBox(width: 6),
                  DropdownButton<String>(
                    value: selectedCategory,
                    hint: const Text('Tất cả'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Tất cả'),
                      ),
                      ...categories.map(
                        (c) => DropdownMenuItem<String>(
                          value: c,
                          child: Text(c),
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.tune),
                    underline: const SizedBox(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value;
                      });
                    },
                  ),
                ],
              ),

              // Danh sách items của admin
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: stream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(child: Text("Error loading items."));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final documents = snapshot.data!.docs;
                    if (documents.isEmpty) {
                      return const Center(child: Text("No items uploaded."));
                    }
                    return ListView.builder(
                      itemCount: documents.length,
                      itemBuilder: (context, index) {
                        final doc = documents[index];
                        final itemData =
                            doc.data() as Map<String, dynamic>? ?? {};
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            borderRadius: BorderRadius.circular(10),
                            elevation: 2,
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: (itemData['image'] ?? '') as String,
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) =>
                                      const SizedBox(width: 60, height: 60),
                                  errorWidget: (_, __, ___) => Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                              title: Text(
                                (itemData['name'] ?? "N/A").toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        itemData['price'] != null
                                            ? "\$${itemData['price']}.00"
                                            : "N/A",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text("${itemData['category'] ?? "N/A"}"),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                ],
                              ),

                              // Chạm vào item hoặc nút 3 chấm để Sửa / Xoá
                              onTap: () => _showItemActions(
                                docId: doc.id,
                                data: itemData,
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.more_vert),
                                onPressed: () => _showItemActions(
                                  docId: doc.id,
                                  data: itemData,
                                ),
                              ),

                              // Giữ long-press để xoá nhanh (tuỳ chọn)
                              onLongPress: () => _confirmDeleteItem(doc.id),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // Thêm sản phẩm
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AddItems()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ====== Actions bottom sheet ======
  void _showItemActions({
    required String docId,
    required Map<String, dynamic> data,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Sửa sản phẩm'),
                onTap: () {
                  Navigator.pop(context);
                  _showEditItemDialog(docId: docId, data: data);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Xoá sản phẩm',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteItem(docId);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ====== Edit dialog ======
  void _showEditItemDialog({
    required String docId,
    required Map<String, dynamic> data,
  }) {
    final nameCtrl =
        TextEditingController(text: (data['name'] ?? '').toString());
    final priceCtrl =
        TextEditingController(text: (data['price'] ?? '').toString());
    String? localCategory = (data['category'] as String?);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Sửa sản phẩm'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tên sản phẩm',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Giá',
                    border: OutlineInputBorder(),
                    prefixText: '\$',
                  ),
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Danh mục',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: localCategory,
                      isExpanded: true,
                      items: categories
                          .map((c) =>
                              DropdownMenuItem<String>(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          localCategory = v;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '(* Chỉnh nhanh: Tên, Giá, Danh mục. Ảnh/size/màu giữ nguyên.)',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final price = int.tryParse(priceCtrl.text.trim());
                if (name.isEmpty || price == null || localCategory == null) {
                  showSnackBar(context,
                      'Vui lòng nhập đúng Tên, Giá và chọn Danh mục.');
                  return;
                }
                try {
                  await items.doc(docId).update({
                    'name': name,
                    'price': price,
                    'category': localCategory,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Navigator.of(ctx).pop();
                  showSnackBar(context, 'Cập nhật thành công!');
                } catch (e) {
                  showSnackBar(context, 'Lỗi cập nhật: $e');
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  // ====== Delete confirm ======
  void _confirmDeleteItem(String itemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _deleteItem(itemId);
              Navigator.of(context).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(String itemId) async {
    try {
      await items.doc(itemId).delete();
      showSnackBar(context, 'Item deleted successfully!');
    } catch (e) {
      showSnackBar(context, 'Error deleting item: $e');
    }
  }
}
