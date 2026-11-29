import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../mock_data/factory_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class CatalogService extends ChangeNotifier {
  static final CatalogService _instance = CatalogService._internal();
  static CatalogService get instance => _instance;

  CatalogService._internal();

  static const String _categoriesKey = 'alsadeeq_categories_v1';
  static const String _productsKey = 'alsadeeq_products_v1';

  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<ProductModel> get products => List.unmodifiable(_products);

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final catJson = prefs.getString(_categoriesKey);
      final prodJson = prefs.getString(_productsKey);

      if (catJson != null && catJson.isNotEmpty) {
        final List decoded = jsonDecode(catJson);
        _categories = decoded.map((e) => CategoryModel.fromMap(Map<String, dynamic>.from(e))).toList();
      } else {
        _categories = List.from(FactoryData.categories);
      }

      if (prodJson != null && prodJson.isNotEmpty) {
        final List decoded = jsonDecode(prodJson);
        _products = decoded.map((e) => ProductModel.fromMap(Map<String, dynamic>.from(e))).toList();
      } else {
        _products = List.from(FactoryData.products);
      }
    } catch (e) {
      debugPrint('Error initializing CatalogService: $e');
      _categories = List.from(FactoryData.categories);
      _products = List.from(FactoryData.products);
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final catJson = jsonEncode(_categories.map((c) => c.toMap()).toList());
      final prodJson = jsonEncode(_products.map((p) => p.toMap()).toList());

      await prefs.setString(_categoriesKey, catJson);
      await prefs.setString(_productsKey, prodJson);
    } catch (e) {
      debugPrint('Error saving catalog to storage: $e');
    }
  }

  // --- Category Operations ---

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    // If ID already exists, generate a unique one
    String uniqueId = category.id.trim();
    if (uniqueId.isEmpty) {
      uniqueId = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    }
    final existingIndex = _categories.indexWhere((c) => c.id == uniqueId);
    if (existingIndex != -1) {
      uniqueId = '${uniqueId}_${DateTime.now().millisecondsSinceEpoch}';
    }

    final newCat = CategoryModel(
      id: uniqueId,
      title: category.title,
      showcaseTitle: category.showcaseTitle,
      description: category.description,
      imageUrl: category.imageUrl.isNotEmpty ? category.imageUrl : 'assets/images/ac_side.png',
      trioImages: category.trioImages.isNotEmpty
          ? category.trioImages
          : [category.imageUrl, category.imageUrl, category.imageUrl],
      iconCode: category.iconCode.isNotEmpty ? category.iconCode : 'inventory_2',
      productCount: category.productCount,
      badge: category.badge,
    );

    _categories.add(newCat);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    // Also remove or reassign associated products
    _products.removeWhere((p) => p.categoryId == categoryId);
    await _saveToStorage();
    notifyListeners();
  }

  // --- Product Operations ---

  List<ProductModel> getProductsByCategory(String categoryId) {
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addProduct(ProductModel product) async {
    String uniqueId = product.id.trim();
    if (uniqueId.isEmpty) {
      uniqueId = 'prod_${DateTime.now().millisecondsSinceEpoch}';
    }
    final existingIndex = _products.indexWhere((p) => p.id == uniqueId);
    if (existingIndex != -1) {
      uniqueId = '${uniqueId}_${DateTime.now().millisecondsSinceEpoch}';
    }

    final newProduct = ProductModel(
      id: uniqueId,
      categoryId: product.categoryId,
      name: product.name,
      code: product.code,
      shortDescription: product.shortDescription,
      detailedDescription: product.detailedDescription,
      imageUrl: product.imageUrl.isNotEmpty ? product.imageUrl : 'assets/images/ac_side.png',
      galleryImages: product.galleryImages,
      specifications: product.specifications,
      isFeatured: product.isFeatured,
      badge: product.badge,
    );

    _products.add(newProduct);

    // Update product count in corresponding category
    final catIndex = _categories.indexWhere((c) => c.id == product.categoryId);
    if (catIndex != -1) {
      final oldCat = _categories[catIndex];
      _categories[catIndex] = CategoryModel(
        id: oldCat.id,
        title: oldCat.title,
        showcaseTitle: oldCat.showcaseTitle,
        description: oldCat.description,
        imageUrl: oldCat.imageUrl,
        trioImages: oldCat.trioImages,
        iconCode: oldCat.iconCode,
        productCount: oldCat.productCount + 1,
        badge: oldCat.badge,
      );
    }

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateProduct(ProductModel product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId) async {
    final prod = getProductById(productId);
    if (prod != null) {
      _products.removeWhere((p) => p.id == productId);

      // Decrement count in category
      final catIndex = _categories.indexWhere((c) => c.id == prod.categoryId);
      if (catIndex != -1) {
        final oldCat = _categories[catIndex];
        if (oldCat.productCount > 0) {
          _categories[catIndex] = CategoryModel(
            id: oldCat.id,
            title: oldCat.title,
            showcaseTitle: oldCat.showcaseTitle,
            description: oldCat.description,
            imageUrl: oldCat.imageUrl,
            trioImages: oldCat.trioImages,
            iconCode: oldCat.iconCode,
            productCount: oldCat.productCount - 1,
            badge: oldCat.badge,
          );
        }
      }

      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> resetToDefaults() async {
    _categories = List.from(FactoryData.categories);
    _products = List.from(FactoryData.products);
    await _saveToStorage();
    notifyListeners();
  }
}
