import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/service_locator.dart';
import '../../data/models/product_model.dart';
import '../../data/models/review_model.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/cart/cart_cubit.dart';
import '../bloc/product_detail/product_detail_cubit.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../widgets/state_views.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailCubit(sl<ProductRepository>())..fetchProduct(productId),
      child: Scaffold(
        body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
          builder: (context, state) {
            return switch (state) {
              ProductDetailLoading() => const _DetailLoading(),
              ProductDetailError(:final message) => _DetailError(
                  message: message,
                  onRetry: () => context.read<ProductDetailCubit>().fetchProduct(productId),
                ),
              ProductDetailLoaded(:final product) => _DetailContent(product: product),
            };
          },
        ),
        bottomNavigationBar: BlocBuilder<ProductDetailCubit, ProductDetailState>(
          builder: (context, state) {
            if (state is! ProductDetailLoaded) return const SizedBox.shrink();
            return _AddToCartBar(product: state.product);
          },
        ),
      ),
    );
  }
}

class _AddToCartBar extends StatefulWidget {
  const _AddToCartBar({required this.product});

  final ProductModel product;

  @override
  State<_AddToCartBar> createState() => _AddToCartBarState();
}

class _AddToCartBarState extends State<_AddToCartBar> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAddToCart = widget.product.isInStock;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (canAddToCart) ...[
              _QuantitySelector(
                quantity: _quantity,
                onDecrement: () => setState(() => _quantity = (_quantity - 1).clamp(1, 99)),
                onIncrement: () => setState(() => _quantity = (_quantity + 1).clamp(1, 99)),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton.icon(
                onPressed: canAddToCart
                    ? () {
                        context.read<CartCubit>().addProduct(widget.product, quantity: _quantity);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('เพิ่ม "${widget.product.title}" ลงตะกร้าแล้ว')),
                        );
                        setState(() => _quantity = 1);
                      }
                    : null,
                icon: const Icon(Icons.shopping_cart_rounded),
                label: Text(canAddToCart ? 'เพิ่มลงตะกร้า' : 'สินค้าหมด'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_rounded),
            onPressed: onDecrement,
          ),
          SizedBox(
            width: 24,
            child: Text('$quantity', textAlign: TextAlign.center),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_rounded),
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(),
        const Expanded(child: GridLoadingView()),
      ],
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(),
        Expanded(
          child: MessageView(
            icon: Icons.error_outline,
            title: 'โหลดข้อมูลสินค้าไม่สำเร็จ',
            message: message,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = product.images.isNotEmpty ? product.images : [product.thumbnail];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          stretch: true,
          expandedHeight: 320,
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: Hero(
              tag: 'product-image-${product.id}',
              child: _ProductGallery(productId: product.id, images: images),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.brand != null)
                  Text(
                    product.brand!.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(product.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: Colors.amber.shade700, size: 20),
                    const SizedBox(width: 4),
                    Text('${product.rating.toStringAsFixed(1)} (${product.reviews.length} รีวิว)'),
                    const SizedBox(width: 12),
                    Chip(
                      label: Text(product.isInStock ? 'มีสินค้า (${product.stock})' : 'สินค้าหมด'),
                      backgroundColor: product.isInStock
                          ? Colors.green.withValues(alpha: 0.12)
                          : theme.colorScheme.errorContainer,
                      labelStyle: TextStyle(
                        color: product.isInStock ? Colors.green.shade800 : theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (product.hasDiscount) ...[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _Tag(
                          text: '-${product.discountPercentage.round()}%',
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
                const Divider(height: 32),
                Text('รายละเอียดสินค้า', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(product.description, style: theme.textTheme.bodyMedium),
                if (product.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.tags
                        .map((tag) => Chip(label: Text(tag), visualDensity: VisualDensity.compact))
                        .toList(),
                  ),
                ],
                const Divider(height: 32),
                Text('ข้อมูลเพิ่มเติม', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                _InfoRow(label: 'หมวดหมู่', value: product.category),
                _InfoRow(label: 'รหัสสินค้า (SKU)', value: product.sku),
                _InfoRow(label: 'จำนวนสั่งซื้อขั้นต่ำ', value: '${product.minimumOrderQuantity} ชิ้น'),
                if (product.warrantyInformation.isNotEmpty)
                  _InfoRow(label: 'การรับประกัน', value: product.warrantyInformation),
                if (product.shippingInformation.isNotEmpty)
                  _InfoRow(label: 'การจัดส่ง', value: product.shippingInformation),
                if (product.returnPolicy.isNotEmpty)
                  _InfoRow(label: 'นโยบายการคืนสินค้า', value: product.returnPolicy),
                if (product.reviews.isNotEmpty) ...[
                  const Divider(height: 32),
                  Text('รีวิวจากลูกค้า', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...product.reviews.map((review) => _ReviewTile(review: review)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The header image gallery: swipeable between multiple product images, and
/// tapping opens a full-screen zoomable/pannable viewer. The pull-to-stretch
/// reveal itself comes from the parent [SliverAppBar]'s `stretch: true`.
class _ProductGallery extends StatefulWidget {
  const _ProductGallery({required this.productId, required this.images});

  final int productId;
  final List<String> images;

  @override
  State<_ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<_ProductGallery> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FullscreenImageViewer(images: widget.images, initialIndex: _currentIndex),
        ),
      ),
      child: PageView.builder(
        itemCount: widget.images.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) => CachedNetworkImage(
          imageUrl: widget.images[index],
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: theme.colorScheme.surfaceContainerHighest),
          errorWidget: (context, url, error) => Container(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Icon(Icons.image_not_supported_outlined, color: theme.colorScheme.outline),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(review.reviewerName, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: Colors.amber.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(review.comment, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
