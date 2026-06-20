import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/app_backend_service.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<bool>(
        future: AppBackendService.instance.isLoggedIn(),
        builder: (context, sessionSnapshot) {
          if (sessionSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!(sessionSnapshot.data ?? false)) {
            return const Center(child: Text('Please login to see favorites'));
          }

          return StreamBuilder<List<Article>>(
            stream: AppBackendService.instance.watchFavorites(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final favorites = snapshot.data ?? <Article>[];
              if (favorites.isEmpty) {
                return const Center(child: Text('No favorites yet'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  return _buildFavoriteCard(favorites[index], context);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFavoriteCard(Article article, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(article: article),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: article.imageUrl != null
                  ? Image.network(
                      article.imageUrl!,
                      width: 120,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 120,
                          height: 100,
                          color: Colors.deepPurple.shade100,
                          child: const Icon(Icons.newspaper, size: 40),
                        );
                      },
                    )
                  : Container(
                      width: 120,
                      height: 100,
                      color: Colors.deepPurple.shade100,
                      child: const Icon(Icons.newspaper, size: 40),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.newsSite != null)
                      Text(
                        article.newsSite!,
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
