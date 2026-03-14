import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/listing_model.dart';
import '../services/firestore_service.dart';

class ListingsProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  // All listings from Firestore
  List<ListingModel> _allListings = [];

  // What the user typed in the search box
  String _searchQuery = '';

  // Which category is selected
  String _selectedCategory = 'All';

  // Loading and error states
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;

  // ── FILTERED LISTINGS ────────────────────────────────
  // This automatically filters whenever search or category changes
  List<ListingModel> get filteredListings {
    List<ListingModel> listings = _allListings;

    // Filter by category
    if (_selectedCategory != 'All') {
      listings = listings
          .where((l) => l.category == _selectedCategory)
          .toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      listings = listings
          .where((l) =>
              l.name
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              l.address
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return listings;
  }

  // ── LISTEN TO ALL LISTINGS ───────────────────────────
  void listenToListings() {
    _service.getListings().listen((listings) {
      _allListings = listings;
      notifyListeners();
    });
  }

  // My listings list
  List<ListingModel> _myListings = [];
  List<ListingModel> get allListings => _allListings;
  List<ListingModel> get myListings => _myListings;

  // ── LISTEN TO MY LISTINGS ────────────────────────────
  void listenToMyListings(String userId) {
    _service.getMyListings(userId).listen((listings) {
      _myListings = listings;
      notifyListeners();
    });
  }

  // ── SEARCH ───────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ── CATEGORY FILTER ──────────────────────────────────
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ── CREATE ───────────────────────────────────────────
  Future<bool> createListing(ListingModel listing) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _service.createListing(listing);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── UPDATE ───────────────────────────────────────────
  Future<bool> updateListing(ListingModel listing) async {
    try {
      await _service.updateListing(listing);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── DELETE ───────────────────────────────────────────
  Future<bool> deleteListing(String id) async {
    try {
      await _service.deleteListing(id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}