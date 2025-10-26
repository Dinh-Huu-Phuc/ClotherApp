# e_commerce_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


account admin
user: admin1212@gmail.com
pass: admin123

account user
KsorPhuk@gmail.com
phuk@123

📁 lib
│   ├── 📁 Core
│   │   ├── 📁 Common
│   │   │   ├── 📁 Utils
│   │   │   │   └── 📄 colors.dart
│   │   │   ├── 📄 cart_order_count.dart
│   │   │   ├── 📄 color_conversion.dart
│   │   │   └── 📄 payment_method_list.dart
│   │   ├── 📁 Model
│   │   │   ├── 📄 category_model.dart
│   │   │   ├── 📄 model.dart
│   │   │   └── 📄 sub_category.dart
│   │   └── 📁 Provider
│   │       ├── 📁 Model
│   │       │   └── 📄 cart_model.dart
│   │       ├── 📄 cart_provider.dart
│   │       └── 📄 favorite_provider.dart
│   ├── 📁 Services
│   │   └── 📄 auth_service.dart
│   ├── 📁 Views
│   │   └── 📁 Role_based_login
│   │       ├── 📁 Admin
│   │       │   ├── 📁 Controller
│   │       │   │   └── 📄 add_items_controller.dart
│   │       │   ├── 📁 Model
│   │       │   │   └── 📄 add_items_model.dart
│   │       │   └── 📁 Screen
│   │       │       ├── 📄 add_items.dart
│   │       │       ├── 📄 admin_home_screen.dart
│   │       │       └── 📄 order_screen.dart
│   │       ├── 📁 User
│   │       │   ├── 📁 Screen
│   │       │   │   ├── 📁 Items_detail_screen
│   │       │   │   │   ├── 📁 Controller
│   │       │   │   │   │   └── 📄 place_order_controller.dart
│   │       │   │   │   ├── 📁 Screen
│   │       │   │   │   │   └── 📄 items_detail_screen.dart
│   │       │   │   │   └── 📁 Widgets
│   │       │   │   │       └── 📄 size_and_color.dart
│   │       │   │   ├── 📄 category_items.dart
│   │       │   │   ├── 📄 user_app_home_screen.dart
│   │       │   │   └── 📄 user_app_main_screen.dart
│   │       │   ├── 📁 User Activity
│   │       │   │   ├── 📁 Add to Cart
│   │       │   │   │   ├── 📁 Screen
│   │       │   │   │   │   └── 📄 cart_screen.dart
│   │       │   │   │   └── 📁 Widgets
│   │       │   │   │       └── 📄 cart_items.dart
│   │       │   │   └── 📄 favorite_screen.dart
│   │       │   ├── 📁 User Profile
│   │       │   │   ├── 📁 Order
│   │       │   │   │   ├── 📄 my_order_screen.dart
│   │       │   │   │   └── 📄 order_detail.dart
│   │       │   │   ├── 📁 Payment
│   │       │   │   │   ├── 📄 add_payment.dart
│   │       │   │   │   └── 📄 payment_screen.dart
│   │       │   │   └── 📄 user_profile.dart
│   │       │   └── 📁 Widgets
│   │       │       ├── 📄 banner.dart
│   │       │       └── 📄 curated_items.dart
│   │       ├── 📄 login_screen.dart
│   │       └── 📄 signup_screen.dart
│   ├── 📁 Widgets
│   │   ├── 📄 my_button.dart
│   │   └── 📄 show_snackbar.dart
│   ├── 📄 firebase_options.dart
│   └── 📄 main.dart