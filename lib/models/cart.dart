// Copyright 2019 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartModel extends ChangeNotifier {
  /// The private field backing [catalog].
  late CatalogModel _catalog;

  /// Internal, private state of the cart. Stores the ids of each item.
  final List<int> _itemIds = [];

  /// The current catalog. Used to construct items from numeric ids.
  CatalogModel get catalog => _catalog;

  set catalog(CatalogModel newCatalog) {
    _catalog = newCatalog;
    notifyListeners();
  }

  /// List of items in the cart.
  List<Item> get items => _itemIds.map((id) => _catalog.getById(id)).toList();

  /// The current total price of all items.
  int get totalPrice =>
      items.fold(0, (total, current) => total + current.price);

  /// Adds [item] to cart.
  void add(Item item) {
    _itemIds.add(item.id);
    _saveCart(); // 🔹 simpan ke SharedPreferences
    notifyListeners();
  }

  /// Removes [item] from cart.
  void remove(Item item) {
    _itemIds.remove(item.id);
    _saveCart(); // 🔹 simpan lagi setelah dihapus
    notifyListeners();
  }

  // -------------------------------
  // 🔹 Bagian SharedPreferences
  // -------------------------------

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    // Simpan list item id dalam bentuk JSON
    await prefs.setString('cart_items', jsonEncode(_itemIds));
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('cart_items');
    if (saved != null) {
      final List<dynamic> decoded = jsonDecode(saved);
      _itemIds
        ..clear()
        ..addAll(decoded.cast<int>());
      notifyListeners();
    }
  }
}
