import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_assets.dart';
import '../mock_data/factory_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/site_content_model.dart';
import '../models/subcategory_model.dart';
import 'admin_session_bridge.dart';
import 'firestore_persistence_helper.dart';
import 'image_upload_codec.dart';
import 'site_content_service.dart';

class CatalogService extends ChangeNotifier {
  static final CatalogService _instance = CatalogService._internal();
  static CatalogService get instance => _instance;

  CatalogService._internal();

  static const String _categoriesKey = 'alsadeeq_categories_v6';
  static const String _subcategoriesKey = 'alsadeeq_subcategories_v1';
  static const String _productsKey = 'alsadeeq_products_v4';

  static const Set<String> coreCategoryIds = {
    'air_conditioners',
    'large_air_conditioners',
    'refrigerators',
    'boxes',
    'electrical_industries',
    'cable_trays',
  };

  static bool isCoreCategory(String id) => coreCategoryIds.contains(id);

  List<CategoryModel> _categories = [];
  List<SubcategoryModel> _subcategories = [];
  List<ProductModel> _products = [];
  bool _isInitialized = false;
  Future<void> Function(List<ContentRevisionModel> revisions)?
      _debugBatchCommitOverride;

  @visibleForTesting
  void debugSetBatchCommitOverride(
    Future<void> Function(List<ContentRevisionModel> revisions)? handler,
  ) {
    _debugBatchCommitOverride = handler;
  }

  bool get isInitialized => _isInitialized;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<CategoryModel> get visibleCategories =>
      List.unmodifiable(_categories.where((c) => c.isVisible));
  List<SubcategoryModel> get subcategories => List.unmodifiable(_subcategories);
  List<ProductModel> get products => List.unmodifiable(_products);

  List<SubcategoryModel> getSubcategoriesByCategory(
    String categoryId, {
    bool visibleOnly = false,
  }) {
    return _subcategories
        .where(
          (s) =>
              s.parentCategoryId == categoryId && (!visibleOnly || s.isVisible),
        )
        .toList();
  }

  SubcategoryModel? getSubcategoryById(String id) {
    for (final s in _subcategories) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<ProductModel> getProductsBySubcategory(String subcategoryId) {
    return _products.where((p) => p.subcategoryId == subcategoryId).toList();
  }

  void seedDefaultsSync() {
    if (_categories.isEmpty) {
      _categories = _sortCategories(List.from(FactoryData.categories));
    }
    if (_products.isEmpty) {
      _products = List.from(FactoryData.products);
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Instant Local Cache Load (Fast First Paint)
    try {
      final prefs = await SharedPreferences.getInstance();
      final catJson = prefs.getString(_categoriesKey);
      final subJson = prefs.getString(_subcategoriesKey);
      final prodJson = prefs.getString(_productsKey);

      if (catJson != null && catJson.isNotEmpty) {
        final List decoded = jsonDecode(catJson);
        _categories = _sortCategories(
          decoded
              .map((e) => CategoryModel.fromMap(Map<String, dynamic>.from(e)))
              .toList(),
        );
      } else {
        _categories = _sortCategories(List.from(FactoryData.categories));
      }

      if (subJson != null && subJson.isNotEmpty) {
        final List decoded = jsonDecode(subJson);
        _subcategories = _sortSubcategories(
          decoded
              .map(
                (e) => SubcategoryModel.fromMap(Map<String, dynamic>.from(e)),
              )
              .toList(),
        );
      } else {
        _subcategories = [];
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
      _subcategories = [];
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
      final sa = a.sortOrder > 0 ? a.sortOrder : (1000 + (orderMap[a.id] ?? 999));
      final sb = b.sortOrder > 0 ? b.sortOrder : (1000 + (orderMap[b.id] ?? 999));
      if (sa != sb) return sa.compareTo(sb);
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<SubcategoryModel> _sortSubcategories(List<SubcategoryModel> list) {
    final sorted = List<SubcategoryModel>.from(list);
    sorted.sort((a, b) {
      final parentCmp = a.parentCategoryId.compareTo(b.parentCategoryId);
      if (parentCmp != 0) return parentCmp;
      if (a.sortOrder != b.sortOrder) return a.sortOrder.compareTo(b.sortOrder);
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
  bool _productsStreamStarted = false;
  final Set<String> _categoryProductStreams = <String>{};
  final Set<String> _productDocStreams = <String>{};
  String? _requestedCategoryHydration;
  final Set<String> _requestedProductHydrations = <String>{};
  static const String _chunkPrefix = 'fs_media://';
  static const int _maxInlineMediaChars = 360000;
  final Map<String, String> _resolvedMediaCache = <String, String>{};
  final Map<String, String> _globalChunkCache = <String, String>{};
  final Map<String, String> _resolvedToToken = <String, String>{};
  final Set<String> _missingGlobalChunks = <String>{};
  final Map<String, Future<void>> _inFlightProductHydrations =
      <String, Future<void>>{};
  final Map<String, Future<void>> _inFlightTokenHydrations =
      <String, Future<void>>{};

  String _resolveTokenSync(String productId, String raw) {
    if (!raw.startsWith(_chunkPrefix)) return raw;
    final chunkId = raw.substring(_chunkPrefix.length);
    return _resolvedMediaCache['$productId/$chunkId'] ??
        _globalChunkCache[chunkId] ??
        '';
  }

  /// Returns the cached resolved data URI for a `fs_media://` token if loaded.
  String resolveTokenIfCached(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith(_chunkPrefix)) return trimmed;
    final chunkId = trimmed.substring(_chunkPrefix.length);
    return _globalChunkCache[chunkId] ?? trimmed;
  }

  /// Returns true when a `fs_media://` token has already been checked against
  /// Firestore `media_chunks` and is genuinely absent, avoiding infinite spinners.
  bool isMediaTokenMissing(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith(_chunkPrefix)) return false;
    final chunkId = trimmed.substring(_chunkPrefix.length);
    if (_globalChunkCache.containsKey(chunkId)) return false;
    return _missingGlobalChunks.contains(chunkId);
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
    return p.copyWith(
      imageUrl: resolvedMain,
      galleryImages: resolvedGallery,
    );
  }

  void _mergeScopedProducts(
    List<ProductModel> incoming, {
    String? categoryId,
    String? productId,
  }) {
    final Map<String, ProductModel> byId = {
      for (final p in _products) p.id: p,
    };
    if (categoryId != null) {
      final incomingIds = incoming.map((p) => p.id).toSet();
      byId.removeWhere(
        (id, existing) =>
            existing.categoryId == categoryId && !incomingIds.contains(id),
      );
    }
    for (final raw in incoming) {
      byId[raw.id] = _hydrateProductSync(raw);
    }
    _products = _sortProducts(byId.values.toList());
    _saveToStorage();
    notifyListeners();
    if (categoryId != null && _requestedCategoryHydration == categoryId) {
      ensureCategoryCoversHydrated(categoryId);
    }
    if (productId != null && _requestedProductHydrations.contains(productId)) {
      _hydrateProductIfPresent(productId);
    }
  }

  /// Attaches a scoped Firestore listener for one category's products so
  /// browsing a category never downloads unrelated categories' documents.
  Future<void> ensureCategoryProductsLoaded(String categoryId) async {
    if (Firebase.apps.isEmpty ||
        _productsStreamStarted ||
        _categoryProductStreams.contains(categoryId)) {
      return;
    }
    _categoryProductStreams.add(categoryId);
    try {
      FirebaseFirestore.instance
          .collection('products')
          .where('categoryId', isEqualTo: categoryId)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty || _cloudReady) {
          final rawList = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data()))
              .toList();
          _mergeScopedProducts(rawList, categoryId: categoryId);
        }
      }, onError: (e) {
        debugPrint('Firestore category($categoryId) stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore category($categoryId) lazy init error: $e');
    }
  }

  /// Attaches a single-document Firestore listener for one product so direct
  /// product links and details views never download the full catalog.
  Future<void> ensureSingleProductLoaded(String productId) async {
    if (Firebase.apps.isEmpty ||
        _productsStreamStarted ||
        _productDocStreams.contains(productId)) {
      return;
    }
    _productDocStreams.add(productId);
    try {
      FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .snapshots()
          .listen((doc) {
        final data = doc.data();
        if (doc.exists && data != null) {
          _mergeScopedProducts(
            [ProductModel.fromMap(data)],
            productId: productId,
          );
        }
      }, onError: (e) {
        debugPrint('Firestore product($productId) stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore product($productId) lazy init error: $e');
    }
  }

  /// Attaches the full Firestore `products` stream when all products are needed
  /// (for example in the Admin Dashboard).
  Future<void> ensureProductsLoaded() async {
    if (Firebase.apps.isEmpty || _productsStreamStarted) return;
    _productsStreamStarted = true;
    try {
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
          if (_requestedCategoryHydration != null) {
            ensureCategoryCoversHydrated(_requestedCategoryHydration!);
          }
          for (final pid in _requestedProductHydrations.toList()) {
            ensureProductMediaHydrated(pid);
          }
        }
      }, onError: (e) {
        debugPrint('Firestore products stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore products lazy init error: $e');
    }
  }

  Future<void> _hydrateProductIfPresent(String productId) async {
    final p = getProductById(productId);
    if (p == null) return;
    await _hydrateSingleProduct(p);
  }

  Future<void> ensureCategoryCoversHydrated(String categoryId) async {
    _requestedCategoryHydration = categoryId;
    if (Firebase.apps.isEmpty) return;
    await ensureCategoryProductsLoaded(categoryId);
    final matching = getProductsByCategory(categoryId);
    if (matching.isEmpty) return;
    await Future.wait(
      matching
          .where(
            (p) =>
                p.imageUrl.startsWith(_chunkPrefix) &&
                !AppAssets.fastDisplayAssetFor(p.imageUrl)
                    .startsWith('assets/'),
          )
          .map((p) => ensureProductTokenHydrated(p.id, p.imageUrl)),
    );
  }

  Future<void> ensureAllProductsHydrated() async {
    if (Firebase.apps.isEmpty) return;
    await ensureProductsLoaded();
    await _hydrateProductsAsync(_products);
  }

  Future<void> ensureProductMediaHydrated(String productId) async {
    _requestedProductHydrations.add(productId);
    if (Firebase.apps.isEmpty) return;
    await ensureSingleProductLoaded(productId);
    await _hydrateProductIfPresent(productId);
  }

  Future<void> ensureProductTokenHydrated(
    String productId,
    String rawToken,
  ) {
    if (Firebase.apps.isEmpty || !rawToken.startsWith(_chunkPrefix)) {
      return Future.value();
    }
    final chunkId = rawToken.substring(_chunkPrefix.length);
    if (_resolvedMediaCache.containsKey('$productId/$chunkId') ||
        _globalChunkCache.containsKey(chunkId) ||
        _missingGlobalChunks.contains(chunkId)) {
      return Future.value();
    }
    final key = '$productId/$chunkId';
    final existing = _inFlightTokenHydrations[key];
    if (existing != null) return existing;

    final future = _fetchSingleChunkToken(productId, chunkId).whenComplete(() {
      _inFlightTokenHydrations.remove(key);
    });
    _inFlightTokenHydrations[key] = future;
    return future;
  }

  Future<void> _fetchSingleChunkToken(String productId, String chunkId) async {
    try {
      final col = FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .collection('media_chunks');
      final docSnap = await getDocCacheFirst(col.doc(chunkId));
      final map = docSnap.data();
      if (map == null) {
        _missingGlobalChunks.add(chunkId);
        notifyListeners();
        return;
      }

      final directData = map['data'];
      if (directData is String && directData.isNotEmpty) {
        _resolvedMediaCache['$productId/$chunkId'] = directData;
        _globalChunkCache.putIfAbsent(chunkId, () => directData);
        _resolvedToToken[directData] = '$_chunkPrefix$chunkId';
        _missingGlobalChunks.remove(chunkId);
        _products = _sortProducts(_products.map(_hydrateProductSync).toList());
        notifyListeners();
        return;
      }

      final rawParts = map['parts'];
      if (rawParts is List && rawParts.isNotEmpty) {
        final partIds = rawParts.whereType<String>().toList();
        final partSnaps = await Future.wait(
          partIds.map((id) => getDocCacheFirst(col.doc(id))),
        );
        final slices = <String>[];
        bool complete = true;
        for (final pSnap in partSnaps) {
          final slice = pSnap.data()?['data'];
          if (slice is! String || slice.isEmpty) {
            complete = false;
            break;
          }
          slices.add(slice);
        }
        if (complete) {
          final expectedLen =
              map['totalLength'] is int ? map['totalLength'] as int : null;
          final reassembled = MediaChunkCodec.reassembleLossless(
            slices,
            expectedLength: expectedLen,
          );
          if (reassembled != null) {
            _resolvedMediaCache['$productId/$chunkId'] = reassembled;
            _globalChunkCache.putIfAbsent(chunkId, () => reassembled);
            _resolvedToToken[reassembled] = '$_chunkPrefix$chunkId';
            _missingGlobalChunks.remove(chunkId);
            _products =
                _sortProducts(_products.map(_hydrateProductSync).toList());
            notifyListeners();
            return;
          }
        }
      }

      _missingGlobalChunks.add(chunkId);
      notifyListeners();
    } catch (e) {
      debugPrint('Firestore single chunk read notice for $productId/$chunkId: $e');
    }
  }

  Future<void> _hydrateSingleProduct(ProductModel p) {
    final existing = _inFlightProductHydrations[p.id];
    if (existing != null) return existing;

    final future = _hydrateSingleProductImpl(p).whenComplete(() {
      _inFlightProductHydrations.remove(p.id);
    });
    _inFlightProductHydrations[p.id] = future;
    return future;
  }

  Future<void> _hydrateSingleProductImpl(ProductModel p) async {
    final tokens = <String>{
      if (p.imageUrl.startsWith(_chunkPrefix))
        p.imageUrl.substring(_chunkPrefix.length),
      ...p.galleryImages
          .where((g) => g.startsWith(_chunkPrefix))
          .map((g) => g.substring(_chunkPrefix.length)),
    };
    final missing = tokens
        .where(
          (id) =>
              !_resolvedMediaCache.containsKey('${p.id}/$id') &&
              !_globalChunkCache.containsKey(id) &&
              !_missingGlobalChunks.contains(id),
        )
        .toList();
    if (missing.isEmpty) return;

    bool fetchedAny = false;
    try {
      final col = FirebaseFirestore.instance
          .collection('products')
          .doc(p.id)
          .collection('media_chunks');
      QuerySnapshot<Map<String, dynamic>>? snap;
      try {
        final cached = await col.get(const GetOptions(source: Source.cache));
        if (cached.docs.isNotEmpty) {
          snap = cached;
        }
      } catch (_) {}
      snap ??= await col.get();
      final Map<String, Map<String, dynamic>> docsById = {
        for (final doc in snap.docs) doc.id: doc.data(),
      };
      // If local cache missed any requested chunk token, fetch from server.
      if (missing.any((id) => !docsById.containsKey(id))) {
        final serverSnap = await col.get();
        for (final doc in serverSnap.docs) {
          docsById[doc.id] = doc.data();
        }
      }
      for (final entry in docsById.entries) {
        final map = entry.value;
        final directData = map['data'];
        if (directData is String &&
            directData.isNotEmpty &&
            map['partOf'] == null) {
          _resolvedMediaCache['${p.id}/${entry.key}'] = directData;
          _globalChunkCache.putIfAbsent(entry.key, () => directData);
          _resolvedToToken[directData] = '$_chunkPrefix${entry.key}';
          _missingGlobalChunks.remove(entry.key);
          fetchedAny = true;
          continue;
        }
        final rawParts = map['parts'];
        if (rawParts is List && rawParts.isNotEmpty) {
          final slices = <String>[];
          bool complete = true;
          for (final partId in rawParts.whereType<String>()) {
            final slice = docsById[partId]?['data'];
            if (slice is! String || slice.isEmpty) {
              complete = false;
              break;
            }
            slices.add(slice);
          }
          if (complete) {
            final expectedLen = map['totalLength'] is int
                ? map['totalLength'] as int
                : null;
            final reassembled = MediaChunkCodec.reassembleLossless(
              slices,
              expectedLength: expectedLen,
            );
            if (reassembled != null) {
              _resolvedMediaCache['${p.id}/${entry.key}'] = reassembled;
              _globalChunkCache.putIfAbsent(entry.key, () => reassembled);
              _resolvedToToken[reassembled] = '$_chunkPrefix${entry.key}';
              _missingGlobalChunks.remove(entry.key);
              fetchedAny = true;
            }
          }
        }
      }

      for (final id in missing) {
        if (!_resolvedMediaCache.containsKey('${p.id}/$id') &&
            !_globalChunkCache.containsKey(id)) {
          _missingGlobalChunks.add(id);
        }
      }
    } catch (e) {
      debugPrint('Firestore media_chunks read error for ${p.id}: $e');
    }

    if (fetchedAny) {
      // Progressive UI update as soon as this product's images arrive
      _products = _sortProducts(_products.map(_hydrateProductSync).toList());
      notifyListeners();
    }
  }

  Future<void> _hydrateProductsAsync(List<ProductModel> rawList) async {
    if (rawList.isEmpty) return;
    await Future.wait(rawList.map(_hydrateSingleProduct));
    _products = _sortProducts(_products.map(_hydrateProductSync).toList());
    await _saveToStorage();
    notifyListeners();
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
      final Map<String, Map<String, dynamic>> chunksToWrite =
          <String, Map<String, dynamic>>{};

      String encodeField(String value) {
        if (!value.startsWith('data:image')) return value;
        if (inlineChars + value.length <= _maxInlineMediaChars) {
          inlineChars += value.length;
          return value;
        }
        final chunkId = MediaChunkCodec.stableChunkId('p', value);
        usedChunkIds.add(chunkId);
        if (value.length <= MediaChunkCodec.safeSingleDocChars) {
          chunksToWrite[chunkId] = {'data': value};
        } else {
          final parts = MediaChunkCodec.splitLossless(value);
          final partIds = <String>[];
          for (int i = 0; i < parts.length; i++) {
            final partId = '${chunkId}_p$i';
            partIds.add(partId);
            usedChunkIds.add(partId);
            chunksToWrite[partId] = {
              'data': parts[i],
              'partOf': chunkId,
              'index': i,
            };
          }
          chunksToWrite[chunkId] = {
            'parts': partIds,
            'totalLength': value.length,
          };
        }
        _resolvedMediaCache['${product.id}/$chunkId'] = value;
        return '$_chunkPrefix$chunkId';
      }

      final cloudMain = encodeField(product.imageUrl);
      final cloudGallery = product.galleryImages.map(encodeField).toList();

      // Upload overflow media chunks first so readers never see dangling tokens
      final chunksCol = prodRef.collection('media_chunks');
      for (final entry in chunksToWrite.entries) {
        await chunksCol.doc(entry.key).set(entry.value);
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

      final cloudProduct = product.copyWith(
        imageUrl: cloudMain,
        galleryImages: cloudGallery,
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

      // Realtime listener for Subcategories (read-only for visitors)
      FirebaseFirestore.instance
          .collection('subcategories')
          .snapshots()
          .listen((snapshot) {
        _subcategories = _sortSubcategories(
          snapshot.docs
              .map((doc) => SubcategoryModel.fromMap(doc.data()))
              .toList(),
        );
        _saveToStorage();
        notifyListeners();
      }, onError: (e) {
        debugPrint('Firestore subcategories stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore sync initialization error: $e');
    }
  }

  /// Runs one-time Firestore seeding or schema migrations strictly after
  /// an authorized admin signs in, so public visitors remain read-only.
  Future<void> runAdminMigrations() async {
    if (Firebase.apps.isEmpty || !AdminSessionBridge.isAuthorized) {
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

  String _dehydrateValueForStorage(String value) {
    if (value.length <= 120000) return value;
    return _resolvedToToken[value] ?? value;
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final catJson = jsonEncode(_categories.map((c) => c.toMap()).toList());
      final subJson = jsonEncode(_subcategories.map((s) => s.toMap()).toList());
      final compactProducts = _products.map((p) {
        if (_resolvedToToken.isEmpty) return p.toMap();
        return p
            .copyWith(
              imageUrl: _dehydrateValueForStorage(p.imageUrl),
              galleryImages: p.galleryImages
                  .map(_dehydrateValueForStorage)
                  .toList(),
            )
            .toMap();
      }).toList();
      final prodJson = jsonEncode(compactProducts);

      await prefs.setString(_categoriesKey, catJson);
      await prefs.setString(_subcategoriesKey, subJson);
      if (prodJson.length <= 2000000) {
        await prefs.setString(_productsKey, prodJson);
      }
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
    return 'تعذر الحفظ والمزامنة مع السحابة، لم يتم اعتماد التعديل: $e';
  }

  String? _requireAdminWriteAccess() {
    if (Firebase.apps.isNotEmpty && !AdminSessionBridge.isAuthorized) {
      return 'غير مصرح: يجب تسجيل الدخول بحساب مدير معتمد لإجراء التعديلات.';
    }
    return null;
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
      sortOrder: category.sortOrder > 0
          ? category.sortOrder
          : (_categories.length + 1),
      isVisible: category.isVisible,
    );

    final rev = SiteContentService.instance.buildRevision(
      targetType: 'category',
      targetKey: newCat.id,
      pageId: 'category_page',
      pageName: 'إضافة قسم رئيسي • ${newCat.title}',
      beforeValue: '',
      afterValue: jsonEncode(newCat.toMap()),
    );

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!([rev]);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance.collection('categories').doc(newCat.id),
            newCat.toMap(),
          );
          batch.set(
            FirebaseFirestore.instance
                .collection('content_revisions')
                .doc(rev.id),
            rev.toMap(),
          );
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    _categories = _sortCategories([..._categories, newCat]);
    await _saveToStorage();
    await SiteContentService.instance.prependRevisionsLocally([rev]);
    notifyListeners();
    return null;
  }

  Future<String?> updateCategory(
    CategoryModel category, {
    bool recordRevision = true,
  }) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) return null;

    final previous = _categories[index];
    final rev = recordRevision
        ? SiteContentService.instance.buildRevision(
            targetType: 'category',
            targetKey: category.id,
            pageId: 'category_page',
            pageName: 'قسم رئيسي • ${category.title}',
            beforeValue: jsonEncode(previous.toMap()),
            afterValue: jsonEncode(category.toMap()),
          )
        : null;

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!(rev != null ? [rev] : []);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance.collection('categories').doc(category.id),
            category.toMap(),
            SetOptions(merge: true),
          );
          if (rev != null && rev.beforeValue != rev.afterValue) {
            batch.set(
              FirebaseFirestore.instance
                  .collection('content_revisions')
                  .doc(rev.id),
              rev.toMap(),
            );
          }
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    _categories[index] = category;
    _categories = _sortCategories(_categories);
    await _saveToStorage();
    if (rev != null && rev.beforeValue != rev.afterValue) {
      await SiteContentService.instance.prependRevisionsLocally([rev]);
    }
    notifyListeners();
    return null;
  }

  Future<String?> toggleCategoryVisibility(String categoryId) async {
    final cat = getCategoryById(categoryId);
    if (cat == null) return null;
    return updateCategory(cat.copyWith(isVisible: !cat.isVisible));
  }

  Future<String?> moveCategoryOrder(String categoryId, int delta) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;

    final current = _sortCategories(_categories);
    final idx = current.indexWhere((c) => c.id == categoryId);
    if (idx == -1) return null;
    final targetIdx = idx + delta;
    if (targetIdx < 0 || targetIdx >= current.length) return null;

    final beforeOrder = [
      for (final c in current) {'id': c.id, 'sortOrder': c.sortOrder},
    ];
    final item = current.removeAt(idx);
    current.insert(targetIdx, item);

    final updated = <CategoryModel>[
      for (int i = 0; i < current.length; i++)
        current[i].copyWith(sortOrder: i + 1),
    ];
    final afterOrder = [
      for (final c in updated) {'id': c.id, 'sortOrder': c.sortOrder},
    ];
    final rev = SiteContentService.instance.buildRevision(
      targetType: 'category_order',
      targetKey: categoryId,
      pageId: 'category_page',
      pageName: 'إعادة ترتيب الأقسام الرئيسية',
      beforeValue: jsonEncode(beforeOrder),
      afterValue: jsonEncode(afterOrder),
    );

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!([rev]);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          for (final cat in updated) {
            batch.set(
              FirebaseFirestore.instance.collection('categories').doc(cat.id),
              {'sortOrder': cat.sortOrder},
              SetOptions(merge: true),
            );
          }
          batch.set(
            FirebaseFirestore.instance
                .collection('content_revisions')
                .doc(rev.id),
            rev.toMap(),
          );
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    _categories = updated;
    await _saveToStorage();
    await SiteContentService.instance.prependRevisionsLocally([rev]);
    notifyListeners();
    return null;
  }

  // --- Subcategory Operations ---

  Future<String?> addSubcategory(SubcategoryModel sub) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;

    String uniqueId = sub.id.trim();
    if (uniqueId.isEmpty) {
      uniqueId = 'sub_${DateTime.now().millisecondsSinceEpoch}';
    }
    if (_subcategories.any((s) => s.id == uniqueId)) {
      uniqueId = '${uniqueId}_${DateTime.now().millisecondsSinceEpoch}';
    }

    final siblings = getSubcategoriesByCategory(sub.parentCategoryId);
    final newSub = sub.copyWith(
      id: uniqueId,
      sortOrder: sub.sortOrder > 0 ? sub.sortOrder : (siblings.length + 1),
    );

    final rev = SiteContentService.instance.buildRevision(
      targetType: 'subcategory',
      targetKey: newSub.id,
      pageId: 'category_page',
      pageName: 'إضافة قسم فرعي • ${newSub.title}',
      beforeValue: '',
      afterValue: jsonEncode(newSub.toMap()),
    );

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!([rev]);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance
                .collection('subcategories')
                .doc(newSub.id),
            newSub.toMap(),
          );
          batch.set(
            FirebaseFirestore.instance
                .collection('content_revisions')
                .doc(rev.id),
            rev.toMap(),
          );
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    _subcategories = _sortSubcategories([..._subcategories, newSub]);
    await _saveToStorage();
    await SiteContentService.instance.prependRevisionsLocally([rev]);
    notifyListeners();
    return null;
  }

  Future<String?> updateSubcategory(
    SubcategoryModel sub, {
    bool recordRevision = true,
  }) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final idx = _subcategories.indexWhere((s) => s.id == sub.id);
    if (idx == -1) return null;

    final previous = _subcategories[idx];
    final rev = recordRevision
        ? SiteContentService.instance.buildRevision(
            targetType: 'subcategory',
            targetKey: sub.id,
            pageId: 'category_page',
            pageName: 'قسم فرعي • ${sub.title}',
            beforeValue: jsonEncode(previous.toMap()),
            afterValue: jsonEncode(sub.toMap()),
          )
        : null;

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!(rev != null ? [rev] : []);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance.collection('subcategories').doc(sub.id),
            sub.toMap(),
            SetOptions(merge: true),
          );
          if (rev != null && rev.beforeValue != rev.afterValue) {
            batch.set(
              FirebaseFirestore.instance
                  .collection('content_revisions')
                  .doc(rev.id),
              rev.toMap(),
            );
          }
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    _subcategories[idx] = sub;
    _subcategories = _sortSubcategories(_subcategories);
    await _saveToStorage();
    if (rev != null && rev.beforeValue != rev.afterValue) {
      await SiteContentService.instance.prependRevisionsLocally([rev]);
    }
    notifyListeners();
    return null;
  }

  Future<String?> toggleSubcategoryVisibility(String subId) async {
    final sub = getSubcategoryById(subId);
    if (sub == null) return null;
    return updateSubcategory(sub.copyWith(isVisible: !sub.isVisible));
  }

  Future<String?> moveSubcategoryOrder(String subId, int delta) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final target = getSubcategoryById(subId);
    if (target == null) return null;

    final siblings = getSubcategoriesByCategory(target.parentCategoryId);
    final idx = siblings.indexWhere((s) => s.id == subId);
    if (idx == -1) return null;
    final nextIdx = idx + delta;
    if (nextIdx < 0 || nextIdx >= siblings.length) return null;

    final item = siblings.removeAt(idx);
    siblings.insert(nextIdx, item);

    final updatedSiblings = <SubcategoryModel>[
      for (int i = 0; i < siblings.length; i++)
        siblings[i].copyWith(sortOrder: i + 1),
    ];

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!([]);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          for (final s in updatedSiblings) {
            batch.set(
              FirebaseFirestore.instance.collection('subcategories').doc(s.id),
              {'sortOrder': s.sortOrder},
              SetOptions(merge: true),
            );
          }
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    for (final updated in updatedSiblings) {
      final globalIdx = _subcategories.indexWhere((s) => s.id == updated.id);
      if (globalIdx != -1) {
        _subcategories[globalIdx] = updated;
      }
    }
    _subcategories = _sortSubcategories(_subcategories);
    await _saveToStorage();
    notifyListeners();
    return null;
  }

  /// Moves a subcategory to a different parent main category while preserving
  /// and updating the parent categoryId of all linked products atomically.
  Future<String?> moveSubcategoryToParent(
    String subId,
    String targetCategoryId,
  ) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final sub = getSubcategoryById(subId);
    if (sub == null || sub.parentCategoryId == targetCategoryId) return null;
    if (getCategoryById(targetCategoryId) == null) {
      return 'القسم الرئيسي الهدف غير موجود.';
    }

    final previousSubJson = jsonEncode(sub.toMap());
    final targetSiblings = getSubcategoriesByCategory(targetCategoryId);
    final movedSub = sub.copyWith(
      parentCategoryId: targetCategoryId,
      sortOrder: targetSiblings.length + 1,
    );

    final nextSubcategories = List<SubcategoryModel>.from(_subcategories);
    final subIdx = nextSubcategories.indexWhere((s) => s.id == subId);
    nextSubcategories[subIdx] = movedSub;

    final nextProducts = List<ProductModel>.from(_products);
    final List<ProductModel> updatedProducts = [];
    for (int i = 0; i < nextProducts.length; i++) {
      if (nextProducts[i].subcategoryId == subId) {
        final nextProd = nextProducts[i].copyWith(categoryId: targetCategoryId);
        nextProducts[i] = nextProd;
        updatedProducts.add(nextProd);
      }
    }

    final nextCategories = List<CategoryModel>.from(_categories);
    final Map<String, int> updatedParentCounts = {};
    for (int i = 0; i < nextCategories.length; i++) {
      final cid = nextCategories[i].id;
      if (cid == sub.parentCategoryId || cid == targetCategoryId) {
        final count = nextProducts.where((p) => p.categoryId == cid).length;
        nextCategories[i] = nextCategories[i].copyWith(productCount: count);
        updatedParentCounts[cid] = count;
      }
    }

    final rev = SiteContentService.instance.buildRevision(
      targetType: 'subcategory',
      targetKey: movedSub.id,
      pageId: 'category_page',
      pageName: 'نقل قسم فرعي • ${movedSub.title}',
      beforeValue: previousSubJson,
      afterValue: jsonEncode(movedSub.toMap()),
    );

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (_debugBatchCommitOverride != null) {
          await _debugBatchCommitOverride!([rev]);
        } else {
          final batch = FirebaseFirestore.instance.batch();
          batch.set(
            FirebaseFirestore.instance
                .collection('subcategories')
                .doc(movedSub.id),
            movedSub.toMap(),
            SetOptions(merge: true),
          );
          for (final prod in updatedProducts) {
            batch.set(
              FirebaseFirestore.instance.collection('products').doc(prod.id),
              {'categoryId': targetCategoryId},
              SetOptions(merge: true),
            );
          }
          for (final entry in updatedParentCounts.entries) {
            batch.set(
              FirebaseFirestore.instance.collection('categories').doc(entry.key),
              {'productCount': entry.value},
              SetOptions(merge: true),
            );
          }
          batch.set(
            FirebaseFirestore.instance
                .collection('content_revisions')
                .doc(rev.id),
            rev.toMap(),
          );
          await batch.commit();
        }
      } catch (e) {
        return _mapFirestoreError(e);
      }
    }

    // Mutate memory & cache ONLY after atomic batch commit succeeds
    _subcategories = _sortSubcategories(nextSubcategories);
    _products = nextProducts;
    _categories = nextCategories;
    await _saveToStorage();
    await SiteContentService.instance.prependRevisionsLocally([rev]);
    notifyListeners();
    return null;
  }

  Future<String?> deleteSubcategory(String subId) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final sub = getSubcategoryById(subId);
    if (sub == null) return null;

    _subcategories.removeWhere((s) => s.id == subId);
    final List<ProductModel> detachedProducts = [];
    for (int i = 0; i < _products.length; i++) {
      if (_products[i].subcategoryId == subId) {
        final next = _products[i].copyWith(subcategoryId: '');
        _products[i] = next;
        detachedProducts.add(next);
      }
    }

    await _saveToStorage();
    notifyListeners();

    if (Firebase.apps.isEmpty) return null;
    try {
      final batch = FirebaseFirestore.instance.batch();
      batch.delete(
        FirebaseFirestore.instance.collection('subcategories').doc(subId),
      );
      for (final prod in detachedProducts) {
        batch.set(
          FirebaseFirestore.instance.collection('products').doc(prod.id),
          {'subcategoryId': ''},
          SetOptions(merge: true),
        );
      }
      await batch.commit();
      return null;
    } catch (e) {
      return _mapFirestoreError(e);
    }
  }

  Future<String?> restoreEntityRevision(ContentRevisionModel revision) async {
    if (revision.beforeValue.trim().isEmpty) {
      return 'لا توجد قيمة سابقة قابلة للاستعادة لهذا السجل.';
    }
    final decoded = jsonDecode(revision.beforeValue) as Map<String, dynamic>;
    if (revision.targetType == 'category') {
      return updateCategory(CategoryModel.fromMap(decoded));
    }
    if (revision.targetType == 'subcategory') {
      return updateSubcategory(SubcategoryModel.fromMap(decoded));
    }
    return 'نوع السجل غير مدعوم للاستعادة.';
  }

  Future<String?> deleteCategory(String categoryId) async {
    final authErr = _requireAdminWriteAccess();
    if (authErr != null) return authErr;
    final removedProducts =
        _products.where((p) => p.categoryId == categoryId).toList();
    final removedSubs =
        _subcategories.where((s) => s.parentCategoryId == categoryId).toList();
    _categories.removeWhere((c) => c.id == categoryId);
    _subcategories.removeWhere((s) => s.parentCategoryId == categoryId);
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
      for (final sub in removedSubs) {
        await FirebaseFirestore.instance
            .collection('subcategories')
            .doc(sub.id)
            .delete();
      }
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
      subcategoryId: product.subcategoryId,
    );

    _products.add(newProduct);

    // Update count in category
    final catIndex = _categories.indexWhere((c) => c.id == product.categoryId);
    if (catIndex != -1) {
      final oldCat = _categories[catIndex];
      _categories[catIndex] = oldCat.copyWith(
        productCount: oldCat.productCount + 1,
      );
      updateCategory(_categories[catIndex], recordRevision: false);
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
        _categories[catIndex] = oldCat.copyWith(
          productCount: oldCat.productCount - 1,
        );
        await updateCategory(_categories[catIndex], recordRevision: false);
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
