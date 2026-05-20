import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/api_service.dart';
import 'product_detail_screen.dart'; // We will edit this file to be the Anime Detail Screen

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _animeList = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchAnime();
  }

  Future<void> _fetchAnime() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
      final data = await ApiService.fetchAllAnime();
      setState(() {
        _animeList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CustomPaint(
              size: const Size(24, 24),
              painter: SpiralPainterMini(),
            ),
            const SizedBox(width: 8),
            Text(
              'Keripikroll',
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAnime,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Gagal memuat data anime',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(_errorMessage, textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchAnime,
                        child: const Text('Coba Lagi'),
                      )
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchAnime,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.58,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _animeList.length,
                    itemBuilder: (context, index) {
                      final anime = _animeList[index];
                      final id = anime['id'] ?? '';
                      final attr = anime['attributes'] ?? {};
                      
                      final titles = attr['titles'] ?? {};
                      final title = titles['en_jp'] ?? attr['canonicalTitle'] ?? 'No Title';
                      
                      final rating = attr['averageRating'] ?? '0.0';
                      final ageRating = attr['ageRating'] ?? 'N/A';
                      final episodeCount = attr['episodeCount']?.toString() ?? 'N/A';
                      
                      final posterImageMap = attr['posterImage'] ?? {};
                      final posterImage = posterImageMap['medium'] ?? posterImageMap['original'] ?? '';

                      return GestureDetector(
                        onTap: () {
                          // Pindah ke halaman detail anime dengan ID anime
                          Get.to(() => ProductDetailScreen(productIdString: id));
                        },
                        child: Card(
                          color: const Color(0xFF1E1E1E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          clipBehavior: Clip.antiAlias,
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Poster Image
                              Expanded(
                                child: posterImage.isNotEmpty
                                    ? Image.network(
                                        posterImage,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Center(child: Icon(Icons.broken_image, size: 50)),
                                      )
                                    : const Center(child: Icon(Icons.broken_image, size: 50)),
                              ),
                              // Content Info
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title
                                    Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // Age Rating & Episode Count
                                    Text(
                                      '$ageRating • $episodeCount Episodes',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Rating
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          rating,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.amber,
                                          ),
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
                    },
                  ),
                ),
    );
  }
}

class SpiralPainterMini extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    
    final rect1 = Rect.fromCircle(center: center, radius: size.width * 0.38);
    canvas.drawArc(rect1, 0, 4.5, false, paint);

    final rect2 = Rect.fromCircle(center: center, radius: size.width * 0.22);
    canvas.drawArc(rect2, 3.14, 4.2, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
