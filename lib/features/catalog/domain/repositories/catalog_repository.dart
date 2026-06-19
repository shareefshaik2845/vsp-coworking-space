import '../../domain/entities/property.dart';
import '../../domain/entities/inquiry.dart';

abstract class CatalogRepository {
  List<Property> getProperties();
  Property? getPropertyById(String id);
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
  });
  Property addProperty(Property property);
  Property updateProperty(Property property);
  void deleteProperty(String id);
  void toggleVerify(String id, bool verified);

  List<String> getFavorites(String userId);
  void toggleFavorite(String userId, String propertyId);
  bool isFavorite(String userId, String propertyId);

  List<Property> getComparedProperties();
  bool toggleComparison(Property property);
  bool isInComparison(String propertyId);
  void clearComparison();

  List<Inquiry> getInquiries({String? propertyId, String? userId});
  Inquiry addInquiry(Inquiry inquiry);
  void updateInquiryStatus(String id, InquiryStatus status);
}
