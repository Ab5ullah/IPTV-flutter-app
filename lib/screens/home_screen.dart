import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/iptv_provider.dart';
import '../models/channel.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final provider = Provider.of<IptvProvider>(context, listen: false);
        switch (_tabController.index) {
          case 0:
            provider.filterByContentType('all');
            break;
          case 1:
            provider.filterByContentType('movie');
            break;
          case 2:
            provider.filterByContentType('series');
            break;
        }
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<IptvProvider>(context, listen: false).loadData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text(
          'IPTV Channels',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: _showCountryFilter,
            tooltip: 'Filter by Country',
          ),
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: _showCategoryFilter,
            tooltip: 'Filter by Category',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'All Channels', icon: Icon(Icons.tv, size: 20)),
            Tab(text: 'Movies', icon: Icon(Icons.movie, size: 20)),
            Tab(text: 'Series', icon: Icon(Icons.live_tv, size: 20)),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(child: _buildChannelList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.black,
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search channels...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white),
                  onPressed: () {
                    _searchController.clear();
                    Provider.of<IptvProvider>(context, listen: false)
                        .searchChannels('');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey[800],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        onChanged: (value) {
          setState(() {});
          Provider.of<IptvProvider>(context, listen: false).searchChannels(value);
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    return Consumer<IptvProvider>(
      builder: (context, provider, child) {
        if (provider.selectedCategory == null && provider.selectedCountry == null) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (provider.selectedCategory != null) ...[
                  Chip(
                    avatar: const Icon(Icons.category, size: 18, color: Colors.white),
                    label: Text(provider.selectedCategory!),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      provider.filterByCategory(null);
                    },
                    backgroundColor: Colors.blue[700],
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                ],
                if (provider.selectedCountry != null) ...[
                  Chip(
                    avatar: const Icon(Icons.flag, size: 18, color: Colors.white),
                    label: Text(_getCountryName(provider.selectedCountry!, provider)),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      provider.filterByCountry(null);
                    },
                    backgroundColor: Colors.green[700],
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _getCountryName(String countryCode, IptvProvider provider) {
    if (provider.countryMap.containsKey(countryCode)) {
      return provider.countryMap[countryCode]['name'] ?? countryCode;
    }
    return countryCode;
  }

  Widget _buildChannelList() {
    return Consumer<IptvProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blue),
          );
        }

        if (provider.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    provider.errorMessage,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => provider.loadData(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (provider.channels.isEmpty) {
          return const Center(
            child: Text(
              'No channels found',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          itemCount: provider.channels.length,
          padding: const EdgeInsets.only(bottom: 16),
          itemBuilder: (context, index) {
            final channel = provider.channels[index];
            return _buildChannelCard(channel, provider);
          },
        );
      },
    );
  }

  Widget _buildChannelCard(Channel channel, IptvProvider provider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[850],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          final streams = provider.getStreamsForChannel(channel.id);
          if (streams.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No streams available for this channel'),
                backgroundColor: Colors.orange,
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PlayerScreen(
                  channel: channel,
                  streams: streams,
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildChannelLogo(channel.logo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (channel.network != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        channel.network!,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (channel.categories.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: channel.categories.take(3).map((category) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue[700],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill, color: Colors.blue, size: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelLogo(String? logo) {
    if (logo == null || logo.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[700],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.tv, color: Colors.white, size: 30),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: logo,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 60,
          height: 60,
          color: Colors.grey[700],
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[700],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.tv, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  void _showCategoryFilter() {
    final provider = Provider.of<IptvProvider>(context, listen: false);
    final categories = provider.categories;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.category, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Filter by Category',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (categories.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No categories available',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return ListTile(
                          title: const Text(
                            'All Categories',
                            style: TextStyle(color: Colors.white),
                          ),
                          leading: const Icon(Icons.clear_all, color: Colors.blue),
                          selected: provider.selectedCategory == null,
                          selectedTileColor: Colors.blue.withValues(alpha: 0.2),
                          onTap: () {
                            provider.filterByCategory(null);
                            Navigator.pop(context);
                          },
                        );
                      }
                      final category = categories[index - 1];
                      return ListTile(
                        title: Text(
                          category,
                          style: const TextStyle(color: Colors.white),
                        ),
                        leading: const Icon(Icons.category, color: Colors.blue),
                        selected: provider.selectedCategory == category,
                        selectedTileColor: Colors.blue.withValues(alpha: 0.2),
                        onTap: () {
                          provider.filterByCategory(category);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCountryFilter() {
    final provider = Provider.of<IptvProvider>(context, listen: false);
    final countries = provider.countries;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.language, color: Colors.green),
                  const SizedBox(width: 8),
                  const Text(
                    'Filter by Country',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (countries.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No countries available',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: countries.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return ListTile(
                          title: const Text(
                            'All Countries',
                            style: TextStyle(color: Colors.white),
                          ),
                          leading: const Icon(Icons.public, color: Colors.green),
                          selected: provider.selectedCountry == null,
                          selectedTileColor: Colors.green.withValues(alpha: 0.2),
                          onTap: () {
                            provider.filterByCountry(null);
                            Navigator.pop(context);
                          },
                        );
                      }
                      final countryCode = countries[index - 1];
                      final countryName = _getCountryName(countryCode, provider);
                      return ListTile(
                        title: Text(
                          countryName,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          countryCode.toUpperCase(),
                          style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        ),
                        leading: const Icon(Icons.flag, color: Colors.green),
                        selected: provider.selectedCountry == countryCode,
                        selectedTileColor: Colors.green.withValues(alpha: 0.2),
                        onTap: () {
                          provider.filterByCountry(countryCode);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
