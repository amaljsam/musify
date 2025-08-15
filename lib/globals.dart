import 'package:cloudinary_public/cloudinary_public.dart';
import 'services/audio_manager.dart';
import 'services/notification_manager.dart';
import 'services/theme_manager.dart';
import 'services/auth_manager.dart';
import 'services/firestore_service.dart';
import 'services/notification_service.dart';

// Global singletons for state management
final AudioManager audioManager = AudioManager();
final NotificationManager notificationManager = NotificationManager();
final ThemeManager themeManager = ThemeManager();
final AuthManager authManager = AuthManager();
final FirestoreService firestoreService = FirestoreService();
final NotificationService notificationService = NotificationService();

// IMPORTANT: Replace with your Cloudinary credentials
final CloudinaryPublic cloudinary = CloudinaryPublic(
    'dw1ghyjkf',
    'musify',
    cache: false
);
