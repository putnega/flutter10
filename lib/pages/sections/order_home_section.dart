import 'package:flutter/material.dart';
import 'package:kasirku51/components/regular_text.dart';
import 'package:kasirku51/components/subtitle_text.dart';

class OrderHomeSection extends StatelessWidget {
  const OrderHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF9E9E9E)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 4,
            children: [
              Expanded(child: SubtitleText(text: 'Transaksi terakhir')),
              RegularText(
                text: 'Lihat semua',
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [_buildItem(), Divider(), _buildItem()],
          ),
        ],
      ),
    );
  }

  Widget _buildItem() {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              RegularText.semiBold('#ORD-024'),
              RegularText(text: 'Tunai · 09.50 · Selesai'),
            ],
          ),
        ),
        SubtitleText(text: 'Rp 85.000'),
      ],
    );
  }
}