import 'package:flutter/material.dart';
import '../models/channel.dart';
import '../models/stream.dart';
import '../services/iptv_service.dart';

class IptvProvider with ChangeNotifier {
  final IptvService _service = IptvService();

  List<Channel> _channels = [];
  List<StreamModel> _streams = [];
  List<Channel> _filteredChannels = [];
  Map<String, dynamic> _categoryMap = {};
  Map<String, dynamic> _countryMap = {};

  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedCountry;
  String _contentType = 'all'; // all, movie, series

  List<Channel> get channels => _filteredChannels;
  List<StreamModel> get streams => _streams;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedCountry => _selectedCountry;
  String get contentType => _contentType;
  Map<String, dynamic> get categoryMap => _categoryMap;
  Map<String, dynamic> get countryMap => _countryMap;

  List<String> get categories {
    final Set<String> categorySet = {};
    for (var channel in _channels) {
      categorySet.addAll(channel.categories);
    }
    final list = categorySet.toList();
    list.sort();
    return list;
  }

  List<String> get countries {
    final Set<String> countrySet = {};
    for (var channel in _channels) {
      if (channel.country != null && channel.country!.isNotEmpty) {
        countrySet.add(channel.country!);
      }
    }
    final list = countrySet.toList();
    list.sort();
    return list;
  }

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Fetch all data in parallel
      final results = await Future.wait([
        _service.fetchChannels(),
        _service.fetchStreams(),
        _service.fetchCategories(),
        _service.fetchCountries(),
      ]);

      _channels = results[0] as List<Channel>;
      _streams = results[1] as List<StreamModel>;
      _categoryMap = results[2] as Map<String, dynamic>;
      _countryMap = results[3] as Map<String, dynamic>;

      // Filter out adult channels and channels without streams
      _channels = _service.filterChannels(
        _channels,
        _streams,
        excludeNsfw: true,
        excludeClosed: true,
        requireStream: true,
      );

      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchChannels(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void filterByCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void filterByCountry(String? country) {
    _selectedCountry = country;
    _applyFilters();
    notifyListeners();
  }

  void filterByContentType(String type) {
    _contentType = type;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredChannels = _channels.where((channel) {
      // Search filter
      final matchesSearch = _searchQuery.isEmpty ||
          channel.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (channel.network?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      // Category filter
      final matchesCategory = _selectedCategory == null ||
          channel.categories.contains(_selectedCategory);

      // Country filter
      final matchesCountry = _selectedCountry == null ||
          channel.country == _selectedCountry;

      // Content type filter
      bool matchesContentType = true;
      if (_contentType == 'movie') {
        matchesContentType = channel.categories.any((cat) =>
            cat.toLowerCase().contains('movie') ||
            cat.toLowerCase().contains('classic'));
      } else if (_contentType == 'series') {
        matchesContentType = channel.categories.any((cat) =>
            cat.toLowerCase().contains('series') ||
            cat.toLowerCase().contains('show'));
      }

      return matchesSearch &&
          matchesCategory &&
          matchesCountry &&
          matchesContentType;
    }).toList();
  }

  List<StreamModel> getStreamsForChannel(String channelId) {
    return _service.getStreamsForChannel(_streams, channelId);
  }
}
