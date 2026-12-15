import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../utils/responsive.dart';
import '../product/product_detail_screen.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final Set<int> _addingProductIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      productProvider.fetchProductsAndCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(product) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _addingProductIds.add(product.id));
    final cart = Provider.of<CartProvider>(context, listen: false);
    await cart.addToCart(product, auth.token);
    setState(() => _addingProductIds.remove(product.id));

    // Silent add to cart without popup message
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final crossAxisCount = Responsive.getGridCrossAxisCount(context);
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => productProvider.fetchProductsAndCategories(showLoading: false),
        color: AppTheme.primaryEmerald,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Search Bar & Horizontal Category Chips (Movable on scroll)
            SliverToBoxAdapter(
              child: Container(
                color: AppTheme.primaryEmerald,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fresh Paan & Refreshments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => productProvider.setSearchQuery(val),
                        style: const TextStyle(fontSize: 13, color: AppTheme.mainText, fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: 'Search Sweet Paan, Cold Drinks, Snacks...',
                          hintStyle: TextStyle(fontSize: 12, color: Colors.green.shade900.withValues(alpha: 0.5)),
                          prefixIcon: const Icon(Icons.search, color: AppTheme.primaryEmerald, size: 18),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: AppTheme.primaryEmerald, size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    productProvider.setSearchQuery('');
                                  },
                                )
                              : null,
                          fillColor: Colors.white,
                          filled: true,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: Colors.white, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: AppTheme.accentGold, width: 2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Horizontal Category Bar
                    SizedBox(
                      height: 32,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildCategoryChip('All Items', productProvider),
                          ...productProvider.categories.map(
                            (cat) => _buildCategoryChip(cat.name, productProvider),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Featured Banners / Offers Carousel (Movable Ads)
            SliverToBoxAdapter(
              child: Container(
                height: 78,
                margin: const EdgeInsets.only(top: 6, bottom: 2),
                child: PageView(
                  controller: PageController(viewportFraction: 0.9),
                  children: [
                    _buildOfferBanner(
                      title: 'Special Royal Meetha Paan',
                      subtitle: 'Buy 2 Get 1 FREE on All Fresh Meetha Paan',
                      badge: '20% OFF',
                      gradientColors: [const Color(0xFF0C3B1E), const Color(0xFF146B3A)],
                      icon: Icons.workspace_premium,
                      onTap: () {
                        final productProvider = Provider.of<ProductProvider>(context, listen: false);
                        productProvider.selectCategory('Royal Meetha');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.stars, color: Color(0xFFF7C948), size: 18),
                                SizedBox(width: 8),
                                Text('🎉 20% OFF Applied: Filtered Royal Meetha Paan!'),
                              ],
                            ),
                            backgroundColor: AppTheme.primaryEmerald,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    _buildOfferBanner(
                      title: 'Belgian Chocolate & Ice Paan',
                      subtitle: 'Chilled Refreshment Delivered in 10-15 Mins',
                      badge: 'FRESH',
                      gradientColors: [const Color(0xFF2E8B57), const Color(0xFF0B4D2C)],
                      icon: Icons.ac_unit,
                      onTap: () {
                        final productProvider = Provider.of<ProductProvider>(context, listen: false);
                        productProvider.selectCategory('Chocolate & Dessert');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.ac_unit, color: Colors.cyanAccent, size: 18),
                                SizedBox(width: 8),
                                Text('❄️ Ice Paan Offer: Filtered Chilled Refreshments!'),
                              ],
                            ),
                            backgroundColor: AppTheme.primaryEmerald,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    _buildOfferBanner(
                      title: 'Pankaj Paan Special Mukhwas',
                      subtitle: 'Authentic Homemade Flavors & Dry Fruit Mix',
                      badge: 'BESTSELLER',
                      gradientColors: [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                      icon: Icons.star,
                      onTap: () {
                        final productProvider = Provider.of<ProductProvider>(context, listen: false);
                        productProvider.selectCategory('Paan Masala & Mukhwas');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.star, color: Color(0xFFF7C948), size: 18),
                                SizedBox(width: 8),
                                Text('⭐ Bestseller Offer: Filtered Special Mukhwas!'),
                              ],
                            ),
                            backgroundColor: AppTheme.primaryEmerald,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 3. Products Grid View / Loading / Empty state
            if (productProvider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryEmerald),
                ),
              )
            else if (productProvider.products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 60, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'No products found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: Responsive.getCardAspectRatio(context),
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = productProvider.products[index];
                      return Consumer<CartProvider>(
                        builder: (context, cart, _) {
                          int itemQuantity = 0;
                          for (final item in cart.items) {
                            if (item.productId == product.id) {
                              itemQuantity = item.quantity;
                              break;
                            }
                          }
                          return ProductCard(
                            product: product,
                            itemQuantity: itemQuantity,
                            isAdding: _addingProductIds.contains(product.id),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            onAddToCart: () => _addToCart(product),
                            onUpdateQuantity: (newQty) {
                              final auth = Provider.of<AuthProvider>(context, listen: false);
                              cart.updateQuantity(product.id, newQty, auth.token);
                            },
                          );
                        },
                      );
                    },
                    childCount: productProvider.products.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomSheet: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.totalItemCount == 0) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (widget.onNavigateToTab != null) {
                    widget.onNavigateToTab!(1);
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF146B3A),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Compact Shopping Icon Badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 16),
                          ),
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF7C948),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${cart.totalItemCount}',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'View Cart',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${cart.totalItemCount} ${cart.totalItemCount == 1 ? "ITEM" : "ITEMS"} • ₹${cart.subtotal.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'PAYMENT',
                        style: TextStyle(color: Color(0xFFF7C948), fontSize: 10.5, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.arrow_forward_ios, color: Color(0xFFF7C948), size: 12),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

  }

  Widget _buildOfferBanner({
    required String title,
    required String subtitle,
    required String badge,
    required List<Color> gradientColors,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(0.25),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7C948),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(icon, color: const Color(0xFFF7C948), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String catName, ProductProvider productProvider) {
    final bool isAllOption = catName.toLowerCase() == 'all' || catName.toLowerCase() == 'all items';
    final bool isSelected = isAllOption
        ? (productProvider.selectedCategory.toLowerCase() == 'all' || productProvider.selectedCategory.toLowerCase() == 'all items')
        : productProvider.selectedCategory.toLowerCase() == catName.toLowerCase();

    final Color textColor = isSelected
        ? const Color(0xFFF7C948) // Gold Accent highlight for active tab
        : const Color(0xFFD0F8CE); // Fresh Mint Green text for inactive tabs

    return GestureDetector(
      onTap: () {
        productProvider.selectCategory(isAllOption ? 'All' : catName);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          border: isSelected
              ? const Border(bottom: BorderSide(color: Color(0xFFF7C948), width: 2.5))
              : null,
        ),
        child: Text(
          catName.toUpperCase(),
          style: TextStyle(
            color: textColor,
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
