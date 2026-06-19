import 'package:flutter/foundation.dart';
import '../../domain/entities/property.dart';
import '../../domain/entities/inquiry.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/mock_properties.dart';
import '../datasources/mock_inquiries.dart';
import '../../../booking/domain/entities/booking.dart';

class MockCatalogRepository implements CatalogRepository {
  final List<Property> _properties = List.from(MockProperties.properties);
  final List<Inquiry> _inquiries = List.from(MockInquiries.inquiries);
  final List<String> _favorites = ['c1', 'c2'];
  final List<Property> _compared = [];
  final ValueNotifier<int> _notifier = ValueNotifier(0);

  static final Set<String> _bookedPropertyIds = () {
    final mockBookings = [
      Booking(
        id: 'BKG001', propertyId: 'c1', propertyName: '', propertyImage: '',
        propertyAddress: '', userId: '', userName: '', userPhone: '', userEmail: '',
        date: '', timeSlot: '', duration: '', quantity: 0, subtotal: 0, taxes: 0,
        totalAmount: 0, status: BookingStatus.accepted, paymentMethod: PaymentMethod.upi,
        paymentStatus: PaymentStatus.paid, bookingDate: '', qrCodeValue: '',
      ),
    ];
    return mockBookings
        .where((b) => b.status == BookingStatus.accepted)
        .map((b) => b.propertyId)
        .toSet();
  }();

  @override
  List<Property> getProperties() => List.unmodifiable(_properties);

  @override
  Property? getPropertyById(String id) {
    try {
      return _properties.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Property> getFilteredProperties({
    String? searchQuery,
    String? country,
    String? state,
    String? city,
    String? area,
    String? category,
    String? subtype,
    int? capacityMin,
    int? capacityMax,
    double? budgetMax,
    List<String>? amenities,
    bool? verifiedOnly,
    bool? featuredOnly,
    bool? premiumOnly,
    String? userId,
  }) {
    var results = List<Property>.from(_properties);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      results = results.where((p) =>
        p.name.toLowerCase().contains(q) ||
        p.address.toLowerCase().contains(q) ||
        p.description.toLowerCase().contains(q) ||
        p.city.toLowerCase().contains(q) ||
        p.area.toLowerCase().contains(q)
      ).toList();
    }

    if (country != null && country != 'All') {
      results = results.where((p) => p.country == country).toList();
    }

    if (state != null && state.isNotEmpty) {
      results = results.where((p) => p.state == state).toList();
    }

    if (city != null && city.isNotEmpty) {
      results = results.where((p) => p.city == city).toList();
    }

    if (area != null && area.isNotEmpty) {
      results = results.where((p) => p.area == area).toList();
    }

    if (category != null && category != 'all') {
      results = results.where((p) => p.category.value == category).toList();
    }

    if (subtype != null && subtype.isNotEmpty) {
      results = results.where((p) => p.subtype == subtype).toList();
    }

    if (capacityMin != null) {
      results = results.where((p) => (p.seatingCapacity ?? 0) >= capacityMin).toList();
    }
    if (capacityMax != null) {
      results = results.where((p) => (p.seatingCapacity ?? 0) <= capacityMax).toList();
    }

    if (budgetMax != null && budgetMax > 0) {
      results = results.where((p) => p.price <= budgetMax).toList();
    }

    if (amenities != null && amenities.isNotEmpty) {
      results = results.where((p) =>
        amenities.every((a) => p.amenities.contains(a))
      ).toList();
    }

    if (verifiedOnly == true) {
      results = results.where((p) => p.isVerified).toList();
    }

    if (featuredOnly == true) {
      results = results.where((p) => p.isFeatured).toList();
    }

    if (premiumOnly == true) {
      results = results.where((p) => p.isPremium).toList();
    }

    if (userId != null) {
      // Unverified properties are hidden from non-owners
      results = results.where((p) =>
        p.isVerified || p.ownerId == userId
      ).toList();
    }

    // Apply isBooked status
    results = results.map((p) =>
      p.copyWith(isBooked: _bookedPropertyIds.contains(p.id))
    ).toList();

    return results;
  }

  @override
  Property addProperty(Property property) {
    final p = property.copyWith(isBooked: _bookedPropertyIds.contains(property.id));
    _properties.insert(0, p);
    _notify();
    return p;
  }

  @override
  Property updateProperty(Property property) {
    final index = _properties.indexWhere((p) => p.id == property.id);
    if (index != -1) {
      final p = property.copyWith(isBooked: _bookedPropertyIds.contains(property.id));
      _properties[index] = p;
      _notify();
    }
    return property;
  }

  @override
  void deleteProperty(String id) {
    _properties.removeWhere((p) => p.id == id);
    _notify();
  }

  @override
  void toggleVerify(String id, bool verified) {
    final index = _properties.indexWhere((p) => p.id == id);
    if (index != -1) {
      _properties[index] = _properties[index].copyWith(isVerified: verified);
      _notify();
    }
  }

  @override
  List<String> getFavorites(String userId) => List.unmodifiable(_favorites);

  @override
  void toggleFavorite(String userId, String propertyId) {
    if (_favorites.contains(propertyId)) {
      _favorites.remove(propertyId);
    } else {
      _favorites.add(propertyId);
    }
    _notify();
  }

  @override
  bool isFavorite(String userId, String propertyId) => _favorites.contains(propertyId);

  @override
  List<Property> getComparedProperties() => List.unmodifiable(_compared);

  @override
  bool toggleComparison(Property property) {
    if (_compared.any((p) => p.id == property.id)) {
      _compared.removeWhere((p) => p.id == property.id);
      _notify();
      return false;
    }
    if (_compared.length >= 3) {
      return false;
    }
    _compared.add(property);
    _notify();
    return true;
  }

  @override
  bool isInComparison(String propertyId) => _compared.any((p) => p.id == propertyId);

  @override
  void clearComparison() {
    _compared.clear();
    _notify();
  }

  @override
  List<Inquiry> getInquiries({String? propertyId, String? userId}) {
    var results = List<Inquiry>.from(_inquiries);
    if (propertyId != null) {
      results = results.where((i) => i.propertyId == propertyId).toList();
    }
    if (userId != null) {
      results = results.where((i) => i.userId == userId).toList();
    }
    return results;
  }

  @override
  Inquiry addInquiry(Inquiry inquiry) {
    _inquiries.insert(0, inquiry);
    _notify();
    return inquiry;
  }

  @override
  void updateInquiryStatus(String id, InquiryStatus status) {
    final index = _inquiries.indexWhere((i) => i.id == id);
    if (index != -1) {
      _inquiries[index] = Inquiry(
        id: _inquiries[index].id,
        propertyId: _inquiries[index].propertyId,
        propertyName: _inquiries[index].propertyName,
        propertyCategory: _inquiries[index].propertyCategory,
        userId: _inquiries[index].userId,
        userName: _inquiries[index].userName,
        userEmail: _inquiries[index].userEmail,
        userPhone: _inquiries[index].userPhone,
        message: _inquiries[index].message,
        category: _inquiries[index].category,
        preferredDate: _inquiries[index].preferredDate,
        status: status,
        createdAt: _inquiries[index].createdAt,
      );
      _notify();
    }
  }

  void _notify() {
    _notifier.value++;
  }
}
