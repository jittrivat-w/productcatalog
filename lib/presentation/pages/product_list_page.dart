import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/service_locator.dart';
import '../../data/models/product_model.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/product/product_bloc.dart';
import '../widgets/category_filter.dart';
import '../widgets/product_card.dart';
import '../widgets/product_search_field.dart';
import '../widgets/promo_banner.dart';
import '../widgets/state_views.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductBloc(sl<ProductRepository>())
        ..add(const ProductPageRequested())
        ..add(const ProductCategoriesRequested()),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 300;
    if (_scrollController.position.pixels >= threshold) {
      context.read<ProductBloc>().add(const ProductPageRequested());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<ProductBloc>();
    bloc.add(const ProductRefreshRequested());
    await bloc.stream.firstWhere(
      (s) => s.status == ProductStatus.success || s.status == ProductStatus.failure,
    );
  }

  Future<void> _showSortSheet(BuildContext context) async {
    final bloc = context.read<ProductBloc>();
    final selected = await showModalBottomSheet<ProductSortOption>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('เรียงสินค้าตาม', style: Theme.of(sheetContext).textTheme.titleMedium),
                  ),
                ),
                for (final option in ProductSortOption.values)
                  ListTile(
                    title: Text(option.label),
                    trailing: option == bloc.state.sortOption
                        ? Icon(Icons.check_rounded, color: Theme.of(sheetContext).colorScheme.primary)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      bloc.add(ProductSortOptionChanged(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  const SliverToBoxAdapter(child: _Header()),
                  SliverToBoxAdapter(
                    child: ProductSearchField(
                      controller: _searchController,
                      onChanged: (query) =>
                          context.read<ProductBloc>().add(ProductSearchQueryChanged(query)),
                      onClear: () =>
                          context.read<ProductBloc>().add(const ProductSearchQueryChanged('')),
                      onSortTap: () => _showSortSheet(context),
                      isSortActive: state.sortOption != ProductSortOption.relevance,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CategoryFilter(
                      categories: state.categories,
                      selectedCategory: state.selectedCategory,
                      onSelected: (category) =>
                          context.read<ProductBloc>().add(ProductCategorySelected(category)),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  ..._buildContentSlivers(context, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildContentSlivers(BuildContext context, ProductState state) {
    if (state.status == ProductStatus.loading) {
      return const [SliverFillRemaining(hasScrollBody: false, child: GridLoadingView())];
    }

    if (state.status == ProductStatus.failure && state.products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.wifi_off_rounded,
            title: 'โหลดข้อมูลไม่สำเร็จ',
            message: state.errorMessage,
            onRetry: () => context.read<ProductBloc>().add(const ProductPageRequested()),
          ),
        ),
      ];
    }

    if (state.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.search_off_rounded,
            title: state.isSearching ? 'ไม่พบสินค้าที่ค้นหา' : 'ไม่มีสินค้าในหมวดนี้',
            message: state.isSearching ? 'ลองค้นหาด้วยคำอื่น' : null,
          ),
        ),
      ];
    }

    final topDeals = _topDeals(state.products);

    return [
      if (topDeals.isNotEmpty && !state.isSearching)
        SliverToBoxAdapter(
          child: PromoBanner(
            products: topDeals,
            onProductTap: (product) => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProductDetailPage(productId: product.id)),
            ),
          ),
        ),
      SliverToBoxAdapter(
        child: _SectionTitle(
          title: state.isSearching
              ? 'ผลการค้นหา'
              : state.selectedCategory != null
                  ? 'สินค้าในหมวดนี้'
                  : 'สินค้าทั้งหมด',
          count: state.products.length,
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.62,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index >= state.products.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final product = state.products[index];
              return FadeInItem(
                index: index,
                child: ProductCard(
                  product: product,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProductDetailPage(productId: product.id)),
                  ),
                ),
              );
            },
            childCount: state.products.length + (state.hasReachedMax ? 0 : 1),
          ),
        ),
      ),
    ];
  }

  /// Top discounted products from the currently loaded list, for the promo
  /// carousel — highest discount first, capped so the banner doesn't get
  /// diluted with a long, low-value slideshow.
  static const _maxPromoSlides = 5;

  List<ProductModel> _topDeals(List<ProductModel> products) {
    final discounted = products.where((p) => p.hasDiscount).toList()
      ..sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
    return discounted.take(_maxPromoSlides).toList();
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Text(
        'ค้นหาสินค้า\nที่ใช่สำหรับคุณ',
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          Text(
            '$count รายการ',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}
