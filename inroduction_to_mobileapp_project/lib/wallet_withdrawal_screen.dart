import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

enum _PayoutMethod { mtn, orange, uba }

extension on _PayoutMethod {
  String get apiValue => switch (this) {
    _PayoutMethod.mtn => 'mtn_momo',
    _PayoutMethod.orange => 'orange_money',
    _PayoutMethod.uba => 'uba_cameroon',
  };

  String get title => switch (this) {
    _PayoutMethod.mtn => 'MTN MoMo',
    _PayoutMethod.orange => 'Orange Money',
    _PayoutMethod.uba => 'UBA Cameroon',
  };

  String get detail => switch (this) {
    _PayoutMethod.mtn => '+237 674 •• 91 04 • Instant',
    _PayoutMethod.orange => '+237 691 •• 34 12 • Instant',
    _PayoutMethod.uba => 'Acct •••• 4821 • 1-2 days',
  };

  IconData get icon => switch (this) {
    _PayoutMethod.mtn => Icons.phone_android,
    _PayoutMethod.orange => Icons.payments_outlined,
    _PayoutMethod.uba => Icons.account_balance_outlined,
  };

  Color get iconColor => switch (this) {
    _PayoutMethod.mtn => const Color(0xFF17201D),
    _PayoutMethod.orange => const Color(0xFF8B430A),
    _PayoutMethod.uba => const Color(0xFF17201D),
  };

  Color get iconBackground => switch (this) {
    _PayoutMethod.mtn => const Color(0xFFE18400),
    _PayoutMethod.orange => const Color(0xFFFFEEE4),
    _PayoutMethod.uba => const Color(0xFFF0F2F0),
  };
}

class WalletWithdrawalScreen extends StatefulWidget {
  const WalletWithdrawalScreen({super.key});

  @override
  State<WalletWithdrawalScreen> createState() => _WalletWithdrawalScreenState();
}

class _WalletWithdrawalScreenState extends State<WalletWithdrawalScreen> {
  static const _availableBalance = 1240;
  final _amountController = TextEditingController(text: '400');
  final _pinController = TextEditingController();
  _PayoutMethod _selectedMethod = _PayoutMethod.mtn;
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
                    _WithdrawalHeader(
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(height: 20),
                    _WithdrawalAmountCard(
                      controller: _amountController,
                      amount: amount,
                      onChanged: (_) => setState(() {}),
                      onMax: _setMaxAmount,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Send payout to',
                      style: TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final method in _PayoutMethod.values) ...[
                      _PayoutMethodTile(
                        method: method,
                        selected: method == _selectedMethod,
                        onTap: _isSubmitting
                            ? () {}
                            : () => setState(() => _selectedMethod = method),
                      ),
                      if (method != _PayoutMethod.values.last)
                        const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                    _SecurityPinCard(controller: _pinController),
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
                    key: const ValueKey('wallet-withdraw-submit'),
                    onPressed: _isSubmitting ? null : () => _submitWithdrawal(amount),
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
                            'Confirm & Withdraw '
                            '\$${(amount ?? 0).toStringAsFixed(2)}',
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

  void _setMaxAmount() {
    _amountController.value = const TextEditingValue(
      text: '$_availableBalance',
      selection: TextSelection.collapsed(offset: '$_availableBalance'.length),
    );
    setState(() {});
  }

  Future<void> _submitWithdrawal(int? amount) async {
    if (_isSubmitting) return;

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid withdrawal amount.')),
      );
      return;
    }
    if (amount > _availableBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Amount exceeds your available balance.'),
        ),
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
      await Api.post('/wallet/withdraw', <String, dynamic>{
        'amount': amount,
        'method': _selectedMethod.apiValue,
        'pin': _pinController.text,
      });

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _pinController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Withdrawal of \$${amount.toStringAsFixed(2)} submitted.',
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

class _WithdrawalHeader extends StatelessWidget {
  const _WithdrawalHeader({required this.onBack});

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
            key: const ValueKey('wallet-withdraw-back'),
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
              'Withdraw Funds',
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

class _WithdrawalAmountCard extends StatelessWidget {
  const _WithdrawalAmountCard({
    required this.controller,
    required this.amount,
    required this.onChanged,
    required this.onMax,
  });

  final TextEditingController controller;
  final int? amount;
  final ValueChanged<String> onChanged;
  final VoidCallback onMax;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 18),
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
                  'Amount to withdraw',
                  style: TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              InkWell(
                key: const ValueKey('wallet-withdraw-max'),
                onTap: onMax,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4E9),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'Max (\$1,240)',
                    style: TextStyle(
                      color: Color(0xFF155B35),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                    key: const ValueKey('wallet-withdraw-amount'),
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
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: Color(0xFF526159),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '\$750.00 in Escrow Locked funds are excluded until harvest',
                  style: TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ),
              if ((amount ?? 0) > 1240)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: Color(0xFFB54708),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayoutMethodTile extends StatelessWidget {
  const _PayoutMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final _PayoutMethod method;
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
                  color: method.iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(method.icon, color: method.iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.title,
                      style: const TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      method.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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

class _SecurityPinCard extends StatelessWidget {
  const _SecurityPinCard({required this.controller});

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
              Icons.fingerprint,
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
                  'Security PIN confirmation',
                  style: TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Enter your 4-digit wallet PIN',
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
              key: const ValueKey('wallet-withdraw-pin'),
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
