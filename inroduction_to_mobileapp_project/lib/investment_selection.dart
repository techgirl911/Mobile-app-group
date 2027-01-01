import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'payment_checkout.dart';

class InvestmentSelectionScreen extends StatefulWidget {
  const InvestmentSelectionScreen({
    super.key,
    this.projectId,
    this.projectTitle = 'Mbalmayo Cocoa Expansion',
    this.roiPercent = 18.5,
    this.cycleMonths = 6,
  });

  final int? projectId;
  final String projectTitle;
  final double roiPercent;
  final int cycleMonths;

  @override
  State<InvestmentSelectionScreen> createState() =>
      _InvestmentSelectionScreenState();
}

class _InvestmentSelectionScreenState extends State<InvestmentSelectionScreen> {
  final _amountController = TextEditingController(text: '250');
  int _amount = 250;

  int get _shares => _amount ~/ 50;
  double get _roiRate => widget.roiPercent / 100.0;
  double get _estimatedProfit => _amount * _roiRate;
  double get _totalPayout => _amount + _estimatedProfit;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roiLabel = widget.roiPercent.toStringAsFixed(1);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  _BackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Select Investment',
                        style: TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEE4),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Step 1 of 2',
                      style: TextStyle(
                        color: Color(0xFF8B430A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  children: [
                    _SelectedProjectCard(
                      title: widget.projectTitle,
                      subtitle:
                          '$roiLabel% Est. ROI • ${widget.cycleMonths} months',
                    ),
                    const SizedBox(height: 20),
                    _InvestmentAmountCard(
                      amountController: _amountController,
                      amount: _amount,
                      shares: _shares,
                      onAmountChanged: _updateAmount,
                      onPresetSelected: _selectAmount,
                    ),
                    const SizedBox(height: 20),
                    _PayoutBreakdownCard(
                      amount: _amount,
                      profit: _estimatedProfit,
                      totalPayout: _totalPayout,
                      roiLabel: roiLabel,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _amount >= 50 ? _confirmInvestment : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF075E4D),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFEFF1F2),
                    disabledForegroundColor: const Color(0xFF5F6570),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Confirm & Choose Payment',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateAmount(String value) {
    setState(() {
      _amount = int.tryParse(value) ?? 0;
    });
  }

  void _selectAmount(int amount) {
    _amountController.text = amount.toString();
    setState(() => _amount = amount);
  }

  void _confirmInvestment() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentCheckoutScreen(
          amount: _amount,
          projectId: widget.projectId,
          projectTitle: widget.projectTitle,
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back, size: 19, color: Color(0xFF17202D)),
      ),
    );
  }
}

class _SelectedProjectCard extends StatelessWidget {
  const _SelectedProjectCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Row(
        children: [
          const _ProjectThumbnail(),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF5F6570),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectThumbnail extends StatelessWidget {
  const _ProjectThumbnail();

  static const _source = 'lib/assets/project discovery feed screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 916.0;
  static const _cropLeft = 42.0;
  static const _cropTop = 263.0;
  static const _cropSize = 48.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: _cropSize,
        height: _cropSize,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -_cropLeft,
              top: -_cropTop,
              width: _sourceWidth,
              height: _sourceHeight,
              child: Image.asset(
                _source,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: Color(0xFF4B7543),
                  child: Icon(Icons.forest, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvestmentAmountCard extends StatelessWidget {
  const _InvestmentAmountCard({
    required this.amountController,
    required this.amount,
    required this.shares,
    required this.onAmountChanged,
    required this.onPresetSelected,
  });

  final TextEditingController amountController;
  final int amount;
  final int shares;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<int> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Investment amount',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$shares shares (\$50/share)',
                style: const TextStyle(color: Color(0xFF5F6570), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: onAmountChanged,
              style: const TextStyle(
                color: Color(0xFF17202D),
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                prefixText: '\$ ',
                prefixStyle: const TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                ),
                filled: true,
                fillColor: const Color(0xFFF9FBF9),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF0D5E3C),
                    width: 1.7,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF0D5E3C),
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              for (final preset in const [50, 100, 250, 500]) ...[
                Expanded(
                  child: _AmountPreset(
                    amount: preset,
                    selected: amount == preset,
                    onTap: () => onPresetSelected(preset),
                  ),
                ),
                if (preset != 500) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountPreset extends StatelessWidget {
  const _AmountPreset({
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final int amount;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected
              ? const Color(0xFF0D5E3C)
              : const Color(0xFFF0F2F2),
          foregroundColor: selected ? Colors.white : const Color(0xFF17202D),
          side: BorderSide(
            color: selected ? const Color(0xFF0D5E3C) : const Color(0xFFDCE3E8),
          ),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          '\$$amount',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PayoutBreakdownCard extends StatelessWidget {
  const _PayoutBreakdownCard({
    required this.amount,
    required this.profit,
    required this.totalPayout,
    required this.roiLabel,
  });

  final int amount;
  final double profit;
  final double totalPayout;
  final String roiLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Projected payout breakdown',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 15),
          _BreakdownRow(
            label: 'Principal invested',
            value: '\$${amount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),
          _BreakdownRow(
            label: 'Estimated harvest profit ($roiLabel%)',
            value: '+\$${profit.toStringAsFixed(2)}',
            valueColor: const Color(0xFF8B430A),
          ),
          const SizedBox(height: 10),
          const _BreakdownRow(
            label: 'Escrow & platform fee',
            value: '\$0.00 (Waived)',
            valueColor: Color(0xFF0D5E3C),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Projected total payout',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '\$${totalPayout.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFF0D5E3C),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF17202D),
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF5F6570), fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
