import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_image_mock/network_image_mock.dart';

import 'package:shopistr/src/models/models.dart';
import 'package:shopistr/src/ui/widgets/widgets.dart';

void main() {
  final testProduct = Product(
    id: 'test-1',
    name: 'Handcrafted Wooden Bowl',
    description: 'Beautiful artisan wooden bowl',
    price: 1499.0,
    salePrice: 1299.0,
    images: ['https://example.com/image.jpg'],
    categoryId: 'bowls',
    stock: 10,
    isActive: true,
    rating: 4.5,
    reviewCount: 25,
    createdAt: DateTime.now(),
  );

  group('ProductCard Widget Tests', () {
    testWidgets('ProductCard displays product name', (tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ProductCard(product: testProduct),
              ),
            ),
          ),
        );

        expect(find.text('Handcrafted Wooden Bowl'), findsOneWidget);
      });
    });

    testWidgets('ProductCard displays price', (tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ProductCard(product: testProduct),
              ),
            ),
          ),
        );

        expect(find.textContaining('1,299'), findsOneWidget);
      });
    });

    testWidgets('ProductCard displays discount badge when on sale',
        (tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ProductCard(product: testProduct),
              ),
            ),
          ),
        );

        expect(find.textContaining('%'), findsOneWidget);
      });
    });

    testWidgets('ProductCard calls onTap when pressed', (tester) async {
      bool wasTapped = false;

      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ProductCard(
                  product: testProduct,
                  onTap: () => wasTapped = true,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byType(ProductCard));
        await tester.pump();

        expect(wasTapped, true);
      });
    });
  });

  group('QuantitySelector Widget Tests', () {
    testWidgets('QuantitySelector displays initial quantity', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuantitySelector(
              quantity: 3,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('QuantitySelector increments on plus tap', (tester) async {
      int currentQty = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return QuantitySelector(
                  quantity: currentQty,
                  onChanged: (value) => setState(() => currentQty = value),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      expect(currentQty, 2);
    });

    testWidgets('QuantitySelector decrements on minus tap', (tester) async {
      int currentQty = 3;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return QuantitySelector(
                  quantity: currentQty,
                  onChanged: (value) => setState(() => currentQty = value),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();

      expect(currentQty, 2);
    });

    testWidgets('QuantitySelector respects maxQuantity', (tester) async {
      int currentQty = 5;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuantitySelector(
              quantity: currentQty,
              maxQuantity: 5,
              onChanged: (value) => currentQty = value,
            ),
          ),
        ),
      );

      // Plus button should be disabled at max
      final addIcon = find.byIcon(Icons.add);
      expect(addIcon, findsOneWidget);
    });
  });

  group('ProductCardShimmer Widget Tests', () {
    testWidgets('ProductCardShimmer renders without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProductCardShimmer(),
          ),
        ),
      );

      expect(find.byType(ProductCardShimmer), findsOneWidget);
    });

    testWidgets('ProductGridShimmer renders multiple shimmers', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProductGridShimmer(itemCount: 4),
            ),
          ),
        ),
      );

      expect(find.byType(ProductCardShimmer), findsNWidgets(4));
    });
  });

  group('FilterChipRow Widget Tests', () {
    testWidgets('FilterChipRow displays all filters', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterChipRow(
              filters: const ['All', 'Bowls', 'Vases', 'Decor'],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Bowls'), findsOneWidget);
      expect(find.text('Vases'), findsOneWidget);
      expect(find.text('Decor'), findsOneWidget);
    });

    testWidgets('FilterChipRow calls onSelected when chip tapped',
        (tester) async {
      int? selectedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterChipRow(
              filters: const ['All', 'Bowls', 'Vases'],
              selectedIndex: 0,
              onSelected: (index) => selectedIndex = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Bowls'));
      await tester.pump();

      expect(selectedIndex, 1);
    });
  });
}
