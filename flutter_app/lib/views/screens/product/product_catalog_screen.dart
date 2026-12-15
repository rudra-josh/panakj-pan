import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/product.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../utils/responsive.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  final _searchController = TextEditingController();
  final Set<int> _addingProductIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(Product product) async {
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Paan & Mukhwas Catalog'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchController,
                onChanged: (val) => productProvider.setSearchQuery(val),
                style: const TextStyle(fontSize: 13, color: AppTheme.mainText, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Search products by name or category...',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.green.shade900.withOpacity(0.5)),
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
                    borderSide: BorderSide(color: AppTheme.primaryEmerald.withOpacity(0.4), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppTheme.primaryEmerald, width: 2),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildCategoryChip('All', productProvider),
                ...productProvider.categories.map((c) => _buildCategoryChip(c.name, productProvider)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: Responsive.getCardAspectRatio(context),
              ),
              itemCount: productProvider.products.length,
              itemBuilder: (ctx, idx) {
                final product = productProvider.products[idx];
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String catName, ProductProvider provider) {
    final isSelected = provider.selectedCategory.toLowerCase() == catName.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(catName),
        selected: isSelected,
        selectedColor: AppTheme.primaryEmerald,
        onSelected: (_) => provider.selectCategory(catName),
      ),
    );
  }
}
