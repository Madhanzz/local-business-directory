import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/business.dart';
import '../services/cloudinary_service.dart';

import 'business_list_screen.dart';
import 'home_screen.dart';
import 'main_navigation_screen.dart';







class AddShopScreen extends StatefulWidget {
  const AddShopScreen({super.key});

  @override
  State<AddShopScreen> createState() => _AddShopScreenState();
}

class _AddShopScreenState extends State<AddShopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _categoryController = TextEditingController();
  final _openingHoursController = TextEditingController();
  final _servicesController = TextEditingController();
  final _reviewController = TextEditingController();
  final List<File> _selectedImages = [];

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _categoryController.dispose();
    _openingHoursController.dispose();
    _servicesController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((e) => File(e.path)));
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled.')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied.')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permanently denied.')),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _locationController.text = '${position.latitude}, ${position.longitude}';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    }
  }

  Future<Map<String, List<String>>> _uploadImagesToCloudinary(List<File> images) async {
  List<String> urls = [];
  List<String> publicIds = [];

  for (File image in images) {
    final imageUrl = await uploadImageToCloudinary(image); // ✅ this now works
    if (imageUrl != null) {
      urls.add(imageUrl);

      final uri = Uri.parse(imageUrl);
      final segments = uri.pathSegments;
      final filename = segments.last;
      final publicId = filename.split('.').first;
      publicIds.add(publicId);
    } else {
      throw Exception('Failed to upload image to Cloudinary.');
    }
  }

  return {
    'urls': urls,
    'publicIds': publicIds,
  };
}



  Future<void> _addShop() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final uuid = const Uuid().v4();

      final services = _servicesController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      List<String> imageUrls = [];
      List<String> imagePublicIds = [];

      if (_selectedImages.isNotEmpty) {
        final result = await _uploadImagesToCloudinary(_selectedImages);
        imageUrls = result['urls']!;
        imagePublicIds = result['publicIds']!;
      }

      final reviews = _reviewController.text.trim().isNotEmpty
          ? <String>[_reviewController.text.trim()]
          : <String>[];

      final newBusiness = Business(
        id: uuid,
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        averageRating: 0.0,
        ratingsCount: 0,
        category: _categoryController.text.trim(),
        openingHours: _openingHoursController.text.trim(),
        services: services,
        images: imageUrls,
        imagePublicIds: imagePublicIds,
        reviews: reviews,
      );

      await FirebaseFirestore.instance
          .collection('businesses')
          .doc(uuid)
          .set(newBusiness.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shop added successfully!')),
      );


Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (_) => const MainNavigationScreen(selectedIndex: 0)),
  (route) => false,
);





    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add shop: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Shop'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Shop Name'),
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter shop name' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _locationController,
                          decoration:
                              const InputDecoration(labelText: 'Location'),
                          validator: (value) =>
                              value!.isEmpty ? 'Please enter location' : null,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.my_location,
                            color: Colors.deepPurple),
                        onPressed: _getCurrentLocation,
                        tooltip: 'Use Current Location',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(labelText: 'Category'),
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter category' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _openingHoursController,
                    decoration:
                        const InputDecoration(labelText: 'Opening Hours'),
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter opening hours' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _servicesController,
                    decoration: const InputDecoration(
                        labelText: 'Services (comma-separated)'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _reviewController,
                    decoration: const InputDecoration(
                        labelText: 'Initial Review (optional)'),
                  ),
                  const SizedBox(height: 16),
                  _selectedImages.isNotEmpty
                      ? SizedBox(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedImages.length,
                            itemBuilder: (_, index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Image.file(
                                  _selectedImages[index],
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          height: 150,
                          color: Colors.grey[200],
                          child:
                              const Center(child: Text('No images selected')),
                        ),
                  TextButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.image),
                    label: const Text('Pick Images'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _addShop,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Shop'),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
