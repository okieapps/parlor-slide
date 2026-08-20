import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PSPurchaseService {
  static final InAppPurchase _iap = InAppPurchase.instance;
  static StreamSubscription<List<PurchaseDetails>>? _sub;
  static bool _initialized = false;

  static const Set<String> _productIds = {
    'com.parlorslide.app.study.monthly',
    'com.parlorslide.app.chaise.monthly',
    'com.parlorslide.app.glance',
    'com.parlorslide.app.raisedglass',
    'com.parlorslide.app.nod',
    'com.parlorslide.app.roomentrygift',
    'com.parlorslide.app.bundle.starter',
    'com.parlorslide.app.bundle.nods',
    'com.parlorslide.app.bundle.host',
  };

  static final Map<String, ProductDetails> _products = {};
  static String _userTier = 'parlor'; // 'parlor' | 'study' | 'chaise'

  // Consumable balances
  static int glances      = 0;
  static int raisedGlasses = 0;
  static int nods         = 0;
  static int roomGifts    = 0;

  static String get userTier => _userTier;
  static bool get hasStudy  => _userTier == 'study' || _userTier == 'chaise';
  static bool get hasChaise => _userTier == 'chaise';

  // Grant full access to app reviewers
  static void grantReviewerAccess() {
    _userTier = 'chaise';
    glances = 10;
    raisedGlasses = 10;
    nods = 10;
    roomGifts = 5;
  }

  // ── Initialize ──────────────────────────────────────────────────────────────
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final available = await _iap.isAvailable();
    if (!available) return;

    // Listen to purchase updates
    _sub = _iap.purchaseStream.listen(_onPurchaseUpdate, onError: (e) {
      debugPrint('IAP stream error: $e');
    });

    // Load products
    final response = await _iap.queryProductDetails(_productIds);
    for (final p in response.productDetails) {
      _products[p.id] = p;
    }

    // Restore user state from Firestore
    await _loadUserTier();
    await _loadConsumables();
  }

  // ── Dispose ─────────────────────────────────────────────────────────────────
  static void dispose() {
    _sub?.cancel();
    _initialized = false;
  }

  // ── Get product ─────────────────────────────────────────────────────────────
  static ProductDetails? product(String id) => _products[id];

  static String priceFor(String id, String fallback) =>
      _products[id]?.price ?? fallback;

  // ── Purchase ────────────────────────────────────────────────────────────────
  static Future<bool> purchase(String productId) async {
    final p = _products[productId];
    if (p == null) return false;

    final param = PurchaseParam(productDetails: p);
    final isSubscription = productId.contains('monthly');

    try {
      if (isSubscription) {
        return await _iap.buyNonConsumable(purchaseParam: param);
      } else {
        return await _iap.buyConsumable(purchaseParam: param);
      }
    } catch (e) {
      debugPrint('Purchase error: $e');
      return false;
    }
  }

  // ── Restore purchases ────────────────────────────────────────────────────────
  static Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  // ── Handle purchase updates ──────────────────────────────────────────────────
  static Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _deliverProduct(purchase);
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
      } else if (purchase.status == PurchaseStatus.error) {
        debugPrint('Purchase error: ${purchase.error}');
      }
    }
  }

  // ── Deliver product ──────────────────────────────────────────────────────────
  static Future<void> _deliverProduct(PurchaseDetails purchase) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final id = purchase.productID;
    final db = FirebaseFirestore.instance;

    if (id == 'com.parlorslide.app.study.monthly') {
      _userTier = 'study';
      await db.collection('users').doc(uid).update({'roomTier': 'study'});
    } else if (id == 'com.parlorslide.app.chaise.monthly') {
      _userTier = 'chaise';
      await db.collection('users').doc(uid).update({'roomTier': 'chaise'});
    } else {
      // Consumables — increment balance
      final Map<String, dynamic> updates = {};
      if (id == 'com.parlorslide.app.glance') {
        glances++; updates['glances'] = FieldValue.increment(1);
      } else if (id == 'com.parlorslide.app.raisedglass') {
        raisedGlasses++; updates['raisedGlasses'] = FieldValue.increment(1);
      } else if (id == 'com.parlorslide.app.nod') {
        nods++; updates['nods'] = FieldValue.increment(1);
      } else if (id == 'com.parlorslide.app.roomentrygift') {
        roomGifts++; updates['roomGifts'] = FieldValue.increment(1);
      } else if (id == 'com.parlorslide.app.bundle.starter') {
        glances += 3; raisedGlasses += 2;
        updates['glances'] = FieldValue.increment(3);
        updates['raisedGlasses'] = FieldValue.increment(2);
      } else if (id == 'com.parlorslide.app.bundle.nods') {
        nods += 5; updates['nods'] = FieldValue.increment(5);
      } else if (id == 'com.parlorslide.app.bundle.host') {
        roomGifts += 3; updates['roomGifts'] = FieldValue.increment(3);
      }
      if (updates.isNotEmpty) {
        await db.collection('users').doc(uid)
            .collection('consumables').doc('balance').set(updates, SetOptions(merge: true));
      }
    }
  }

  // ── Use a consumable ─────────────────────────────────────────────────────────
  static Future<bool> useConsumable(String type) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    int balance = 0;
    String field = '';
    switch (type) {
      case 'glance':       balance = glances;       field = 'glances'; break;
      case 'raisedGlass':  balance = raisedGlasses;  field = 'raisedGlasses'; break;
      case 'nod':          balance = nods;           field = 'nods'; break;
      case 'roomGift':     balance = roomGifts;      field = 'roomGifts'; break;
    }

    if (balance <= 0) return false;

    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('consumables').doc('balance')
        .update({field: FieldValue.increment(-1)});

    switch (type) {
      case 'glance':      glances--; break;
      case 'raisedGlass': raisedGlasses--; break;
      case 'nod':         nods--; break;
      case 'roomGift':    roomGifts--; break;
    }
    return true;
  }

  // ── Load from Firestore ──────────────────────────────────────────────────────
  static Future<void> _loadUserTier() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    _userTier = doc.data()?['roomTier'] ?? 'parlor';
  }

  static Future<void> _loadConsumables() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('consumables').doc('balance').get();
    if (doc.exists) {
      final d = doc.data()!;
      glances       = (d['glances'] as num?)?.toInt() ?? 0;
      raisedGlasses = (d['raisedGlasses'] as num?)?.toInt() ?? 0;
      nods          = (d['nods'] as num?)?.toInt() ?? 0;
      roomGifts     = (d['roomGifts'] as num?)?.toInt() ?? 0;
    }
  }
}
