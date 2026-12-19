
import 'package:flutter/material.dart';
import '../models/produk.dart';
import 'primary_button.dart';

class CartSummaryBar extends StatelessWidget {
  final int totalJumlah;
  final int totalHarga;
  final VoidCallback? onCheckout;

  const CartSummaryBar({
    super.key,
    required this.totalJumlah,
    required this.totalHarga,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total item',
                style: theme.textTheme.bodyMedium,
              ),

              Text(
                '$totalJumlah item',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          const Divider(),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total pembayaran',
                style: theme.textTheme.titleSmall,
              ),

              Flexible(
                child: Text(
                  formatRupiah(totalHarga),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          PrimaryButton(
            label: 'Checkout',
            icon: Icons.shopping_bag_outlined,
            onPressed: totalJumlah == 0
                ? null
                : onCheckout,
          ),
        ],
      ),
    );
  }
}
