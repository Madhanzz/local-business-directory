class Business {
  final String id; // NEW FIELD
  final String name;
  final String location;
  final double averageRating;
  final int ratingsCount;
  final String category;
  final String openingHours;
  final List<String> services;
  final List<String> images;
  final List<String> reviews;

  Business({
    required this.id, // ⬅️ add this
    required this.name,
    required this.location,
    required this.averageRating,
    required this.ratingsCount,
    required this.category,
    required this.openingHours,
    required this.services,
    required this.images,
    required this.reviews,
  });

  factory Business.fromMap(Map<String, dynamic> map, String documentId) {
    return Business(
      id: documentId, // ⬅️ extract ID from Firestore doc
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      averageRating: (map['averageRating'] ?? 0).toDouble(),
      ratingsCount: (map['ratingsCount'] ?? 0),
      category: map['category'] ?? '',
      openingHours: map['openingHours'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      images: List<String>.from(map['images'] ?? []),
      reviews: List<String>.from(map['reviews'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'averageRating': averageRating,
      'ratingsCount': ratingsCount,
      'category': category,
      'openingHours': openingHours,
      'services': services,
      'images': images,
      'reviews': reviews,
    };
  }
}
