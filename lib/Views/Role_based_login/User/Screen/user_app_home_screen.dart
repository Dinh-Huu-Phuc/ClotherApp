// ignore_for_file: prefer_const_constructors

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/Core/Common/cart_order_count.dart';
import 'package:e_commerce_app/Core/Model/category_model.dart';
import 'package:e_commerce_app/Core/Common/Utils/colors.dart';
import 'package:e_commerce_app/Views/Role_based_login/User/Screen/Items_detail_screen/Screen/items_detail_screen.dart';
import 'package:e_commerce_app/Views/Role_based_login/User/Screen/category_items.dart';
import 'package:e_commerce_app/Views/Role_based_login/User/Widgets/banner.dart';
import 'package:e_commerce_app/Views/Role_based_login/User/Widgets/curated_items.dart';
import 'package:flutter/material.dart';

class UserAppHomeScreen extends StatefulWidget {
  const UserAppHomeScreen({super.key});

  @override
  State<UserAppHomeScreen> createState() => _UserAppHomeScreenState();
}

class _UserAppHomeScreenState extends State<UserAppHomeScreen> {
  // for category collection
  final CollectionReference categoriesItems =
      FirebaseFirestore.instance.collection("Category");
  // for e-commerce items collection
  final CollectionReference items =
      FirebaseFirestore.instance.collection("items");

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),
            // for header parts
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: 50,
                    width: 80,
                    child: Image.asset(
                      'assets/image/avt.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  CartOrderCount(),
                ],
              ),
            ),

            const SizedBox(height: 20),
            // for banner
            const MyBanner(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Mua sắm theo danh mục",
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 0,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Xem Tất Cả",
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 0,
                      color: Colors.black45,
                    ),
                  )
                ],
              ),
            ),
            // for category
            StreamBuilder(
              stream: categoriesItems.snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
                if (streamSnapshot.hasData) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        streamSnapshot.data!.docs.length,
                        (index) => InkWell(
                          onTap: () {
                            // Nvigate to the categoryItems screen with the filtered lsit
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryItems(
                                  selectedCategory:
                                      streamSnapshot.data!.docs[index]['name'],
                                  category: streamSnapshot.data!.docs[index]
                                      ['name'],
                                ),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: fbackgroundColor1,
                                  backgroundImage: AssetImage(
                                    category[index].image,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(category[index].name),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Dành cho bạn",
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 0,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Xem tất cả",
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 0,
                      color: Colors.black45,
                    ),
                  )
                ],
              ),
            ),
            // for curated items
            StreamBuilder(
              stream: items.snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.hasData) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        snapshot.data!.docs.length,
                        (index) {
                          final eCommerceItems = snapshot.data!.docs[index];
                          return Padding(
                            padding: index == 0
                                ? const EdgeInsets.symmetric(horizontal: 20)
                                : const EdgeInsets.only(right: 20),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemsDetailScreen(
                                      productItems: eCommerceItems,
                                    ),
                                  ),
                                );
                              },
                              child: CuratedItems(
                                eCommerceItems: eCommerceItems,
                                size: size,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
// after the completation of role-based login=> admin app => user app ui design
// the next steps is, to fetch the backend(firebase) data that admin or vendro uploaded
