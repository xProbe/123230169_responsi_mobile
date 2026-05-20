import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_service.dart';
import '../models/favorite_anime.dart';
import '../services/notification_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productIdString; // Kitsu anime ID as String

  const ProductDetailScreen({Key? key, required this.productIdString}) : super(key: key);

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Map<String, dynamic>? _animeDetail;
  bool _isLoading = true;
  String _errorMessage = '';
  String _username = '';
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadUserAndFetchDetail();
  }

  Future<void> _loadUserAndFetchDetail() async {
    try {
      // 1. Get current username
      SharedPreferences prefs = await SharedPreferences.getInstance();
      _username = prefs.getString('username') ?? 'User';

      // 2. Fetch anime detail from API
      final data = await ApiService.fetchAnimeDetail(widget.productIdString);
      
      setState(() {
        _animeDetail = data;
        _isLoading = false;
      });

      // 3. Check if favorite
      _checkIfFavorite();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _checkIfFavorite() {
    if (_animeDetail == null) return;
    final box = Hive.box<FavoriteAnime>('favoriteBox');
    final uniqueKey = "$_username-${widget.productIdString}";
    setState(() {
      _isFavorite = box.containsKey(uniqueKey);
    });
  }

  Future<void> _toggleFavorite() async {
    if (_animeDetail == null) return;

    final box = Hive.box<FavoriteAnime>('favoriteBox');
    final uniqueKey = "$_username-${widget.productIdString}";
    final attr = _animeDetail!['attributes'] ?? {};
    final titles = attr['titles'] ?? {};
    final title = titles['en_jp'] ?? attr['canonicalTitle'] ?? 'No Title';

    if (_isFavorite) {
      // Remove from favorites
      await box.delete(uniqueKey);
      setState(() {
        _isFavorite = false;
      });

      // Trigger notification
      try {
        await NotificationService.showNotification(
          title: "💔 Dihapus!",
          body: "$title telah dihapus dari daftar favorit Anda.",
        );
      } catch (e) {
        print("Gagal memicu notifikasi: $e");
      }

      Get.snackbar(
        'Berhasil',
        'Dihapus dari daftar favorit',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } else {
      // Add to favorites
      final posterImageMap = attr['posterImage'] ?? {};
      final posterImage = posterImageMap['medium'] ?? posterImageMap['original'] ?? '';
      final rating = attr['averageRating'] ?? '0.0';
      final ageRating = attr['ageRating'] ?? 'N/A';
      final episodeCount = attr['episodeCount'] ?? 0;

      final favItem = FavoriteAnime(
        id: widget.productIdString,
        title: title,
        rating: rating,
        posterImage: posterImage,
        username: _username,
        ageRating: ageRating,
        episodeCount: episodeCount,
      );

      await box.put(uniqueKey, favItem);
      setState(() {
        _isFavorite = true;
      });

      // Trigger notification
      try {
        await NotificationService.showNotification(
          title: "❤️ Difavoritkan!",
          body: "$title telah ditambahkan ke daftar favorit Anda.",
        );
      } catch (e) {
        print("Gagal memicu notifikasi: $e");
      }

      Get.snackbar(
        'Berhasil',
        'Ditambahkan ke daftar favorit',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final attr = _animeDetail?['attributes'] ?? {};
    final titles = attr['titles'] ?? {};
    final title = titles['en_jp'] ?? attr['canonicalTitle'] ?? 'Detail Anime';
    
    // Images
    final coverImageMap = attr['coverImage'] ?? {};
    final coverImage = coverImageMap['large'] ?? coverImageMap['original'];
    final posterImageMap = attr['posterImage'] ?? {};
    final posterImage = posterImageMap['large'] ?? posterImageMap['original'] ?? '';

    // Choose Hero Image (Cover image is prioritized, fallback to poster)
    final heroImage = coverImage ?? posterImage;

    final rating = attr['averageRating'] ?? '0.0';
    final ageRating = attr['ageRating'] ?? 'N/A';
    final episodeCount = attr['episodeCount']?.toString() ?? 'N/A';
    final synopsis = attr['synopsis'] ?? attr['description'] ?? 'Tidak ada sinopsis.';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Detail'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Gagal memuat detail anime',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(_errorMessage, textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadUserAndFetchDetail,
                        child: const Text('Coba Lagi'),
                      )
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Cover Image
                      heroImage != null && heroImage.isNotEmpty
                          ? Image.network(
                              heroImage,
                              width: double.infinity,
                              height: 250,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 250,
                                color: Colors.grey.shade900,
                                child: const Center(
                                  child: Icon(Icons.broken_image, size: 80, color: Colors.grey),
                                ),
                              ),
                            )
                          : Container(
                              height: 250,
                              color: Colors.grey.shade900,
                              child: const Center(
                                child: Icon(Icons.movie, size: 80, color: Colors.grey),
                              ),
                            ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Anime Name
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Rating
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  rating,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Age Rating & Episode Count
                            Text(
                              '$ageRating • $episodeCount Episodes',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Action Buttons: Nonton and Favorite
                            Row(
                              children: [
                                // Play (Nonton) Button
                                Expanded(
                                  child: SizedBox(
                                    height: 48,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Get.snackbar(
                                          'Nonton',
                                          'Fitur streaming bersifat statis.',
                                          snackPosition: SnackPosition.BOTTOM,
                                          backgroundColor: Colors.orange.shade800,
                                          colorText: Colors.white,
                                        );
                                      },
                                      icon: const Icon(Icons.play_arrow, color: Colors.white),
                                      label: const Text(
                                        'Nonton',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange.shade800,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Favorite Button
                                Container(
                                  height: 48,
                                  width: 54,
                                  child: TextButton(
                                    onPressed: _toggleFavorite,
                                    style: TextButton.styleFrom(
                                      backgroundColor: _isFavorite
                                          ? Colors.orange.shade800
                                          : const Color(0xFF1E1E1E),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                          color: _isFavorite
                                              ? Colors.orange.shade800
                                              : Colors.grey.shade800,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    child: Icon(
                                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Overview Section
                            const Text(
                              'Overview',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Synopsis
                            Text(
                              synopsis,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.grey.shade300,
                              ),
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
