import 'dart:math';
import 'package:flutter/material.dart';
import '../models/business.dart';
import '../widgets/business_card.dart';
import '../widgets/category_list.dart';
import '../widgets/discover_card.dart';
import 'add_shop_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final int selectedIndex;

  const HomeScreen({super.key, this.selectedIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;
  String selectedCategory = 'All';
  double minRating = 0.0;
  late Business dailySuggestion;
  late TextEditingController _searchController;
  String searchText = '';

  final List<String> categories = ['All', 'Food', 'Salon', 'Tech'];

  final List<Business> allBusinesses = [
    Business(
      id: '1',
      name: 'Cafe Central',
      location: 'Indiranagar',
      averageRating: 4.5,
      ratingsCount: 125,
      category: 'Food',
      openingHours: '9:00 AM - 9:00 PM',
      services: ['Coffee', 'Snacks', 'Free WiFi'],
      images: ['assets/images/cafe.jpeg', 'assets/images/snacks.jpeg'],
      reviews: ['Amazing coffee and ambience!', 'Great place to chill with friends.'],
      imagePublicIds: [],
    ),
    Business(
      id: '2',
      name: 'Style Salon',
      location: 'Whitefield',
      averageRating: 4.2,
      ratingsCount: 98,
      category: 'Salon',
      openingHours: '10:00 AM - 8:00 PM',
      services: ['Haircut', 'Facial', 'Spa'],
      images: ['assets/images/salon1.jpeg', 'assets/images/salon2.jpeg'],
      reviews: ['Friendly staff and quality service.', 'Clean and professional setup.'],
      imagePublicIds: [],
    ),
    Business(
      id: '3',
      name: 'Tech Store',
      location: 'MG Road',
      averageRating: 4.7,
      ratingsCount: 200,
      category: 'Tech',
      openingHours: '10:00 AM - 9:00 PM',
      services: ['Laptops', 'Accessories', 'Repair'],
      images: ['assets/images/tech.jpeg'],
      reviews: ['Good prices and wide variety.', 'They fixed my laptop quickly!'],
      imagePublicIds: [],
    ),
    Business(
      id: '4',
      name: 'Burger Town',
      location: 'BTM',
      averageRating: 4.3,
      ratingsCount: 143,
      category: 'Food',
      openingHours: '11:00 AM - 11:00 PM',
      services: ['Burgers', 'Fries', 'Drinks'],
      images: ['assets/images/burger1.jpeg', 'assets/images/burger2.jpeg'],
      reviews: ['Best burgers in town!', 'Loved the spicy fries.'],
      imagePublicIds: [],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.selectedIndex;
    _searchController = TextEditingController();
    _searchController.addListener(() {
      setState(() {
        searchText = _searchController.text.trim().toLowerCase();
      });
    });
    _generateDailySuggestion();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _generateDailySuggestion() {
    final random = Random();
    dailySuggestion = allBusinesses[random.nextInt(allBusinesses.length)];
  }

  Widget _buildBusinessListScreenContent() {
    final filteredBusinesses = allBusinesses.where((business) {
      final matchesCategory = selectedCategory == 'All' || business.category == selectedCategory;
      final matchesSearch = business.name.toLowerCase().contains(searchText);
      final matchesRating = business.averageRating >= minRating;
      return matchesCategory && matchesSearch && matchesRating;
    }).toList();

    return Column(
      children: [
        DiscoverCard(business: dailySuggestion),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search businesses...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        CategoryList(
          categories: categories,
          selectedCategory: selectedCategory,
          onCategorySelected: (category) {
            setState(() => selectedCategory = category);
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
          child: filteredBusinesses.isEmpty
              ? const Center(child: Text('No businesses match your filters.'))
              : ListView.builder(
                  itemCount: filteredBusinesses.length,
                  itemBuilder: (context, index) {
                    return BusinessCard(business: filteredBusinesses[index]);
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Business Directory')),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildBusinessListScreenContent(), // only built once
          const AddShopScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add_business), label: 'Add Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
