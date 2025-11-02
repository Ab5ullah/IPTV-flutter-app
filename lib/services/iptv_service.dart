import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/channel.dart';
import '../models/stream.dart';

class IptvService {
  static const String channelsUrl =
      'https://iptv-org.github.io/api/channels.json';
  static const String streamsUrl =
      'https://iptv-org.github.io/api/streams.json';
  static const String categoriesUrl =
      'https://iptv-org.github.io/api/categories.json';
  static const String countriesUrl =
      'https://iptv-org.github.io/api/countries.json';

  Future<List<Channel>> fetchChannels() async {
    try {
      final response = await http.get(Uri.parse(channelsUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Channel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load channels');
      }
    } catch (e) {
      throw Exception('Error fetching channels: $e');
    }
  }

  Future<List<StreamModel>> fetchStreams() async {
    try {
      final response = await http.get(Uri.parse(streamsUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => StreamModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load streams');
      }
    } catch (e) {
      throw Exception('Error fetching streams: $e');
    }
  }

  Future<Map<String, dynamic>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse(categoriesUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final Map<String, dynamic> categoryMap = {};
        for (var item in data) {
          categoryMap[item['id']] = item['name'];
        }
        return categoryMap;
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<Map<String, dynamic>> fetchCountries() async {
    try {
      final response = await http.get(Uri.parse(countriesUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final Map<String, dynamic> countryMap = {};
        for (var item in data) {
          countryMap[item['code']] = {
            'name': item['name'],
            'flag': item['flag'],
          };
        }
        return countryMap;
      } else {
        throw Exception('Failed to load countries');
      }
    } catch (e) {
      throw Exception('Error fetching countries: $e');
    }
  }

  List<StreamModel> getStreamsForChannel(
      List<StreamModel> streams, String channelId) {
    return streams.where((stream) => stream.channel == channelId).toList();
  }

  List<Channel> filterChannels(
    List<Channel> channels,
    List<StreamModel> streams, {
    bool excludeNsfw = true,
    bool excludeClosed = true,
    bool requireStream = true,
  }) {
    return channels.where((channel) {
      // Filter out NSFW (adult) channels
      if (excludeNsfw && channel.isNsfw) {
        return false;
      }

      // Filter out closed channels
      if (excludeClosed && channel.isClosed) {
        return false;
      }

      // Filter out channels without live streams
      if (requireStream) {
        final hasStream = streams.any((stream) => stream.channel == channel.id);
        if (!hasStream) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
