import 'package:flutter/widgets.dart';
import 'package:kasirku51/components/regular_text.dart';
import 'package:kasirku51/components/subtitle_text.dart';
import 'package:kasirku51/pages/sections/quick_home_section.dart';

class StockHomeSection extends StatelessWidget {
  const StockHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 4,
            children: [
              Expanded(child: SubtitleText(text: 'Kesehatan stok')),
              RegularText(text: 'Kelola produk', color: AppColors.primary),
            ],
          ),
          RegularText(text: 'Pantau ketersediaan dari 654 produk', size: 12),
          Row(
            spacing: 12,
            children: [
              _buildCard(value: '6 stok menipis', color: AppColors.warning),
              _buildCard(value: '2 stok habis', color: AppColors.danger),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String value, required Color color}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: RegularText.semiBold(value, color: color),
      ),
    );
  }
}