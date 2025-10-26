// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:e_commerce_app/Views/Role_based_login/Admin/Controller/add_items_controller.dart';
import 'package:e_commerce_app/Widgets/my_button.dart';
import 'package:e_commerce_app/Widgets/show_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// to used ariverpod make statelesswidget to consumerwidget

class AddItems extends ConsumerWidget {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _discountpercentageController = TextEditingController();

  AddItems({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addItemProvider);
    final notifier = ref.read(addItemProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Thêm mục mới"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: state.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(state.imagePath!),
                            fit: BoxFit.cover,
                          ),
                        )
                      : state.isLoading
                          ? const CircularProgressIndicator()
                          : GestureDetector(
                              onTap: notifier.pickImage,
                              child: const Icon(Icons.camera_alt, size: 30),
                            ),
                ),
              ),
              const SizedBox(height: 10),
              // for name
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              // for price
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: "Price",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              // for category selection
              DropdownButtonFormField<String>(
                value: state.selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Select Category",
                  border: OutlineInputBorder(),
                ),
                onChanged: notifier.setSelectedCategory,
                items: state.categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              // for size
              TextField(
                controller: _sizeController,
                decoration: const InputDecoration(
                  labelText: "Sizes (comma separated)",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (value) {
                  notifier.addSize(value);
                  _sizeController.clear();
                },
              ),
              Wrap(
                spacing: 8,
                children: state.sizes
                    .map(
                      (size) => Chip(
                        onDeleted: () => notifier.removeSize(size),
                        label: Text(size),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              // for color
              TextField(
                controller: _colorController,
                decoration: const InputDecoration(
                  labelText: "color  (comma separated)",
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (value) {
                  notifier.addColor(value);
                  _colorController.clear();
                },
              ),
              Wrap(
                spacing: 8,
                children: state.colors
                    .map(
                      (color) => Chip(
                        onDeleted: () => notifier.removeColor(color),
                        label: Text(color),
                      ),
                    )
                    .toList(),
              ),
              Row(
                children: [
                  Checkbox(
                    value: state.isDiscounted,
                    onChanged: notifier.toggleDiscount,
                  ),
                  const Text("Apply Discount"),
                ],
              ),

              if (state.isDiscounted)
                Column(
                  children: [
                    TextField(
                      controller: _discountpercentageController,
                      decoration: const InputDecoration(
                        labelText: "Discount Percentage (%)",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        notifier.setDiscountPercentage(value);
                      },
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              const SizedBox(height: 10),
              state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Center(
                      child: MyButton(
                        onTab: () async {
                          try {
                            await notifier.uploadAndSaveItem(
                              _nameController.text,
                              _priceController.text,
                            );
                            showSnackBar(context, "Item added successfully!");
                            Navigator.of(context).pop();
                          } catch (e) {
                            showSnackBar(context, "Error: $e");
                          }
                        },
                        buttonText: "Lưu mục",
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
// before sate any items, first let's display the added items
// then it is clearly display what items we upload.