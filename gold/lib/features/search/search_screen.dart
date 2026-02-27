import 'package:flutter/material.dart';
import '../../routes/routes_name.dart';
import '../../theme/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = "";

  // Mock Data
  final List<String> _recentSearches = [
    "Diamond Ring",
    "Gold Necklace",
    "Bridal Set",
    "Silver Anklet",
  ];

  final List<String> _trendingTerms = [
    "Wedding",
    "Party Wear",
    "Gifts for Her",
    "Office Wear",
    "Rose Gold",
    "Gemstones",
  ];

  final List<Map<String, dynamic>> _searchResults = [
    {
      'title': 'Diamond Solitaire Ring',
      'price': '₹1,299',
      'image': 'https://picsum.photos/200?1',
      'rating': '4.8',
    },
    {
      'title': 'Gold Plated Necklace',
      'price': '₹349',
      'image': 'https://picsum.photos/200?2',
      'rating': '4.5',
    },
    {
      'title': 'Emerald Earrings',
      'price': '₹899',
      'image': 'https://picsum.photos/200?3',
      'rating': '4.9',
    },
    {
      'title': 'Silver Bracelet',
      'price': '₹150',
      'image': 'https://picsum.photos/200?4',
      'rating': '4.2',
    },
    {
      'title': 'Luxury Watch',
      'price': '₹2,500',
      'image': 'https://picsum.photos/200?5',
      'rating': '5.0',
    },
    {
      'title': 'Pearl Pendant',
      'price': '₹299',
      'image': 'https://picsum.photos/200?6',
      'rating': '4.7',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchQuery = "";
      _isSearching = false;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: Column(
          children: [
            // Search Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: AppColors.text(context)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        autofocus: true,
                        style: TextStyle(color: AppColors.text(context)),
                        decoration: InputDecoration(
                          hintText: "Search for jewelry...",
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          prefixIcon:
                              Icon(Icons.search, color: Colors.grey.shade500),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: _clearSearch,
                                  color: Colors.grey.shade500,
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: _isSearching ? _buildSearchResults() : _buildRecentAndTrending(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAndTrending() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Text(
            "Recent Searches",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 12),
          ..._recentSearches.map((term) => _buildRecentItem(term)),
          const SizedBox(height: 32),
        ],

        Text(
          "Trending Now",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _trendingTerms.map((term) => _buildTrendingChip(term)).toList(),
        ),
      ],
    );
  }

  Widget _buildRecentItem(String term) {
    return InkWell(
      onTap: () {
        _searchController.text = term;
        _onSearchChanged(term);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(Icons.history, color: Colors.grey.shade400, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                term,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.text(context).withValues(alpha: 0.8),
                ),
              ),
            ),
            Icon(Icons.north_west, color: Colors.grey.shade400, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingChip(String term) {
    return GestureDetector(
      onTap: () {
        _searchController.text = term;
        _onSearchChanged(term);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.green(context).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.green(context).withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          term,
          style: TextStyle(
            color: AppColors.green(context),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    // Filter logic can be added here, for now showing all mock results
    final filteredResults = _searchResults.where((item) {
      return item['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              "No results found",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Try searching for something else",
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.75,
        mainAxisExtent: 280,
      ),
      itemCount: filteredResults.length,
      itemBuilder: (context, index) {
        final item = filteredResults[index];
        return _buildProductCard(
          item['title'],
          item['price'],
          item['image'],
          item['rating'],
        );
      },
    );
  }

  Widget _buildProductCard(String title, String price, String imageUrl, String rating) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.productDetails,
          arguments: {'title': title, 'price': price, 'imageUrl': imageUrl},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      image: DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.favorite_border,
                        size: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppColors.text(context),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
