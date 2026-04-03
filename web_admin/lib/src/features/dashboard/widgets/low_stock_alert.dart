import 'package:flutter/material.dart';
import '../providers/dashboard_provider.dart';

class LowStockAlert extends StatelessWidget {
  final List<LowStockProduct> products;

  const LowStockAlert({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 48),
            SizedBox(height: 16),
            Text('All products have sufficient stock!'),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: products.length > 5 ? 5 : products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ListTile(
          leading: product.imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 48,
                      height: 48,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                )
              : Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.inventory),
                ),
          title: Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            product.stock == 0 ? 'Out of stock' : '${product.stock} items left',
            style: TextStyle(
              color: product.stock == 0 ? Colors.red : Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: _buildStockIndicator(product.stock),
        );
      },
    );
  }

  Widget _buildStockIndicator(int stock) {
    Color color;
    IconData icon;
    
    if (stock == 0) {
      color = Colors.red;
      icon = Icons.error;
    } else if (stock <= 5) {
      color = Colors.orange;
      icon = Icons.warning;
    } else {
      color = Colors.amber;
      icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
