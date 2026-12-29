import 'package:get/get.dart';

class AppStrings extends Translations {
  // Static Keys for compile-time safety
  static const String appName = 'app_name';
  static const String iptvStream = 'iptv_stream';
  static const String categories = 'categories';
  static const String favorites = 'favorites';
  static const String channels = 'channels';
  static const String noChannelsFound = 'no_channels_found';
  static const String searchChannels = 'search_channels';
  static const String offlineBanner = 'offline_banner';
  static const String nowPlaying = 'now_playing';
  static const String upNext = 'up_next';
  static const String noFavoritesYet = 'no_favorites_yet';
  static const String clearCache = 'clear_cache';
  static const String cacheCleared = 'cache_cleared';
  static const String couldNotLoadChannels = 'could_not_load_channels';

  // Navigation
  static const String home = 'home';
  static const String search = 'search';
  static const String settings = 'settings';

  // Actions & States
  static const String continueText = 'continue';
  static const String submit = 'submit';
  static const String cancel = 'cancel';
  static const String save = 'save';
  static const String edit = 'edit';
  static const String delete = 'delete';
  static const String retry = 'retry';
  static const String success = 'success';
  static const String error = 'error';
  static const String warning = 'warning';
  static const String info = 'info';

  // Search
  static const String searchHint = 'search_hint';
  static const String searchResults = 'search_results';
  static const String noResults = 'no_results';
  static const String typeToSearch = 'type_to_search';

  // Settings & Theme
  static const String appearance = 'appearance';
  static const String darkMode = 'dark_mode';
  static const String lightMode = 'light_mode';
  static const String language = 'language';
  static const String english = 'english';
  static const String bengali = 'bengali';
  static const String primaryColor = 'primary_color';
  static const String aboutApp = 'about_app';
  static const String version = 'version';

  // Common Screens
  static const String networkError = 'network_error';
  static const String networkErrorSub = 'network_error_sub';
  static const String emptyTitle = 'empty_title';
  static const String emptySub = 'empty_sub';
  static const String notFoundTitle = 'not_found_title';
  static const String notFoundSub = 'not_found_sub';
  static const String backToHome = 'back_to_home';
  static const String webview = 'webview';

  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': _en,
        'bn_BD': _bn,
      };

  static const Map<String, String> _en = {
    appName: 'Tivaly',
    iptvStream: 'Tivaly',
    categories: 'Categories',
    favorites: 'Favorites',
    channels: 'Channels',
    noChannelsFound: 'No channels found',
    searchChannels: 'Search channels...',
    offlineBanner: 'Offline — showing cached channels where available',
    nowPlaying: 'Now Playing',
    upNext: 'Up Next',
    noFavoritesYet:
        'No favorites yet.\nTap the heart icon on any channel to save it.',
    clearCache: 'Clear Playlist Cache',
    cacheCleared: 'Playlist cache cleared successfully',
    couldNotLoadChannels:
        'Could not load channels. Check your connection and try again.',
    home: 'Home',
    search: 'Search',
    settings: 'Settings',
    continueText: 'Continue',
    submit: 'Submit',
    cancel: 'Cancel',
    save: 'Save Changes',
    edit: 'Edit',
    delete: 'Delete',
    retry: 'Try Again',
    success: 'Success',
    error: 'Error',
    warning: 'Warning',
    info: 'Information',
    searchHint: 'Search live TV channels...',
    searchResults: 'Search Results',
    noResults: 'No matches found',
    typeToSearch: 'Type keywords above to begin searching',
    appearance: 'Appearance',
    darkMode: 'Dark Mode',
    lightMode: 'Light Mode',
    language: 'Language',
    english: 'English',
    bengali: 'বাংলা (Bengali)',
    primaryColor: 'Primary Accent Color',
    aboutApp: 'About Tivaly',
    version: 'Version 1.0.0',
    networkError: 'No Internet Connection',
    networkErrorSub:
        'Please check your connection and tap retry to load again.',
    emptyTitle: 'No Records Found',
    emptySub: 'There is nothing here yet.',
    notFoundTitle: 'Page Not Found',
    notFoundSub: 'The page you are looking for does not exist.',
    backToHome: 'Back to Home',
    webview: 'Web Browser',
  };

  static const Map<String, String> _bn = {
    appName: 'টিভালি',
    iptvStream: 'টিভালি',
    categories: 'ক্যাটেগরি',
    favorites: 'প্রিয় চ্যানেল',
    channels: 'চ্যানেলসমূহ',
    noChannelsFound: 'কোন চ্যানেল পাওয়া যায়নি',
    searchChannels: 'চ্যানেল খুঁজুন...',
    offlineBanner: 'অফলাইন — ক্যাশ করা চ্যানেল প্রদর্শিত হচ্ছে',
    nowPlaying: 'এখন চলছে',
    upNext: 'পরবর্তী চ্যানেল',
    noFavoritesYet:
        'এখনো কোন প্রিয় চ্যানেল নেই।\nসংরক্ষণ করতে হার্ট আইকনে ট্যাপ করুন।',
    clearCache: 'ক্যাশ মুছে ফেলুন',
    cacheCleared: 'প্লেলিস্ট ক্যাশ সফলভাবে মুছে ফেলা হয়েছে',
    couldNotLoadChannels: 'চ্যানেল লোড করা যায়নি। ইন্টারনেট সংযোগ চেক করুন।',
    home: 'হোম',
    search: 'অনুসন্ধান',
    settings: 'সেটিংস',
    continueText: 'চালিয়ে যান',
    submit: 'সাবমিট করুন',
    cancel: 'বাতিল',
    save: 'সংরক্ষণ করুন',
    edit: 'সম্পাদনা',
    delete: 'মুছুন',
    retry: 'আবার চেষ্টা করুন',
    success: 'সফল',
    error: 'ত্রুটি',
    warning: 'সতর্কতা',
    info: 'তথ্য',
    searchHint: 'লাইভ টিভি চ্যানেল খুঁজুন...',
    searchResults: 'অনুসন্ধানের ফলাফল',
    noResults: 'কোন ফলাফল পাওয়া যায়নি',
    typeToSearch: 'অনুসন্ধান শুরু করতে টাইপ করুন',
    appearance: 'চেহারা ও রূপ',
    darkMode: 'ডার্ক মোড',
    lightMode: 'লাইট মোড',
    language: 'ভাষা',
    english: 'ইংরেজি (English)',
    bengali: 'বাংলা',
    primaryColor: 'মূল রঙ',
    aboutApp: 'টিভালি সম্পর্কে',
    version: 'সংস্করণ ১.০.০',
    networkError: 'ইন্টারনেট সংযোগ নেই',
    networkErrorSub: 'আপনার সংযোগ চেক করুন এবং পুনরায় চেষ্টা করতে ট্যাপ করুন।',
    emptyTitle: 'কোন তথ্য নেই',
    emptySub: 'এখানে এখনও কিছু নেই।',
    notFoundTitle: 'পৃষ্ঠাটি পাওয়া যায়নি',
    notFoundSub: 'আপনি যে পৃষ্ঠাটি খুঁজছেন তা বিদ্যমান নেই বা সরানো হয়েছে।',
    backToHome: 'হোমে ফিরে যান',
    webview: 'ওয়েব ব্রাউজার',
  };
}
