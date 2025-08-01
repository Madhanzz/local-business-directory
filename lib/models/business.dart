class Business {
  final String id;
  final String name;
  final String location;
  final double averageRating;
  final int ratingsCount;
  final String category;
  final String openingHours;
  final List<String> services;
  final List<String> images; // URLs of the images
  final List<String> reviews;
  final List<String> imagePublicIds; // Cloudinary public IDs

  Business({
    required this.id,
    required this.name,
    required this.location,
    required this.averageRating,
    required this.ratingsCount,
    required this.category,
    required this.openingHours,
    required this.services,
    required this.images,
    required this.reviews,
    required this.imagePublicIds,
  });

  factory Business.fromMap(Map<String, dynamic> map, String documentId) {
    return Business(
      id: documentId,
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      averageRating: (map['averageRating'] ?? 0).toDouble(),
      ratingsCount: map['ratingsCount'] ?? 0,
      category: map['category'] ?? '',
      openingHours: map['openingHours'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      images: List<String>.from(map['images'] ?? []),
      reviews: List<String>.from(map['reviews'] ?? []),
      imagePublicIds: List<String>.from(map['imagePublicIds'] ?? []),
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
      'imagePublicIds': imagePublicIds,
    };
  }
}
