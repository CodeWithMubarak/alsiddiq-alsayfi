import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../mock_data/factory_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class CatalogService extends ChangeNotifier {
  static final CatalogService _instance = CatalogService._internal();
  static CatalogService get instance => _instance;

  CatalogService._internal();

  static const String _categoriesKey = 'alsadeeq_categories_v6';
  static const String _productsKey = 'alsadeeq_products_v4';

  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<ProductModel> get products => List.unmodifiable(_products);

  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Instant Local Cache Load (Fast First Paint)
    try {
      final prefs = await SharedPreferences.getInstance();
      final catJson = prefs.getString(_categoriesKey);
      final prodJson = prefs.getString(_productsKey);

      if (catJson != null && catJson.isNotEmpty) {
        final List decoded = jsonDecode(catJson);
        _categories = decoded
            .map((e) => CategoryModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _categories = List.from(FactoryData.categories);
      }

      if (prodJson != null && prodJson.isNotEmpty) {
        final List decoded = jsonDecode(prodJson);
        _products = decoded
            .map((e) => ProductModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _products = List.from(FactoryData.products);
      }
    } catch (e) {
      debugPrint('Error loading local cache: $e');
      _categories = List.from(FactoryData.categories);
      _products = List.from(FactoryData.products);
    }

    _isInitialized = true;
    notifyListeners();

    // 2. Initialize Cloud Firestore Real-time Sync
    _initFirestoreSync();
  }

  List<CategoryModel> _sortCategories(List<CategoryModel> list) {
    final orderMap = <String, int>{
      for (int i = 0; i < FactoryData.categories.length; i++)
        FactoryData.categories[i].id: i,
    };
    final sorted = List<CategoryModel>.from(list);
    sorted.sort((a, b) {
      final oa = orderMap[a.id] ?? 9999;
      final ob = orderMap[b.id] ?? 9999;
      if (oa != ob) return oa.compareTo(ob);
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<ProductModel> _sortProducts(List<ProductModel> list) {
    final orderMap = <String, int>{
      for (int i = 0; i < FactoryData.products.length; i++)
        FactoryData.products[i].id: i,
    };
    final sorted = List<ProductModel>.from(list);
    sorted.sort((a, b) {
      final oa = orderMap[a.id] ?? 9999;
      final ob = orderMap[b.id] ?? 9999;
      if (oa != ob) return oa.compareTo(ob);
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  bool _cloudReady = false;

  void _initFirestoreSync() async {
    try {
      // Seed Firestore with factory data if collections are empty
      _cloudReady = await _seedFirestoreIfEmpty();

      // Realtime listener for Categories
      FirebaseFirestore.instance
          .collection('categories')
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty || _cloudReady) {
          _categories = _sortCategories(
            snapshot.docs
                .map((doc) => CategoryModel.fromMap(doc.data()))
                .toList(),
          );
          _saveToStorage();
          notifyListeners();
        }
      }, onError: (e) {
        debugPrint('Firestore categories stream error: $e');
      });

      // Realtime listener for Products
      FirebaseFirestore.instance
          .collection('products')
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty || _cloudReady) {
          _products = _sortProducts(
            snapshot.docs
                .map((doc) => ProductModel.fromMap(doc.data()))
                .toList(),
          );
          _saveToStorage();
          notifyListeners();
        }
      }, onError: (e) {
        debugPrint('Firestore products stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore sync initialization error: $e');
    }
  }

  Future<bool> _seedFirestoreIfEmpty() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('categories')
          .limit(1)
          .get();
      if (snap.docs.isEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (final cat in FactoryData.categories) {
          final docRef =
              FirebaseFirestore.instance.collection('categories').doc(cat.id);
          batch.set(docRef, cat.toMap());
        }
        for (final prod in FactoryData.products) {
          final docRef =
              FirebaseFirestore.instance.collection('products').doc(prod.id);
          batch.set(docRef, prod.toMap());
        }
        await batch.commit();
        await FirebaseFirestore.instance
            .collection('catalog_migrations')
            .doc('lac_jumbo_50_v1')
            .set({'applied': true});
        await FirebaseFirestore.instance
            .collection('catalog_migrations')
            .doc('ac_thulth_clay_v1')
            .set({'applied': true});
        debugPrint('Firestore successfully seeded with factory data!');
      } else {
        await _applyCatalogMigrations();
      }
      return true;
    } catch (e) {
      debugPrint('Firestore seed notice: $e');
      return false;
    }
  }

  Future<void> _applyCatalogMigrations() async {
    try {
      final migRef = FirebaseFirestore.instance
          .collection('catalog_migrations')
          .doc('lac_jumbo_50_v1');
      final migSnap = await migRef.get();
      if (!migSnap.exists) {
        final batch = FirebaseFirestore.instance.batch();
        final jumbo = FactoryData.getProductById('lac_jumbo_50');
        if (jumbo != null) {
          batch.set(
            FirebaseFirestore.instance.collection('products').doc(jumbo.id),
            jumbo.toMap(),
          );
        }

        for (final legacyId in ['lac_01', 'lac_02']) {
          final prodRef =
              FirebaseFirestore.instance.collection('products').doc(legacyId);
          final prodSnap = await prodRef.get();
          final builtin = FactoryData.getProductById(legacyId);
          if (prodSnap.exists && builtin != null) {
            final currentImg = (prodSnap.data()?['imageUrl'] as String?) ?? '';
            if (currentImg.contains('images.unsplash.com')) {
              batch.set(
                prodRef,
                {
                  'imageUrl': builtin.imageUrl,
                  'galleryImages': builtin.galleryImages,
                },
                SetOptions(merge: true),
              );
            }
          }
        }

        batch.set(migRef, {'applied': true});
        await batch.commit();
      }

      final thulthMigRef = FirebaseFirestore.instance
          .collection('catalog_migrations')
          .doc('ac_thulth_clay_v1');
      final thulthMigSnap = await thulthMigRef.get();
      if (!thulthMigSnap.exists) {
        final thulth = FactoryData.getProductById('ac_thulth_clay');
        if (thulth != null) {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance.collection('products').doc(thulth.id),
            thulth.toMap(),
          );
          batch.set(thulthMigRef, {'applied': true});
          await batch.commit();
        }
      }
    } catch (e) {
      debugPrint('Catalog migration notice: $e');
    }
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

  Future<String?> _syncDoc(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    if (Firebase.apps.isEmpty) return null;
    try {
      await FirebaseFirestore.instance
          .collection(collection)
          .doc(docId)
          .set(data, merge ? SetOptions(merge: true) : null);
      return null;
    } catch (e) {
      debugPrint('Firestore $collection/$docId sync error: $e');
      return 'تم الحفظ محلياً، ولكن تعذرت المزامنة مع السحابة: $e';
    }
  }

  Future<String?> addCategory(CategoryModel category) async {
    String uniqueId = category.id.trim();
    if (uniqueId.isEmpty) {
      uniqueId = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    }
    final existingIndex = _categories.indexWhere((c) => c.id == uniqueId);
    if (existingIndex != -1) {
      uniqueId = '${uniqueId}_${DateTime.now().millisecondsSinceEpoch}';
    }

    final effectiveImage = category.imageUrl.trim().isNotEmpty
        ? category.imageUrl.trim()
        : 'assets/images/ac_side.png';

    final newCat = CategoryModel(
      id: uniqueId,
      title: category.title,
      showcaseTitle: category.showcaseTitle,
      description: category.description,
      imageUrl: effectiveImage,
      trioImages: category.trioImages.isNotEmpty
          ? category.trioImages
          : [effectiveImage],
      iconCode:
          category.iconCode.isNotEmpty ? category.iconCode : 'inventory_2',
      productCount: category.productCount,
      badge: category.badge,
    );

    _categories.add(newCat);
    await _saveToStorage();
    notifyListeners();

    return _syncDoc('categories', newCat.id, newCat.toMap());
  }

  Future<String?> updateCategory(CategoryModel category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) return null;

    _categories[index] = category;
    await _saveToStorage();
    notifyListeners();

    return _syncDoc('categories', category.id, category.toMap(), merge: true);
  }

  Future<void> deleteCategory(String categoryId) async {
    final removedProducts =
        _products.where((p) => p.categoryId == categoryId).toList();
    _categories.removeWhere((c) => c.id == categoryId);
    _products.removeWhere((p) => p.categoryId == categoryId);
    await _saveToStorage();
    notifyListeners();

    // Sync deletion to Cloud Firestore
    try {
      await FirebaseFirestore.instance
          .collection('categories')
          .doc(categoryId)
          .delete();
      for (final prod in removedProducts) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(prod.id)
            .delete();
      }
    } catch (e) {
      debugPrint('Firestore deleteCategory error: $e');
    }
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

  Future<String?> addProduct(ProductModel product) async {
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
      imageUrl: product.imageUrl.isNotEmpty
          ? product.imageUrl
          : 'assets/images/ac_side.png',
      galleryImages: product.galleryImages,
      specifications: product.specifications,
      isFeatured: product.isFeatured,
      badge: product.badge,
    );

    _products.add(newProduct);

    // Update count in category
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
      updateCategory(_categories[catIndex]);
    }

    await _saveToStorage();
    notifyListeners();

    return _syncDoc('products', newProduct.id, newProduct.toMap());
  }

  Future<String?> updateProduct(ProductModel product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return null;

    _products[index] = product;
    await _saveToStorage();
    notifyListeners();

    return _syncDoc('products', product.id, product.toMap(), merge: true);
  }

  Future<void> deleteProduct(String productId) async {
    final prod = getProductById(productId);
    if (prod != null) {
      _products.removeWhere((p) => p.id == productId);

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
          updateCategory(_categories[catIndex]);
        }
      }

      await _saveToStorage();
      notifyListeners();

      // Sync deletion to Cloud Firestore
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .delete();
      } catch (e) {
        debugPrint('Firestore deleteProduct error: $e');
      }
    }
  }

  Future<void> resetToDefaults() async {
    _categories = List.from(FactoryData.categories);
    _products = List.from(FactoryData.products);
    await _saveToStorage();
    notifyListeners();

    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final cat in _categories) {
        batch.set(
            FirebaseFirestore.instance.collection('categories').doc(cat.id),
            cat.toMap());
      }
      for (final prod in _products) {
        batch.set(
            FirebaseFirestore.instance.collection('products').doc(prod.id),
            prod.toMap());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Firestore reset error: $e');
    }
  }
}
