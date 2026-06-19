import '../../domain/entities/inquiry.dart';
import '../../domain/entities/property_category.dart';

class MockInquiries {
  static final List<Inquiry> inquiries = [
    Inquiry(
      id: 'INQ001',
      propertyId: 'r1',
      propertyName: 'Modern Luxury Villa',
      propertyCategory: PropertyCategory.buyResidential,
      userId: 'user2',
      userName: 'Aditya Vikram',
      userEmail: 'aditya@example.com',
      userPhone: '+91-9876543300',
      message: 'I would like to schedule a site visit this weekend.',
      category: InquiryCategory.siteVisit,
      preferredDate: '2025-06-18',
      status: InquiryStatus.pending,
      createdAt: '2025-06-14T09:00:00',
    ),
  ];
}
