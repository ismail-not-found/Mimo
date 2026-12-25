/// Mimo — Anılar ekranı.
/// Geçmiş notların listesi, tarih bazlı gruplama, favorileme, silme ve arama.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  String _searchQuery = '';

  // Fake data — sonraki adımda Supabase'den yüklenecek
  final List<MemoryItem> _allMemories = [
    MemoryItem(
      id: '1',
      type: 'received',
      senderNickname: 'Arkadaşın',
      content: "Bugün harika bir gün olacak!",
      imageUrl: null,
      paperColor: AppColors.warmCream,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isFavorite: true,
    ),
    MemoryItem(
      id: '2',
      type: 'sent',
      senderNickname: 'Sen',
      content: "Sen de harika bir gün geçir ❤️",
      imageUrl: null,
      paperColor: AppColors.primaryPink,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isFavorite: false,
    ),
    MemoryItem(
      id: '3',
      type: 'received',
      senderNickname: 'Arkadaşın',
      content: null,
      imageUrl: 'assets/images/sample_drawing.png',
      paperColor: AppColors.pastelLavender,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isFavorite: true,
    ),
    MemoryItem(
      id: '4',
      type: 'received',
      senderNickname: 'Arkadaşın',
      content: "Seninle olmak güzel!",
      imageUrl: null,
      paperColor: AppColors.pastelYellow,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      isFavorite: false,
    ),
  ];

  List<MemoryItem> get _filteredMemories {
    return _allMemories.where((m) {
      final query = _searchQuery.toLowerCase();
      return m.content?.toLowerCase().contains(query) ?? false ||
          m.senderNickname.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Anılar'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Arama
          Padding(
            padding: const EdgeInsets.all(AppDimens.spacingM),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Anılarında ara...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.cardBackground,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                  borderSide: BorderSide(color: AppColors.dividerColor, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                  borderSide: BorderSide(color: AppColors.dividerColor, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                  borderSide: BorderSide(color: AppColors.primaryPink, width: 2),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: AppDimens.spacingM),

          // Liste
          Expanded(
            child: _filteredMemories.isEmpty
                ? const _EmptyMemories()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingM),
                    itemCount: _filteredMemories.length,
                    itemBuilder: (context, index) {
                      final memory = _filteredMemories[index];
                      return _MemoryCard(memory: memory);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MemoryItem {
  final String id;
  final String type; // 'sent' | 'received'
  final String senderNickname;
  final String? content;
  final String? imageUrl;
  final Color paperColor;
  final DateTime createdAt;
  final bool isFavorite;

  MemoryItem({
    required this.id,
    required this.type,
    required this.senderNickname,
    this.content,
    this.imageUrl,
    required this.paperColor,
    required this.createdAt,
    required this.isFavorite,
  });
}

class _MemoryCard extends StatelessWidget {
  final MemoryItem memory;

  const _MemoryCard({required this.memory});

  @override
  Widget build(BuildContext context) {
    final isReceived = memory.type == 'received';

    return PaperCard(
      margin: const EdgeInsets.only(bottom: AppDimens.spacingM),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        onTap: () {
          // Not detayı açılacak (yakında)
        },
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.pastelLavender,
                    child: Text(
                      memory.senderNickname.isNotEmpty
                          ? memory.senderNickname[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontSize: 12, color: AppColors.darkText),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingS),
                  Expanded(
                    child: Text(
                      memory.senderNickname,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      memory.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: memory.isFavorite ? AppColors.primaryPink : AppColors.darkText.withValues(alpha: 0.4),
                    ),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.accentPink),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacingM),
              if (memory.imageUrl != null)
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                    border: Border.all(color: AppColors.dividerColor),
                  ),
                  child: const Center(
                    child: Icon(Icons.image_rounded, size: 40, color: AppColors.darkText),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: memory.paperColor,
                    borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                  ),
                  child: Center(
                    child: Text(
                      memory.content ?? '',
                      style: const TextStyle(fontSize: 16, color: AppColors.darkText),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              const SizedBox(height: AppDimens.spacingM),
              Row(
                children: [
                  Text(
                    _formatDate(memory.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.darkText.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isReceived ? Icons.inbox_rounded : Icons.outbox_rounded,
                    size: 16,
                    color: AppColors.darkText.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return 'Bugün';
    if (difference.inDays == 1) return 'Dün';
    if (difference.inDays < 7) return '${difference.inDays} gün önce';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _EmptyMemories extends StatelessWidget {
  const _EmptyMemories();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 64, color: AppColors.darkText.withValues(alpha: 0.2)),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            'Henüz anın yok',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.darkText,
                ),
          ),
          const SizedBox(height: AppDimens.spacingS),
          Text(
            'Bir not gönderildiğinde burada görünecek.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.darkText.withValues(alpha: 0.6),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
