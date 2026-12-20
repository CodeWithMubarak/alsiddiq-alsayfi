import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../mock_data/factory_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'admin_auth_service.dart';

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
  static const String _chunkPrefix = 'fs_media://';
  static const int _maxInlineMediaChars = 520000;
  final Map<String, String> _resolvedMediaCache = <String, String>{};

  int _stableHash(String input) {
    int hash = 0x811c9dc5;
    for (int i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  String _chunkIdForData(String dataUri) {
    return 'c_${_stableHash(dataUri).toRadixString(16)}_${dataUri.length}';
  }

  String _resolveTokenSync(String productId, String raw) {
    if (!raw.startsWith(_chunkPrefix)) return raw;
    final chunkId = raw.substring(_chunkPrefix.length);
    return _resolvedMediaCache['$productId/$chunkId'] ?? '';
  }

  ProductModel _hydrateProductSync(ProductModel p) {
    final resolvedMain = p.imageUrl.startsWith(_chunkPrefix)
        ? (_resolveTokenSync(p.id, p.imageUrl).isNotEmpty
            ? _resolveTokenSync(p.id, p.imageUrl)
            : p.imageUrl)
        : p.imageUrl;
    final resolvedGallery = p.galleryImages.map((g) {
      if (!g.startsWith(_chunkPrefix)) return g;
      final cached = _resolveTokenSync(p.id, g);
      return cached.isNotEmpty ? cached : g;
    }).toList();
    return ProductModel(
      id: p.id,
      categoryId: p.categoryId,
      name: p.name,
      code: p.code,
      shortDescription: p.shortDescription,
      detailedDescription: p.detailedDescription,
      imageUrl: resolvedMain,
      galleryImages: resolvedGallery,
      specifications: p.specifications,
      isFeatured: p.isFeatured,
      badge: p.badge,
    );
  }

  Future<void> _hydrateProductsAsync(List<ProductModel> rawList) async {
    bool anyFetched = false;
    for (final p in rawList) {
      final tokens = <String>{
        if (p.imageUrl.startsWith(_chunkPrefix))
          p.imageUrl.substring(_chunkPrefix.length),
        ...p.galleryImages
            .where((g) => g.startsWith(_chunkPrefix))
            .map((g) => g.substring(_chunkPrefix.length)),
      };
      final missing = tokens
          .where((id) => !_resolvedMediaCache.containsKey('${p.id}/$id'))
          .toList();
      if (missing.isEmpty) continue;

      try {
        final snap = await FirebaseFirestore.instance
            .collection('products')
            .doc(p.id)
            .collection('media_chunks')
            .get();
        for (final doc in snap.docs) {
          final data = doc.data()['data'];
          if (data is String && data.isNotEmpty) {
            _resolvedMediaCache['${p.id}/${doc.id}'] = data;
            anyFetched = true;
          }
        }
      } catch (e) {
        debugPrint('Firestore media_chunks read error for ${p.id}: $e');
      }
    }

    if (anyFetched) {
      _products = _sortProducts(_products.map(_hydrateProductSync).toList());
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<String?> _syncProductWithMedia(
    ProductModel product, {
    bool merge = false,
  }) async {
    if (Firebase.apps.isEmpty) return null;
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    try {
      final prodRef =
          FirebaseFirestore.instance.collection('products').doc(product.id);
      int inlineChars = 0;
      final Set<String> usedChunkIds = <String>{};
      final Map<String, String> chunksToWrite = <String, String>{};

      String encodeField(String value) {
        if (!value.startsWith('data:image')) return value;
        if (inlineChars + value.length <= _maxInlineMediaChars) {
          inlineChars += value.length;
          return value;
        }
        final chunkId = _chunkIdForData(value);
        usedChunkIds.add(chunkId);
        chunksToWrite[chunkId] = value;
        _resolvedMediaCache['${product.id}/$chunkId'] = value;
        return '$_chunkPrefix$chunkId';
      }

      final cloudMain = encodeField(product.imageUrl);
      final cloudGallery = product.galleryImages.map(encodeField).toList();

      // Upload overflow media chunks first so readers never see dangling tokens
      final chunksCol = prodRef.collection('media_chunks');
      for (final entry in chunksToWrite.entries) {
        await chunksCol.doc(entry.key).set({'data': entry.value});
      }

      // Clean up stale chunks no longer referenced by this product
      try {
        final existingChunks = await chunksCol.get();
        for (final doc in existingChunks.docs) {
          if (!usedChunkIds.contains(doc.id)) {
            await doc.reference.delete();
          }
        }
      } catch (_) {}

      final cloudProduct = ProductModel(
        id: product.id,
        categoryId: product.categoryId,
        name: product.name,
        code: product.code,
        shortDescription: product.shortDescription,
        detailedDescription: product.detailedDescription,
        imageUrl: cloudMain,
        galleryImages: cloudGallery,
        specifications: product.specifications,
        isFeatured: product.isFeatured,
        badge: product.badge,
      );

      await prodRef.set(
        cloudProduct.toMap(),
        merge ? SetOptions(merge: true) : null,
      );
      return null;
    } catch (e) {
      debugPrint('Firestore products/${product.id} sync error: $e');
      return _mapFirestoreError(e);
    }
  }

  Future<void> _deleteProductMediaChunks(String productId) async {
    try {
      final chunks = await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .collection('media_chunks')
          .get();
      for (final doc in chunks.docs) {
        await doc.reference.delete();
      }
    } catch (_) {}
  }

  void _initFirestoreSync() {
    try {
      // Realtime listener for Categories (read-only for storefront visitors)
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

      // Realtime listener for Products (read-only for storefront visitors)
      FirebaseFirestore.instance
          .collection('products')
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty || _cloudReady) {
          final rawList = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data()))
              .toList();
          _products = _sortProducts(rawList.map(_hydrateProductSync).toList());
          _saveToStorage();
          notifyListeners();
          _hydrateProductsAsync(rawList);
        }
      }, onError: (e) {
        debugPrint('Firestore products stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore sync initialization error: $e');
    }
  }

  /// Runs one-time Firestore seeding or schema migrations strictly after
  /// an authorized admin signs in, so public visitors remain read-only.
  Future<void> runAdminMigrations() async {
    if (Firebase.apps.isEmpty || !AdminAuthService.instance.isAuthorized) {
      return;
    }
    _cloudReady = await _seedFirestoreIfEmpty();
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
        await FirebaseFirestore.instance
            .collection('catalog_migrations')
            .doc('ac_thulth_musallah_v1')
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

      final musallahMigRef = FirebaseFirestore.instance
          .collection('catalog_migrations')
          .doc('ac_thulth_musallah_v1');
      final musallahMigSnap = await musallahMigRef.get();
      if (!musallahMigSnap.exists) {
        final musallah = FactoryData.getProductById('ac_thulth_musallah');
        if (musallah != null) {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance.collection('products').doc(musallah.id),
            musallah.toMap(),
          );
          batch.set(musallahMigRef, {'applied': true});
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

  String _mapFirestoreError(Object e) {
    if (e is FirebaseException && e.code == 'permission-denied') {
      return 'تم رفض العملية من خادم Firestore لعدم وجود صلاحية مدير معتمدة.';
    }
    return 'تم الحفظ محلياً، ولكن تعذرت المزامنة مع السحابة: $e';
  }

  String? _requireAdminWriteAccess() {
    if (Firebase.apps.isNotEmpty && !AdminAuthService.instance.isAuthorized) {
      return 'غير مصرح: يجب تسجيل الدخول بحساب مدير معتمد لإجراء التعديلات.';
    }
    return null;
  }

  Future<String?> _syncDoc(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    if (Firebase.apps.isEmpty) return null;
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    try {
      await FirebaseFirestore.instance
          .collection(collection)
          .doc(docId)
          .set(data, merge ? SetOptions(merge: true) : null);
      return null;
    } catch (e) {
      debugPrint('Firestore $collection/$docId sync error: $e');
      return _mapFirestoreError(e);
    }
  }

  Future<String?> addCategory(CategoryModel category) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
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
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) return null;

    _categories[index] = category;
    await _saveToStorage();
    notifyListeners();

    return _syncDoc('categories', category.id, category.toMap(), merge: true);
  }

  Future<String?> deleteCategory(String categoryId) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final removedProducts =
        _products.where((p) => p.categoryId == categoryId).toList();
    _categories.removeWhere((c) => c.id == categoryId);
    _products.removeWhere((p) => p.categoryId == categoryId);
    await _saveToStorage();
    notifyListeners();

    if (Firebase.apps.isEmpty) return null;

    // Sync deletion to Cloud Firestore
    try {
      await FirebaseFirestore.instance
          .collection('categories')
          .doc(categoryId)
          .delete();
      for (final prod in removedProducts) {
        await _deleteProductMediaChunks(prod.id);
        await FirebaseFirestore.instance
            .collection('products')
            .doc(prod.id)
            .delete();
      }
      return null;
    } catch (e) {
      debugPrint('Firestore deleteCategory error: $e');
      return _mapFirestoreError(e);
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
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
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

    return _syncProductWithMedia(newProduct);
  }

  Future<String?> updateProduct(ProductModel product) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return null;

    _products[index] = product;
    await _saveToStorage();
    notifyListeners();

    return _syncProductWithMedia(product, merge: true);
  }

  Future<String?> deleteProduct(String productId) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final prod = getProductById(productId);
    if (prod == null) return null;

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
        await updateCategory(_categories[catIndex]);
      }
    }

    await _saveToStorage();
    notifyListeners();

    if (Firebase.apps.isEmpty) return null;

    // Sync deletion to Cloud Firestore
    try {
      await _deleteProductMediaChunks(productId);
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .delete();
      return null;
    } catch (e) {
      debugPrint('Firestore deleteProduct error: $e');
      return _mapFirestoreError(e);
    }
  }

  Future<String?> resetToDefaults() async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    _categories = List.from(FactoryData.categories);
    _products = List.from(FactoryData.products);
    await _saveToStorage();
    notifyListeners();

    if (Firebase.apps.isEmpty) return null;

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
      return null;
    } catch (e) {
      debugPrint('Firestore reset error: $e');
      return _mapFirestoreError(e);
    }
  }
}
