import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/pixpal_theme.dart';
import '../core/api_client.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  List<StoreItem> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStoreItems();
  }

  Future<void> _loadStoreItems() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final api = ref.read(apiClientProvider);
      final response = await api.listStoreItems();
      final data = Map<String, dynamic>.from(response.data as Map);
      final itemsData = data['items'] as List;

      setState(() {
        _items = itemsData.map((item) => StoreItem.fromJson(item)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _purchaseItem(StoreItem item) async {
    try {
      // In a real app, this would integrate with Google Play Billing or App Store
      // For now, we'll simulate a purchase
      await ref.read(apiClientProvider).verifyPurchase(
            platform: 'android', // Would be dynamic in real app
            receipt: 'receipt_${DateTime.now().millisecondsSinceEpoch}',
            itemId: item.id,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} purchased successfully!'),
            backgroundColor: PixPalTheme.accentColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Purchase failed: $e'),
            backgroundColor: PixPalTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorWidget(
                  error: _error!,
                  onRetry: _loadStoreItems,
                )
              : _items.isEmpty
                  ? const _EmptyStoreWidget()
                  : _StoreContent(
                      items: _items,
                      onPurchase: _purchaseItem,
                    ),
    );
  }
}

class StoreItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String category;

  const StoreItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
  });

  factory StoreItem.fromJson(Map<String, dynamic> json) {
    return StoreItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String,
      category: json['category'] as String,
    );
  }
}

class _StoreContent extends StatelessWidget {
  final List<StoreItem> items;
  final Function(StoreItem) onPurchase;

  const _StoreContent({
    required this.items,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Store',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Purchase items to enhance your character\'s experience',
            style: TextStyle(
              fontSize: 16,
              color: PixPalTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _StoreItemCard(
                  item: item,
                  onPurchase: () => onPurchase(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreItemCard extends StatelessWidget {
  final StoreItem item;
  final VoidCallback onPurchase;

  const _StoreItemCard({
    required this.item,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getCategoryColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    color: _getCategoryColor(),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.price.toStringAsFixed(2)} ${item.currency}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: PixPalTheme.accentColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: onPurchase,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getCategoryColor(),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Buy'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (item.category) {
      case 'health':
        return Icons.favorite;
      case 'energy':
        return Icons.flash_on;
      case 'cosmetic':
        return Icons.palette;
      case 'special':
        return Icons.star;
      default:
        return Icons.shopping_bag;
    }
  }

  Color _getCategoryColor() {
    switch (item.category) {
      case 'health':
        return PixPalTheme.hpColor;
      case 'energy':
        return PixPalTheme.secondaryColor;
      case 'cosmetic':
        return PixPalTheme.playfulColor;
      case 'special':
        return PixPalTheme.accentColor;
      default:
        return PixPalTheme.warningColor;
    }
  }
}

class _EmptyStoreWidget extends StatelessWidget {
  const _EmptyStoreWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store,
            size: 64,
            color: PixPalTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'Store is Empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: PixPalTheme.textSecondary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'No items available at the moment',
            style: TextStyle(
              fontSize: 16,
              color: PixPalTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: PixPalTheme.errorColor,
          ),
          const SizedBox(height: 16),
          const Text(
            'Failed to Load Store',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: PixPalTheme.errorColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: const TextStyle(
              fontSize: 16,
              color: PixPalTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
