import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'business_details_screen.dart';
import '../models/business.dart';
import 'add_shop_screen.dart';

class BusinessListScreen extends StatefulWidget {
  const BusinessListScreen({Key? key}) : super(key: key);

  @override
  State<BusinessListScreen> createState() => _BusinessListScreenState();
}

class _BusinessListScreenState extends State<BusinessListScreen> {
  List<Business> businesses = [
    Business(
      id: '1',
      name: 'Burger Palace',
      location: 'Whitefield',
      averageRating: 4.5,
      ratingsCount: 20,
      category: 'Restaurant',
      openingHours: '9:00 AM - 10:00 PM',
      services: ['Dine-In', 'Takeaway', 'Home Delivery'],
      images: ['assets/images/burger1.jpeg', 'assets/images/burger2.jpeg'],
      reviews: ['Amazing burgers!', 'Friendly staff.'],
    ),
    Business(
      id: '2',
      name: 'Style Salon',
      location: 'Indiranagar',
      averageRating: 4.2,
      ratingsCount: 18,
      category: 'Salon',
      openingHours: '10:00 AM - 8:00 PM',
      services: ['Haircut', 'Spa', 'Facial'],
      images: ['assets/images/salon1.jpeg', 'assets/images/salon2.jpeg'],
      reviews: ['Relaxing experience!', 'Professional service.'],
    ),
    Business(
      id: '3',
      name: 'Fitness Hub',
      location: 'MG Road',
      averageRating: 4.8,
      ratingsCount: 25,
      category: 'Gym',
      openingHours: '6:00 AM - 10:00 PM',
      services: ['Personal Training', 'Yoga', 'Zumba'],
      images: ['assets/images/gym.jpeg', 'assets/images/gym1.jpeg'],
      reviews: ['Great trainers!', 'Clean and modern facility.'],
    ),
  ];

  String selectedCategory = 'All';
  String searchText = '';
  double minRating = 0.0;
  late Business dailySuggestion;

  final List<String> categories = ['All', 'Restaurant', 'Salon', 'Gym'];

  @override
  void initState() {
    super.initState();
    _generateDailySuggestion();
  }

  void _generateDailySuggestion() {
    final random = Random();
    dailySuggestion = businesses[random.nextInt(businesses.length)];
  }

  void _navigateToAddShop() async {
    final newBusiness = await Navigator.push<Business>(
      context,
      MaterialPageRoute(builder: (_) => const AddShopScreen()),
    );

    if (newBusiness != null) {
      setState(() {
        businesses.add(newBusiness);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredBusinesses = businesses.where((business) {
      final matchesCategory = selectedCategory == 'All' || business.category == selectedCategory;
      final matchesSearch = business.name.toLowerCase().contains(searchText.toLowerCase());
      final matchesRating = business.averageRating >= minRating;
      return matchesCategory && matchesSearch && matchesRating;
    }).toList();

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Card(
              elevation: 3,
              color: const Color(0xFFFFE0B2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                leading: const Icon(Icons.lightbulb, color: Colors.deepOrange, size: 28),
                title: Text(
                  dailySuggestion.name,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.brown[900]),
                ),
                subtitle: Text(
                  '${dailySuggestion.location} • ⭐ ${dailySuggestion.averageRating.toStringAsFixed(1)} '
                  '(${dailySuggestion.ratingsCount})',
                  style: TextStyle(color: Colors.brown[700]),
                ),
                trailing: TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.deepOrange),
                  child: const Text('Explore'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BusinessDetailsScreen(business: dailySuggestion)),
                    );
                  },
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SizedBox(
              height: 40,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
              ),
            ),
          ),

          Padding(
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
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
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
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text('Min ⭐ ${minRating.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12)),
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
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredBusinesses.length,
              itemBuilder: (context, index) {
                final business = filteredBusinesses[index];
                final imagePath = business.images.isNotEmpty ? business.images[0] : 'assets/images/salon2.jpeg';
                final isLocalFile = imagePath.startsWith('/');

                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                          child: isLocalFile
                              ? Image.file(File(imagePath), height: 160, width: double.infinity, fit: BoxFit.cover)
                              : Image.asset(imagePath, height: 160, width: double.infinity, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 12),
                        Text(business.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(business.location),
                            const Spacer(),
                            const Icon(Icons.star, size: 16, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text('${business.averageRating.toStringAsFixed(1)} (${business.ratingsCount})'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final updatedBusiness = await Navigator.push<Business>(
                                context,
                                MaterialPageRoute(builder: (_) => BusinessDetailsScreen(business: business)),
                              );
                              if (updatedBusiness != null) {
                                setState(() {
                                  businesses[index] = updatedBusiness;
                                });
                              }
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
      ),
    );
  }
}
