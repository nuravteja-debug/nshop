import 'package:flutter/material.dart';

enum ProductCategory {
  all('All', 'all'),
  chronograph('Chronograph', 'chronograph'),
  automatic('Automatic', 'automatic'),
  field('Field', 'field'),
  dress('Dress', 'dress');

  const ProductCategory(this.label, this.key);
  final String label;
  final String key;
}

class ColorwayOption {
  const ColorwayOption({required this.name, required this.color});
  final String name;
  final Color color;
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.defaultColorway,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.imageAsset,
    required this.stockLabel,
    required this.isLowStock,
    required this.colorways,
    required this.sizes,
    required this.materialsDescription,
    required this.shippingDescription,
  });

  final String id;
  final String sku;
  final String name;
  final String subtitle;
  final ProductCategory category;
  final String defaultColorway;
  final double price;
  final double rating;
  final int reviewCount;
  final String imageAsset;
  final String stockLabel;
  final bool isLowStock;
  final List<ColorwayOption> colorways;
  final List<String> sizes;
  final String materialsDescription;
  final String shippingDescription;
}

class BagItem {
  BagItem({
    required this.product,
    required this.colorway,
    required this.size,
    this.quantity = 1,
  });

  final Product product;
  final String colorway;
  final String size;
  int quantity;

  double get lineTotal => product.price * quantity;
}

class OrderTimelineStep {
  const OrderTimelineStep({
    required this.label,
    required this.dateLabel,
    this.isActive = false,
    this.isPending = false,
  });

  final String label;
  final String dateLabel;
  final bool isActive;
  final bool isPending;
}

class OrderRecord {
  const OrderRecord({
    required this.orderNumber,
    required this.statusLabel,
    required this.etaLabel,
    required this.total,
    required this.productName,
    required this.variantLabel,
    required this.imageAsset,
    required this.productId,
    required this.isActive,
    this.paymentMethod = 'Razorpay',
    this.transactionId = '',
    this.timeline = const [],
  });

  final String orderNumber;
  final String statusLabel;
  final String etaLabel;
  final double total;
  final String productName;
  final String variantLabel;
  final String imageAsset;
  final String productId;
  final bool isActive;
  final String paymentMethod;
  final String transactionId;
  final List<OrderTimelineStep> timeline;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.tone,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final NotificationTone tone;
  bool isRead;
}

enum NotificationTone { secondary, primary, neutral }

class AdminLoginEvent {
  const AdminLoginEvent({
    required this.name,
    required this.email,
    required this.method,
    required this.timestampLabel,
  });

  final String name;
  final String email;
  final String method;
  final String timestampLabel;
}

class AdminCustomerRecord {
  const AdminCustomerRecord({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.shippingAddress,
    required this.tier,
    required this.orderCount,
    required this.totalSpent,
  });

  final String name;
  final String email;
  final String phone;
  final String city;
  final String shippingAddress;
  final String tier;
  final int orderCount;
  final double totalSpent;
}

class AdminOrderRecord {
  const AdminOrderRecord({
    required this.order,
    required this.customerName,
    required this.customerEmail,
    required this.phone,
    required this.shippingAddress,
  });

  final OrderRecord order;
  final String customerName;
  final String customerEmail;
  final String phone;
  final String shippingAddress;
}
