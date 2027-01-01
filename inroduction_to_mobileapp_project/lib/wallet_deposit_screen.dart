import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

enum _FundingSource { mtn, orange, card }

extension on _FundingSource {
  String get apiValue => switch (this) {
    _FundingSource.mtn => 'mtn_momo',
    _FundingSource.orange => 'orange_money',
    _FundingSource.card => 'debit_card',
  };

  String get title => switch (this) {
    _FundingSource.mtn => 'MTN MoMo',
    _FundingSource.orange => 'Orange Money',
    _FundingSource.card => 'Debit Card',
  };

  String get detail => switch (this) {
    _FundingSource.mtn => '+237 674 •• 91 04',
    _FundingSource.orange => '+237 691 •• 34 12',
    _FundingSource.card => 'Visa •••• 8824',
  };

  IconData get icon => switch (this) {
    _FundingSource.mtn => Icons.phone_android,
    _FundingSource.orange => Icons.payments_outlined,
    _FundingSource.card => Icons.credit_card_outlined,
  };

  Color get iconColor => switch (this) {
    _FundingSource.mtn => const Color(0xFF17201D),
    _FundingSource.orange => const Color(0xFF8B430A),
    _FundingSource.card => const Color(0xFF17201D),
  };

  Color get iconBackground => switch (this) {
    _FundingSource.mtn => const Color(0xFFE18400),
    _FundingSource.orange => const Color(0xFFFFEEE4),
    _FundingSource.card => const Color(0xFFF0F2F0),
  };
}

class WalletDepositScreen extends StatefulWidget {
  const WalletDepositScreen({super.key});

  @override
  State<WalletDepositScreen> createState() => _WalletDepositScreenState();
}

class _WalletDepositScreenState extends State<WalletDepositScreen> {
  static const _presetAmounts = [50, 100, 250, 500];
  final _amountController = TextEditingController(text: '250');
  final _pinController = TextEditingController();
  _FundingSource _selectedSource = _FundingSource.mtn;
  bool _isSubmitting = false;

  int? get _amount => int.tryParse(_amountController.text);

  @override
  void dispose() {
    _amountController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DepositHeader(
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(height: 20),
                    _AmountCard(
                      controller: _amountController,
                      presetAmounts: _presetAmounts,
                      selectedAmount: amount,
                      onChanged: (_) => setState(() {}),
                      onPresetSelected: _selectAmount,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Select funding source',
                      style: TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final source in _FundingSource.values) ...[
                      _FundingSourceTile(
                        source: source,
                        selected: source == _selectedSource,
                        onTap: _isSubmitting
                            ? () {}
                            : () => setState(() => _selectedSource = source),
                      ),
                      if (source != _FundingSource.values.last)
                        const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 20),
                    _PinConfirmationCard(controller: _pinController),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const ValueKey('wallet-deposit-submit'),
                    onPressed: _isSubmitting ? null : () => _submitDeposit(amount),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF155B35),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFF0F2F2),
                      disabledForegroundColor: const Color(0xFF5F6570),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Deposit \$${(amount ?? 0).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectAmount(int amount) {
    _amountController.value = TextEditingValue(
      text: amount.toString(),
      selection: TextSelection.collapsed(offset: amount.toString().length),
    );
    setState(() {});
  }

  Future<void> _submitDeposit(int? amount) async {
    if (_isSubmitting) return;

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid deposit amount.')),
      );
      return;
    }
    if (_pinController.text.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your 4-digit PIN to continue.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await Api.post('/wallet/deposit', <String, dynamic>{
        'amount': amount,
        'source': _selectedSource.apiValue,
        'pin': _pinController.text,
      });

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _pinController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Deposit of \$${amount.toStringAsFixed(2)} submitted.',
          ),
        ),
      );
      Navigator.of(context).maybePop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}

class _DepositHeader extends StatelessWidget {
  const _DepositHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDCE3E8)),
          ),
          child: IconButton(
            key: const ValueKey('wallet-deposit-back'),
            onPressed: onBack,
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.arrow_back,
              size: 19,
              color: Color(0xFF17201D),
            ),
          ),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'Deposit Funds',
              style: TextStyle(
                color: Color(0xFF17201D),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Container(
          width: 68,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4E9),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            '\$1,240',
            style: TextStyle(
              color: Color(0xFF155B35),
              fontSize: 12,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.controller,
    required this.presetAmounts,
    required this.selectedAmount,
    required this.onChanged,
    required this.onPresetSelected,
  });

  final TextEditingController controller;
  final List<int> presetAmounts;
  final int? selectedAmount;
  final ValueChanged<String> onChanged;
  final ValueChanged<int> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Amount to deposit',
                  style: TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                'Instant credit',
                style: TextStyle(
                  color: Color(0xFF155B35),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF155B35), width: 1.7),
            ),
            child: Row(
              children: [
                const Text(
                  '\$',
                  style: TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('wallet-deposit-amount'),
                    controller: controller,
                    onChanged: onChanged,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              for (var i = 0; i < presetAmounts.length; i++) ...[
                Expanded(
                  child: _AmountPresetButton(
                    amount: presetAmounts[i],
                    selected: selectedAmount == presetAmounts[i],
                    onTap: () => onPresetSelected(presetAmounts[i]),
                  ),
                ),
                if (i != presetAmounts.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountPresetButton extends StatelessWidget {
  const _AmountPresetButton({
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  final int amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? Colors.white : const Color(0xFF17201D),
          backgroundColor: selected
              ? const Color(0xFF155B35)
              : const Color(0xFFF0F2F0),
          side: BorderSide(
            color: selected ? const Color(0xFF155B35) : const Color(0xFFDCE3E8),
          ),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          '\$$amount',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _FundingSourceTile extends StatelessWidget {
  const _FundingSourceTile({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final _FundingSource source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF4F8F5) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? const Color(0xFF155B35)
                  : const Color(0xFFDCE3E8),
              width: selected ? 1.7 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: source.iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(source.icon, color: source.iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.title,
                      style: const TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      source.detail,
                      style: const TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_outline : Icons.circle_outlined,
                size: 21,
                color: selected
                    ? const Color(0xFF155B35)
                    : const Color(0xFF68716D),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinConfirmationCard extends StatelessWidget {
  const _PinConfirmationCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF4E9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline,
              size: 18,
              color: Color(0xFF155B35),
            ),
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confirm with 4-digit PIN',
                  style: TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Required to authorize MoMo prompt',
                  style: TextStyle(color: Color(0xFF5F6862), fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            height: 40,
            child: TextField(
              key: const ValueKey('wallet-deposit-pin'),
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF17201D),
                fontSize: 16,
                letterSpacing: 4,
              ),
              decoration: InputDecoration(
                hintText: '••••',
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF0F2F0),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFDCE3E8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF155B35)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
