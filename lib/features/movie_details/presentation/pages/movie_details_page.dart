import 'package:flutter/material.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';

class MovieDetailsPage extends StatefulWidget {
  const MovieDetailsPage({super.key, required this.movie});

  final MovieEntity movie;

  @override
  State<MovieDetailsPage> createState() => _MovieDetailsPageState();
}

class _MovieDetailsPageState extends State<MovieDetailsPage> {
  late Future<Map<String, dynamic>> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  Future<Map<String, dynamic>> _loadDetails() async {
    final response = await DioClient.client.get<Map<String, dynamic>>(
      'https://movies-api.accel.li/api/v2/movie_details.json',
      queryParameters: {'movie_id': widget.movie.id},
    );
    final body = response.data;
    final movie = (body?['data'] as Map<String, dynamic>?)?['movie'];
    if (body?['status'] != 'ok' || movie is! Map<String, dynamic>) {
      throw const FormatException('Unable to load movie details');
    }
    return movie;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Movie Details')),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(child: TextButton(
            onPressed: () => setState(() => _details = _loadDetails()),
            child: const Text('Could not load movie details. Retry'),
          ));
        }
        final movie = snapshot.data!;
        final image = movie['large_cover_image'] as String? ?? widget.movie.image;
        final description = movie['description_full'] as String? ?? '';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(image, errorBuilder: (_, _, _) => const Icon(Icons.movie_outlined, size: 100)),
              ),
            )),
            const SizedBox(height: 16),
            Text(movie['title_long']?.toString() ?? movie['title']?.toString() ?? '', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Rating: ${movie['rating'] ?? widget.movie.rating}', style: const TextStyle(color: AppColors.primary)),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(description),
            ],
          ],
        );
      },
    ),
  );
}
