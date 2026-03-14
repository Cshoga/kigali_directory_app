import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/listings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/listing_model.dart';
import 'add_listing_screen.dart';
import 'detail_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ListingsProvider>().listenToListings();
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Hospital':
        return Colors.red;
      case 'Police Station':
        return Colors.blue;
      case 'Library':
        return Colors.purple;
      case 'Restaurant':
        return Colors.orange;
      case 'Café':
        return Colors.brown;
      case 'Park':
        return Colors.green;
      case 'Tourist Attraction':
        return Colors.amber;
      case 'Utility Office':
        return Colors.grey;
      default:
        return const Color(0xFF00A86B);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Hospital':
        return Icons.local_hospital;
      case 'Police Station':
        return Icons.local_police;
      case 'Library':
        return Icons.local_library;
      case 'Restaurant':
        return Icons.restaurant;
      case 'Café':
        return Icons.coffee;
      case 'Park':
        return Icons.park;
      case 'Tourist Attraction':
        return Icons.attractions;
      case 'Utility Office':
        return Icons.business;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingsProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        title: const Text(
          'Kigali Directory',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddListingScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [

          // ── Search Bar ────────────────────────────────
          Container(
            color: const Color(0xFF00A86B),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: listings.setSearchQuery,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search listings...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.white.withOpacity(0.7),
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ── Category Filter Chips ─────────────────────
          Container(
            color: Colors.white,
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              itemCount: kCategories.length,
              itemBuilder: (context, index) {
                final category = kCategories[index];
                final isSelected =
                    listings.selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      listings.setCategory(category);
                    },
                    selectedColor: const Color(0xFF00A86B),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.grey[700],
                      fontSize: 12,
                    ),
                    side: BorderSide.none,
                    backgroundColor: Colors.grey[100],
                    checkmarkColor: Colors.white,
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // ── Listings ──────────────────────────────────
          Expanded(
            child: listings.filteredListings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No listings found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search or category',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: listings.filteredListings.length,
                    itemBuilder: (context, index) {
                      final listing =
                          listings.filteredListings[index];
                      final color =
                          _categoryColor(listing.category);

                      // Wrap card in GestureDetector to
                      // navigate to detail screen on tap
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailScreen(listing: listing),
                            ),
                          );
                        },
                        child: Card(
                          margin:
                              const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [

                                // Category icon
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color:
                                        color.withOpacity(0.1),
                                    borderRadius:
                                        BorderRadius.circular(
                                            14),
                                  ),
                                  child: Icon(
                                    _categoryIcon(
                                        listing.category),
                                    color: color,
                                    size: 26,
                                  ),
                                ),

                                const SizedBox(width: 14),

                                // Listing info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        listing.name,
                                        style: const TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets
                                            .symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: color
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  8),
                                        ),
                                        child: Text(
                                          listing.category,
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 11,
                                            fontWeight:
                                                FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons
                                                .location_on_outlined,
                                            size: 13,
                                            color: Colors.grey[500],
                                          ),
                                          const SizedBox(width: 3),
                                          Expanded(
                                            child: Text(
                                              listing.address,
                                              style: TextStyle(
                                                color:
                                                    Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow
                                                  .ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey,
                                ),

                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

        ],
      ),
    );
  }
}