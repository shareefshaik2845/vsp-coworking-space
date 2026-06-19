import '../../domain/entities/app_notification.dart';

class MockNotifications {
  static final List<AppNotification> notifications = [
    AppNotification(
      id: 'NOTIF001',
      title: 'Welcome to VSP CoSpace!',
      message: 'Explore premium coworking spaces and commercial properties tailored for your business needs.',
      type: NotificationType.promo,
      createdAt: '2025-06-01T00:00:00',
    ),
    AppNotification(
      id: 'NOTIF002',
      title: 'Booking Confirmed',
      message: 'Your booking at Innov8 Coworking HITEC City on June 15 has been confirmed.',
      type: NotificationType.bookingConfirmed,
      createdAt: '2025-06-10T10:30:00',
    ),
  ];
}
