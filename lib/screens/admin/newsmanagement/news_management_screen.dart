import 'package:flutter/material.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class NewsManagementScreen extends StatefulWidget {
  const NewsManagementScreen({super.key});

  @override
  State<NewsManagementScreen> createState() => _NewsManagementScreenState();
}

class _NewsManagementScreenState extends State<NewsManagementScreen> {
  final List<News> _news = [
    News(
      id: '1',
      title: 'Company Annual Dinner 2024',
      content: 'Join us for our annual company dinner on December 15th, 2024 at Grand Ballroom.',
      author: 'HR Department',
      category: 'Event',
      publishDate: DateTime.now().subtract(const Duration(days: 2)),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      isPublished: true,
      imageUrl: 'https://picsum.photos/400/200?random=1',
    ),
    News(
      id: '2',
      title: 'New Health Insurance Benefits',
      content: 'We are excited to announce new health insurance benefits for all employees starting next month.',
      author: 'HR Department',
      category: 'Benefits',
      publishDate: DateTime.now().subtract(const Duration(days: 5)),
      expiryDate: DateTime.now().add(const Duration(days: 60)),
      isPublished: true,
      imageUrl: 'https://picsum.photos/400/200?random=2',
    ),
    News(
      id: '3',
      title: 'System Maintenance Notice',
      content: 'There will be scheduled system maintenance this weekend. Some services may be temporarily unavailable.',
      author: 'ICT Department',
      category: 'Maintenance',
      publishDate: DateTime.now().subtract(const Duration(days: 1)),
      expiryDate: DateTime.now().add(const Duration(days: 7)),
      isPublished: false,
      imageUrl: 'https://picsum.photos/400/200?random=3',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final publishedNews = _news.where((news) => news.isPublished).length;
    final draftNews = _news.where((news) => !news.isPublished).length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.article, color: AppColors.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    'News Management',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _addNewNews,
                    icon: const Icon(Icons.add),
                    label: const Text('Add News'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Statistics Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total News',
                  _news.length.toString(),
                  Colors.blue,
                  Icons.article,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Published',
                  publishedNews.toString(),
                  Colors.green,
                  Icons.public,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Drafts',
                  draftNews.toString(),
                  Colors.orange,
                  Icons.drafts,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // News List
          Expanded(
            child: ListView.builder(
              itemCount: _news.length,
              itemBuilder: (context, index) {
                final news = _news[index];
                return NewsCard(news: news);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addNewNews() {
    Helpers.showInfoDialog(
      context,
      title: 'Add New News',
      message: 'This feature will be implemented in the next update.',
    );
  }
}

class News {
  final String id;
  final String title;
  final String content;
  final String author;
  final String category;
  final DateTime publishDate;
  final DateTime expiryDate;
  final bool isPublished;
  final String? imageUrl;

  News({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.category,
    required this.publishDate,
    required this.expiryDate,
    required this.isPublished,
    this.imageUrl,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);
  bool get isActive => isPublished && !isExpired;
}

class NewsCard extends StatelessWidget {
  final News news;

  const NewsCard({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // News Image
          if (news.imageUrl != null)
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(news.imageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        news.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusChip(),
                  ],
                ),
                const SizedBox(height: 8),

                // Content
                Text(
                  news.content,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Metadata
                Row(
                  children: [
                    _buildMetaItem(
                      Icons.person,
                      news.author,
                    ),
                    const SizedBox(width: 16),
                    _buildMetaItem(
                      Icons.category,
                      news.category,
                    ),
                    const SizedBox(width: 16),
                    _buildMetaItem(
                      Icons.calendar_today,
                      news.publishDate.formattedDate,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Dates Information
                Row(
                  children: [
                    Expanded(
                      child: _buildDateInfo(
                        'Published',
                        news.publishDate.formattedDate,
                        Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _buildDateInfo(
                        'Expires',
                        news.expiryDate.formattedDate,
                        news.isExpired ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(
                          news.isPublished ? Icons.visibility_off : Icons.visibility,
                          size: 16,
                        ),
                        label: Text(news.isPublished ? 'Unpublish' : 'Publish'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.delete, size: 16),
                        label: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    String text;
    IconData icon;

    if (news.isExpired) {
      color = Colors.red;
      text = 'Expired';
      icon = Icons.error;
    } else if (!news.isPublished) {
      color = Colors.orange;
      text = 'Draft';
      icon = Icons.drafts;
    } else {
      color = Colors.green;
      text = 'Published';
      icon = Icons.public;
    }

    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text),
        ],
      ),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(fontSize: 12, color: color),
    );
  }

  Widget _buildMetaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDateInfo(String label, String date, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            date,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}