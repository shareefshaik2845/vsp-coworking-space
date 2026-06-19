import 'package:equatable/equatable.dart';
import 'property_category.dart';

class Property extends Equatable {
  final String id;
  final String name;
  final String address;
  final String country;
  final String state;
  final String city;
  final String area;
  final PropertyCategory category;
  final String subtype;
  final int? seatingCapacity;
  final double price;
  final List<String> rentalDurations;
  final double rating;
  final String image;
  final List<String> images;
  final String description;
  final List<String> amenities;
  final bool isVerified;
  final bool isFeatured;
  final bool isPremium;
  final String ownerName;
  final String ownerEmail;
  final String ownerPhone;
  final String ownerId;
  final String createdAt;
  final String? documentUrl;
  final String? videoUrl;
  final int reviewsCount;
  final bool isBooked;

  const Property({
    required this.id,
    required this.name,
    required this.address,
    required this.country,
    required this.state,
    required this.city,
    required this.area,
    required this.category,
    required this.subtype,
    this.seatingCapacity,
    required this.price,
    this.rentalDurations = const [],
    this.rating = 0,
    required this.image,
    this.images = const [],
    required this.description,
    this.amenities = const [],
    this.isVerified = false,
    this.isFeatured = false,
    this.isPremium = false,
    required this.ownerName,
    required this.ownerEmail,
    required this.ownerPhone,
    required this.ownerId,
    required this.createdAt,
    this.documentUrl,
    this.videoUrl,
    this.reviewsCount = 0,
    this.isBooked = false,
  });

  Property copyWith({
    String? id,
    String? name,
    String? address,
    String? country,
    String? state,
    String? city,
    String? area,
    PropertyCategory? category,
    String? subtype,
    int? seatingCapacity,
    double? price,
    List<String>? rentalDurations,
    double? rating,
    String? image,
    List<String>? images,
    String? description,
    List<String>? amenities,
    bool? isVerified,
    bool? isFeatured,
    bool? isPremium,
    String? ownerName,
    String? ownerEmail,
    String? ownerPhone,
    String? ownerId,
    String? createdAt,
    String? documentUrl,
    String? videoUrl,
    int? reviewsCount,
    bool? isBooked,
  }) {
    return Property(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      area: area ?? this.area,
      category: category ?? this.category,
      subtype: subtype ?? this.subtype,
      seatingCapacity: seatingCapacity ?? this.seatingCapacity,
      price: price ?? this.price,
      rentalDurations: rentalDurations ?? this.rentalDurations,
      rating: rating ?? this.rating,
      image: image ?? this.image,
      images: images ?? this.images,
      description: description ?? this.description,
      amenities: amenities ?? this.amenities,
      isVerified: isVerified ?? this.isVerified,
      isFeatured: isFeatured ?? this.isFeatured,
      isPremium: isPremium ?? this.isPremium,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      documentUrl: documentUrl ?? this.documentUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isBooked: isBooked ?? this.isBooked,
    );
  }

  @override
  List<Object?> get props => [
    id, name, address, country, state, city, area, category, subtype,
    seatingCapacity, price, rentalDurations, rating, image, images,
    description, amenities, isVerified, isFeatured, isPremium,
    ownerName, ownerEmail, ownerPhone, ownerId, createdAt,
    documentUrl, videoUrl, reviewsCount, isBooked,
  ];
}
