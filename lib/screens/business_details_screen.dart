import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/business.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class BusinessDetailsScreen extends StatefulWidget {
  final Business business;

  const BusinessDetailsScreen({Key? key, required this.business}) : super(key: key);

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  final TextEditingController _reviewController = TextEditingController();
  final PageController _pageController = PageController(viewportFraction: 0.85);

  List<String> _reviews = [];
  int _currentIndex = 0;
  double _userRating = 0;
  double _currentAverageRating = 0;
  int _currentRatingsCount = 0;

  @override
  void initState() {
    super.initState();
    _currentAverageRating = widget.business.averageRating;
    _currentRatingsCount = widget.business.ratingsCount;
    _fetchReviews();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _fetchReviews() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('businesses')
        .doc(widget.business.id)
        .collection('reviews')
        .orderBy('timestamp', descending: true)
        .get();

    setState(() {
      _reviews = snapshot.docs.map((doc) => doc['text'].toString()).toList();
    });
  }

  Future<void> _addReview() async {
    final reviewText = _reviewController.text.trim();
    if (reviewText.isEmpty) return;

    final reviewRef = FirebaseFirestore.instance
        .collection('businesses')
        .doc(widget.business.id)
        .collection('reviews')
        .doc();

    await reviewRef.set({
      'text': reviewText,
      'timestamp': FieldValue.serverTimestamp(),
    });

    _reviewController.clear();
    await _fetchReviews();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Review added!')),
    );
  }

  Future<void> _submitRating(double rating) async {
    final businessRef = FirebaseFirestore.instance.collection('businesses').doc(widget.business.id);

    try {
      final snapshot = await businessRef.get();
      double oldAverage = 0;
      int oldCount = 0;

      if (snapshot.exists) {
        final data = snapshot.data();
        if (data != null) {
          oldAverage = (data['averageRating'] ?? 0).toDouble();
          oldCount = (data['ratingsCount'] ?? 0).toInt();
        }
      }

      final newCount = oldCount + 1;
      final newAverage = ((oldAverage * oldCount) + rating) / newCount;

      await businessRef.set({
        'averageRating': newAverage,
        'ratingsCount': newCount,
      }, SetOptions(merge: true));

      setState(() {
        _userRating = rating;
        _currentAverageRating = newAverage;
        _currentRatingsCount = newCount;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for rating!')),
      );
    } catch (e) {
      debugPrint('Error submitting rating: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit rating. Please try again.')),
      );
    }
  }

  static Future<void> _openMap(String location) async {
    final Uri mapUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$location');
    if (!await launchUrl(mapUrl, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch Maps';
    }
  }

  Widget buildBusinessImage(String imagePath) {
    final isNetworkUrl = imagePath.startsWith('http');
    return isNetworkUrl
        ? Image.network(
            imagePath,
            width: MediaQuery.of(context).size.width * 0.85,
            height: 200,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[300],
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
            ),
          )
        : Image.asset(
            imagePath,
            width: MediaQuery.of(context).size.width * 0.85,
            height: 200,
            fit: BoxFit.cover,
          );
  }

  @override
  Widget build(BuildContext context) {
    final business = widget.business;

    return Scaffold(
      appBar: AppBar(
        title: Text(business.name),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBusinessInfoCard(business),
            _sectionCard(
              title: 'Opening Hours',
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  Text(business.openingHours, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            _sectionCard(
              title: 'Services Offered',
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: business.services.map((service) {
                  return Chip(
                    label: Text(service),
                    backgroundColor: Colors.deepPurple.shade50,
                  );
                }).toList(),
              ),
            ),
            _buildGallery(business),
            _sectionCard(
              title: 'Customer Reviews',
              child: _reviews.isEmpty
                  ? const Text('No reviews yet.', style: TextStyle(color: Colors.grey))
                  : Column(
                      children: _reviews.map((review) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.comment, size: 20, color: Colors.deepPurple),
                              const SizedBox(width: 8),
                              Expanded(child: Text(review)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 12),
            const Text('Add a Review',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _reviewController,
              decoration: InputDecoration(
                hintText: 'Write your thoughts...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.deepPurple),
                  onPressed: _addReview,
                ),
              ),
              onSubmitted: (_) => _addReview(),
            ),
            const SizedBox(height: 24),
            _sectionCard(
              title: 'Rate this Shop',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Rating:', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  RatingBar.builder(
                    initialRating: _userRating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemSize: 30,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                    itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: _submitRating,
                  ),
                  const SizedBox(height: 8),
                  if (_currentRatingsCount > 0)
                    Text(
                      'Average Rating: ${_currentAverageRating.toStringAsFixed(1)} ($_currentRatingsCount ratings)',
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfoCard(Business business) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(business.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(child: Text(business.location)),
                const Icon(Icons.star, color: Colors.orange),
                const SizedBox(width: 4),
                Text('${_currentAverageRating.toStringAsFixed(1)} / 5.0'),
              ],
            ),
            const SizedBox(height: 10),
            Text('Category: ${business.category}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openMap(business.location),
              icon: const Icon(Icons.map, color: Colors.deepPurple),
              label: const Text('View on Google Maps',
                  style: TextStyle(color: Colors.deepPurple)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGallery(Business business) {
    if (business.images.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Gallery', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageController,
            itemCount: business.images.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: buildBusinessImage(business.images[index]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(business.images.length, (index) {
            return Container(
              width: _currentIndex == index ? 10 : 8,
              height: _currentIndex == index ? 10 : 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentIndex == index ? Colors.deepPurple : Colors.grey.shade400,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
