import 'package:flutter/material.dart';

class _BottomSheetPaymentSection extends StatefulWidget {
  const _BottomSheetPaymentSection();

  @override
  State<_BottomSheetPaymentSection> createState() =>
      _BottomSheetPaymentSectionState();
}

class _BottomSheetPaymentSectionState
    extends State<_BottomSheetPaymentSection> {
  final amountController = TextEditingController();

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: EdgeInsets.all(24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text('Total Bayar'),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  hintText: '100.000',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                keyboardType: TextInputType.number,
              ),
              ElevatedButton(onPressed: () {}, child: Text('Lanjutkan')),
            ],
          ),
        ),
      ),
    );
  }
}