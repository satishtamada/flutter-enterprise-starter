// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Enterprise Starter';

  @override
  String get exitAppTitle => 'Exit app?';

  @override
  String get exitAppMessage => 'Are you sure you want to exit the app?';

  @override
  String get exitAppCancel => 'Cancel';

  @override
  String get exitAppConfirm => 'Exit';

  @override
  String get dashboardNavigation => 'Dashboard';

  @override
  String get profileNavigation => 'Profile';

  @override
  String get settingsNavigation => 'Settings';

  @override
  String get productsTitle => 'Products';

  @override
  String get refreshProducts => 'Refresh products';

  @override
  String get productsLoadError =>
      'Could not load products. Check your connection and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get cachedProductsNotice =>
      'Showing saved products. This list may be out of date.';

  @override
  String get noProductsAvailable => 'No products available.';

  @override
  String productPrice(String price) {
    return 'Price: \$$price';
  }

  @override
  String get signInTitle => 'Sign in';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get demoAccount => 'Demo account: emilys / emilyspass';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get enterUsername => 'Enter your username.';

  @override
  String get enterPassword => 'Enter your password.';

  @override
  String get signInFailed => 'Sign in failed. Please try again.';

  @override
  String get signInAction => 'Sign in';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get profileTitle => 'Profile';

  @override
  String gender(String gender) {
    return 'Gender: $gender';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get signInToViewProfile => 'Sign in to view your profile.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get retryLoadingTheme => 'Retry loading theme';

  @override
  String get saveThemeError =>
      'Could not save the theme preference. Try again.';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get appPermissions => 'App permissions';

  @override
  String get permissionDisclosure =>
      'Grant access only when you want to use features that need it.';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionCameraDescription =>
      'Allow camera access only for camera features.';

  @override
  String get permissionLocation => 'Location';

  @override
  String get permissionLocationDescription =>
      'Allow location access only for location features.';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsDescription =>
      'Allow notifications for app alerts and updates.';

  @override
  String get permissionAllowed => 'Allowed';

  @override
  String get permissionNotAllowed => 'Not allowed';

  @override
  String get permissionBlocked => 'Blocked';

  @override
  String get permissionRestricted => 'Restricted';

  @override
  String get permissionLimited => 'Limited access';

  @override
  String get permissionProvisional => 'Quiet notifications';

  @override
  String get allowPermission => 'Allow';

  @override
  String get openSystemSettings => 'Settings';

  @override
  String get permissionCheckError => 'Could not check app permissions.';

  @override
  String get openSettingsError => 'Could not open system app settings.';
}
