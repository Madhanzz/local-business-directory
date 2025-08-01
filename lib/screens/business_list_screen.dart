import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'business_details_screen.dart';
import '../models/business.dart';
import 'add_shop_screen.dart';

class BusinessListScreen extends StatefulWidget {
  const BusinessListScreen({Key? key}) : super(key: key);

  @override
  State<BusinessListScreen> createState() => _BusinessListScreenState();
}

class _BusinessListScreenState extends State<BusinessListScreen> {
  String selectedCategory = 'All';
  String searchText = '';
  double minRating = 0.0;
  late TextEditingController _searchController;
  Timer? _debounce;

  final List<String> categories = ['All', 'Restaurant', 'Salon', 'Gym'];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddShop() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddShopScreen()),
    );
    // No manual setState needed;
    // Firestore will update the stream and rebuild UI automatically.
  }

  Widget _buildBusinessImage(String imagePath) {
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (_, __, ___) => _buildErrorImage(),
      );
    } else if (imagePath.startsWith('/')) {
      return Image.file(
        File(imagePath),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildErrorImage(),
      );
    } else {
      return Image.asset(
        imagePath,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildErrorImage(),
      );
    }
  }

  Widget _buildErrorImage() {
    return Container(
      height: 160,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
    );
  }

  // Debounced search input handler
  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          searchText = value.trim();
          // We no longer track dailySuggestion as state, so no reset needed here
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Businesses'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            tooltip: 'Add New Shop',
            onPressed: _navigateToAddShop,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('businesses').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No businesses found.'));
          }

          final List<Business> businesses = snapshot.data!.docs
              .map((doc) =>
                  Business.fromMap(doc.data()! as Map<String, dynamic>, doc.id))
              .toList();

          // Apply filters
          final filteredBusinesses = businesses.where((b) {
            final matchesCategory =
                selectedCategory == 'All' || b.category == selectedCategory;
            final matchesSearch =
                b.name.toLowerCase().contains(searchText.toLowerCase());
            final matchesRating = b.averageRating >= minRating;
            return matchesCategory && matchesSearch && matchesRating;
          }).toList();

          // Compute daily suggestion locally (no setState)
          final Business? dailySuggestion = filteredBusinesses.isNotEmpty
              ? filteredBusinesses[Random().nextInt(filteredBusinesses.length)]
              : null;

          return Column(
            children: [
              if (dailySuggestion != null) _buildDailySuggestionCard(dailySuggestion),
              _buildSearchField(),
              _buildCategoryChips(),
              _buildRatingSlider(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredBusinesses.length,
                  itemBuilder: (context, index) {
                    final business = filteredBusinesses[index];
                    final imagePath = business.images.isNotEmpty
                        ? business.images[0]
                        : 'assets/images/salon2.jpeg';

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 4,
                      color: Colors.grey[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _buildBusinessImage(imagePath),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              business.name,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(child: Text(business.location)),
                                const Icon(Icons.star, size: 16, color: Colors.orange),
                                const SizedBox(width: 4),
                                Text(
                                    '${business.averageRating.toStringAsFixed(1)} (${business.ratingsCount})'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            BusinessDetailsScreen(business: business)),
                                  );
                                },
                                icon: const Icon(Icons.arrow_forward),
                                label: const Text('Discover'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDailySuggestionCard(Business suggestion) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        elevation: 3,
        color: const Color(0xFFFFE0B2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: const Icon(Icons.lightbulb, color: Colors.deepOrange, size: 28),
          title: Text(
            suggestion.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.brown[900],
            ),
          ),
          subtitle: Text(
            '${suggestion.location} • ⭐ ${suggestion.averageRating.toStringAsFixed(1)} (${suggestion.ratingsCount})',
            style: TextStyle(color: Colors.brown[700]),
          ),
          trailing: TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.deepOrange),
            child: const Text('Explore'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => BusinessDetailsScreen(business: suggestion)),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: _onSearchChanged,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: categories.map((category) {
            final isSelected = selectedCategory == category;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(category, style: const TextStyle(fontSize: 12)),
                selected: isSelected,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.grey[300],
                labelStyle:
                    TextStyle(color: isSelected ? Colors.white : Colors.black),
                onSelected: (_) {
                  setState(() {
                    selectedCategory = category;
                  });
                },
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRatingSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text('Min ⭐ ${minRating.toStringAsFixed(1)}',
              style: const TextStyle(fontSize: 12)),
          Expanded(
            child: Slider(
              value: minRating,
              min: 0,
              max: 5,
              divisions: 10,
              label: minRating.toStringAsFixed(1),
              activeColor: Colors.deepPurple,
              onChanged: (value) {
                setState(() {
                  minRating = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
