
import 'package:flutter/material.dart';
import 'package:kasirku51/components/regular_text.dart';
import 'package:kasirku51/extensions/currency_extension.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class ItemCheckoutSection extends StatelessWidget {
  const ItemCheckoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final product = cart.items[index];
            final image = product.image;
            return Row(
              spacing: 12,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: .3),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: image != null && image.isNotEmpty
                        ? Image.network(image, fit: BoxFit.cover)
                        : const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text('${product.price.currency} / ${product.unit}'),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    cart.removeFromCart(product.id);
                  },
                  child: Icon(
                    LucideIcons.squareMinus,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                RegularText.semiBold('${product.qty}'),
                GestureDetector(
                  onTap: () {
                    final productModel = product.product;
                    if (productModel != null) {
                      cart.addToCart(productModel);
                    }
                  },
                  child: Icon(
                    LucideIcons.squarePlus,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(height: 12);
          },
          itemCount: cart.items.length,
        );
      },
    );
  }
}