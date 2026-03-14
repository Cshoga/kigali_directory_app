import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing_model.dart';

class FirestoreService {
  // Our connection to Firestore
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // The name of our collection in Firestore
  final String _collection = 'listings';

  // ── GET ALL LISTINGS (real-time stream) ──────────────
  // Every time data changes in Firestore, this automatically
  // sends the new list to whoever is listening
  Stream<List<ListingModel>> getListings() {
    return _db
        .collection(_collection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ListingModel.fromFirestore(doc))
            .toList());
  }

  // ── GET ONLY MY LISTINGS (real-time stream) ──────────
  Stream<List<ListingModel>> getMyListings(String userId) {
    return _db
        .collection(_collection)
        .where('createdBy', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ListingModel.fromFirestore(doc))
            .toList());
  }

  // ── CREATE a new listing ─────────────────────────────
  Future<void> createListing(ListingModel listing) async {
    await _db.collection(_collection).add(listing.toFirestore());
  }

  // ── UPDATE an existing listing ───────────────────────
  Future<void> updateListing(ListingModel listing) async {
    await _db
        .collection(_collection)
        .doc(listing.id)
        .update(listing.toFirestore());
  }

  // ── DELETE a listing ─────────────────────────────────
  Future<void> deleteListing(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}