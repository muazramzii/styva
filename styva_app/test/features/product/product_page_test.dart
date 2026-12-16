import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:styva_app/features/product/pages/product_page.dart';
import 'package:styva_app/models/brand_model.dart';
import 'package:styva_app/models/cart_item_model.dart';
import 'package:styva_app/models/cart_model.dart';
import 'package:styva_app/models/category_model.dart';
import 'package:styva_app/models/product_model.dart';
import 'package:styva_app/models/variant_model.dart';
import 'package:styva_app/models/wishlist_item_model.dart';
import 'package:styva_app/providers/cart_provider.dart';
import 'package:styva_app/providers/auth_provider.dart';
import 'package:styva_app/providers/product_provider.dart';
import 'package:styva_app/providers/wishlist_provider.dart';
import 'package:styva_app/services/cart_service.dart';
import 'package:styva_app/services/wishlist_service.dart';

class MockCartService extends Mock implements CartService {}

class MockWishlistService extends Mock implements WishlistService {}

void main() {
  late MockCartService cartService;
  late MockWishlistService wishlistService;

  final product = ProductModel(
    id: 1,
    sku: 'UNQ001',
    name: 'Basic Tee',
    price: 29.90,
    brand: const BrandModel(id: 1, name: 'UNIQLO', slug: 'uniqlo'),
    category: const CategoryModel(id: 2, name: 'Tops', slug: 'tops'),
    variants: const [
      VariantModel(id: 1, size: 'M', color: 'Black', stock: 5),
      VariantModel(id: 2, size: 'L', color: 'Black', stock: 0),
      VariantModel(id: 3, size: 'M', color: 'White', stock: 3),
    ],
  );

  setUp(() {
    cartService = MockCartService();
    wishlistService = MockWishlistService();
  });

  Widget buildTestable() {
    return ProviderScope(
      overrides: [
        productDetailProvider(1).overrideWith((ref) async => product),
        cartServiceProvider.overrideWithValue(cartService),
        wishlistServiceProvider.overrideWithValue(wishlistService),
        isSignedInProvider.overrideWithValue(true),
      ],
      child: const MaterialApp(home: ProductPage(productId: '1')),
    );
  }

  /// A tall phone-like viewport: the product page scrolls, and the option
  /// chips sit below the photo.
  Future<void> pumpProduct(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestable());
  }

  testWidgets('Add to Cart is disabled until a color and size are selected', (
    tester,
  ) async {
    await pumpProduct(tester);
    await tester.pumpAndSettle();

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Add to Cart'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets(
    'selecting color then size enables Add to Cart and adds the matching variant',
    (tester) async {
      when(() => cartService.addToCart(variantId: 1, quantity: 1)).thenAnswer(
        (_) async => const CartItemModel(
          id: 1,
          variant: VariantModel(id: 1, size: 'M', color: 'Black', stock: 5),
          quantity: 1,
          subtotal: 29.90,
        ),
      );
      when(
        () => cartService.getCart(),
      ).thenAnswer((_) async => const CartModel(id: 1, items: [], total: 0));

      await pumpProduct(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Black'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'M'));
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Add to Cart'),
      );
      expect(button.onPressed, isNotNull);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Add to Cart'));
      await tester.pump();
      await tester.pump();

      verify(() => cartService.addToCart(variantId: 1, quantity: 1)).called(1);
    },
  );

  testWidgets('selecting an out-of-stock size disables Add to Cart', (
    tester,
  ) async {
    await pumpProduct(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Black'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'L'));
    await tester.pumpAndSettle();

    expect(find.text('Out of stock'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Add to Cart'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets(
    'Add to Wishlist calls the wishlist service with the product id',
    (tester) async {
      when(
        () => wishlistService.addToWishlist(1),
      ).thenAnswer((_) async => WishlistItemModel(id: 1, product: product));
      when(() => wishlistService.getWishlist()).thenAnswer((_) async => []);

      await pumpProduct(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(OutlinedButton, 'Add to Wishlist'));
      await tester.pump();
      await tester.pump();

      verify(() => wishlistService.addToWishlist(1)).called(1);
    },
  );

  group('action bar', () {
    Future<void> pumpAt(
      WidgetTester tester, {
      required double width,
      double textScale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(buildTestable());
      await tester.pumpAndSettle();
    }

    final wishlistButton = find.widgetWithText(
      OutlinedButton,
      'Add to Wishlist',
    );
    final cartButton = find.widgetWithText(ElevatedButton, 'Add to Cart');

    testWidgets('the two actions sit side by side when both labels fit', (
      tester,
    ) async {
      await pumpAt(tester, width: 800);

      expect(
        tester.getTopLeft(wishlistButton).dy,
        tester.getTopLeft(cartButton).dy,
      );
      expect(
        tester.getTopLeft(wishlistButton).dx,
        lessThan(tester.getTopLeft(cartButton).dx),
      );
    });

    testWidgets(
      'they stack with Add to Cart first when the labels would be cut off',
      (tester) async {
        await pumpAt(tester, width: 360, textScale: 2);

        expect(
          tester.getTopLeft(cartButton).dy,
          lessThan(tester.getTopLeft(wishlistButton).dy),
        );
        expect(
          tester.getSize(cartButton).width,
          tester.getSize(wishlistButton).width,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
