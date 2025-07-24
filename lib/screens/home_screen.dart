import 'dart:math';
import 'package:flutter/material.dart';
import '../models/business.dart';
import '../widgets/business_card.dart';
import '../widgets/category_list.dart';
import '../widgets/discover_card.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  String searchText = '';
  double minRating = 0.0;
  late Business dailySuggestion;

  final List<String> categories = ['All', 'Food', 'Salon', 'Tech'];

  final List<Business> allBusinesses = [
    Business(
      name: 'Cafe Central',
      location: 'Indiranagar',
      rating: '4.5',
      category: 'Food',
      openingHours: '9:00 AM - 9:00 PM',
      services: ['Coffee', 'Snacks', 'Free WiFi'],
      images: ['assets/images/cafe.jpeg', 'assets/images/snacks.jpeg'],
      reviews: [
        'Amazing coffee and ambience!',
        'Great place to chill with friends.',
      ],
    ),
    Business(
      name: 'Style Salon',
      location: 'Whitefield',
      rating: '4.2',
      category: 'Salon',
      openingHours: '10:00 AM - 8:00 PM',
      services: ['Haircut', 'Facial', 'Spa'],
      images: ['assets/images/salon1.jpeg', 'assets/images/salon2.jpeg'],
      reviews: [
        'Friendly staff and quality service.',
        'Clean and professional setup.',
      ],
    ),
    Business(
      name: 'Tech Store',
      location: 'MG Road',
      rating: '4.7',
      category: 'Tech',
      openingHours: '10:00 AM - 9:00 PM',
      services: ['Laptops', 'Accessories', 'Repair'],
      images: ['assets/images/tech.jpeg'],
      reviews: [
        'Good prices and wide variety.',
        'They fixed my laptop quickly!',
      ],
    ),
    Business(
      name: 'Burger Town',
      location: 'BTM',
      rating: '4.3',
      category: 'Food',
      openingHours: '11:00 AM - 11:00 PM',
      services: ['Burgers', 'Fries', 'Drinks'],
      images: ['assets/images/burger1.jpeg', 'assets/images/burger2.jpeg'],
      reviews: [
        'Best burgers in town!',
        'Loved the spicy fries.',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _generateDailySuggestion();
  }

  void _generateDailySuggestion() {
    final random = Random();
    dailySuggestion = allBusinesses[random.nextInt(allBusinesses.length)];
  }

  @override
  Widget build(BuildContext context) {
    final filteredBusinesses = allBusinesses.where((business) {
      final matchesCategory =
          selectedCategory == 'All' || business.category == selectedCategory;
      final matchesSearch =
          business.name.toLowerCase().contains(searchText.toLowerCase());
      final matchesRating = double.tryParse(business.rating) != null &&
          double.parse(business.rating) >= minRating;
      return matchesCategory && matchesSearch && matchesRating;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Local Business Directory')),
      body: Column(
        children: [
          DiscoverCard(business: dailySuggestion),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search businesses...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),
          CategoryList(
            categories: categories,
            selectedCategory: selectedCategory,
            onCategorySelected: (category) {
              setState(() {
                selectedCategory = category;
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                Text('Min Rating: ${minRating.toStringAsFixed(1)}'),
                Expanded(
                  child: Slider(
                    value: minRating,
                    min: 0,
                    max: 5,
                    divisions: 10,
                    label: minRating.toStringAsFixed(1),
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
              itemCount: filteredBusinesses.length,
              itemBuilder: (context, index) {
                final business = filteredBusinesses[index];
                return BusinessCard(business: business);
              },
            ),
          ),
        ],
      ),
    );
  }
}
