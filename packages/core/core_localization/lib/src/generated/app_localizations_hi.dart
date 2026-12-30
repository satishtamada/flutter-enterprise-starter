// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Flutter एंटरप्राइज़ स्टार्टर';

  @override
  String get exitAppTitle => 'ऐप से बाहर निकलें?';

  @override
  String get exitAppMessage => 'क्या आप वाकई ऐप से बाहर निकलना चाहते हैं?';

  @override
  String get exitAppCancel => 'रद्द करें';

  @override
  String get exitAppConfirm => 'बाहर निकलें';

  @override
  String get dashboardNavigation => 'डैशबोर्ड';

  @override
  String get profileNavigation => 'प्रोफ़ाइल';

  @override
  String get settingsNavigation => 'सेटिंग';

  @override
  String get productsTitle => 'उत्पाद';

  @override
  String get refreshProducts => 'उत्पाद रीफ़्रेश करें';

  @override
  String get productsLoadError =>
      'उत्पाद लोड नहीं हो सके। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get cachedProductsNotice =>
      'सहेजे गए उत्पाद दिखाए जा रहे हैं। यह सूची पुरानी हो सकती है।';

  @override
  String get noProductsAvailable => 'कोई उत्पाद उपलब्ध नहीं है।';

  @override
  String productPrice(String price) {
    return 'कीमत: \$$price';
  }

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get welcomeBack => 'वापसी पर स्वागत है';

  @override
  String get demoAccount => 'डेमो खाता: emilys / emilyspass';

  @override
  String get username => 'उपयोगकर्ता नाम';

  @override
  String get password => 'पासवर्ड';

  @override
  String get enterUsername => 'अपना उपयोगकर्ता नाम दर्ज करें।';

  @override
  String get enterPassword => 'अपना पासवर्ड दर्ज करें।';

  @override
  String get signInFailed => 'साइन इन नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get signInAction => 'साइन इन';

  @override
  String get showPassword => 'पासवर्ड दिखाएँ';

  @override
  String get hidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String gender(String gender) {
    return 'लिंग: $gender';
  }

  @override
  String get signOut => 'साइन आउट';

  @override
  String get signInToViewProfile => 'अपनी प्रोफ़ाइल देखने के लिए साइन इन करें।';

  @override
  String get settingsTitle => 'सेटिंग';

  @override
  String get appearance => 'दिखावट';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'सिस्टम के अनुसार';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get retryLoadingTheme => 'थीम फिर से लोड करें';

  @override
  String get saveThemeError => 'थीम सेटिंग सहेजी नहीं जा सकी। फिर कोशिश करें।';

  @override
  String get language => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get appPermissions => 'ऐप अनुमतियाँ';

  @override
  String get permissionDisclosure =>
      'अनुमति केवल तभी दें जब आप ऐसी सुविधा का उपयोग करना चाहें जिसे इसकी ज़रूरत हो।';

  @override
  String get permissionCamera => 'कैमरा';

  @override
  String get permissionCameraDescription =>
      'कैमरा सुविधाओं के लिए ही कैमरे की अनुमति दें।';

  @override
  String get permissionLocation => 'लोकेशन';

  @override
  String get permissionLocationDescription =>
      'लोकेशन सुविधाओं के लिए ही लोकेशन की अनुमति दें।';

  @override
  String get permissionNotifications => 'सूचनाएँ';

  @override
  String get permissionNotificationsDescription =>
      'ऐप अलर्ट और अपडेट के लिए सूचनाओं की अनुमति दें।';

  @override
  String get permissionAllowed => 'अनुमति दी गई';

  @override
  String get permissionNotAllowed => 'अनुमति नहीं दी गई';

  @override
  String get permissionBlocked => 'अवरुद्ध';

  @override
  String get permissionRestricted => 'प्रतिबंधित';

  @override
  String get permissionLimited => 'सीमित पहुँच';

  @override
  String get permissionProvisional => 'शांत सूचनाएँ';

  @override
  String get allowPermission => 'अनुमति दें';

  @override
  String get openSystemSettings => 'सेटिंग';

  @override
  String get permissionCheckError => 'ऐप अनुमतियाँ जाँची नहीं जा सकीं।';

  @override
  String get openSettingsError => 'सिस्टम ऐप सेटिंग नहीं खुल सकीं।';
}
