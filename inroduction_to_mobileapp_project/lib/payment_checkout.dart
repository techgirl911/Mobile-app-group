import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

enum _PaymentMethod { wallet, mtn, orange }

extension on _PaymentMethod {
  String get apiValue => switch (this) {
    _PaymentMethod.wallet => 'wallet',
    _PaymentMethod.mtn => 'mtn_momo',
    _PaymentMethod.orange => 'orange_money',
  };

  String get title => switch (this) {
    _PaymentMethod.wallet => 'In-App Wallet',
    _PaymentMethod.mtn => 'MTN MoMo',
    _PaymentMethod.orange => 'Orange Money',
  };

  String get detail => switch (this) {
    _PaymentMethod.wallet => 'Available: \$1,240.00',
    _PaymentMethod.mtn => '+237 674 •• 91 04',
    _PaymentMethod.orange => '+237 691 •• 34 12',
  };

  IconData get icon => switch (this) {
    _PaymentMethod.wallet => Icons.account_balance_wallet_outlined,
    _PaymentMethod.mtn => Icons.phone_android,
    _PaymentMethod.orange => Icons.account_balance_wallet_outlined,
  };

  Color get iconColor => switch (this) {
    _PaymentMethod.wallet => const Color(0xFF0D5E3C),
    _PaymentMethod.mtn => Colors.white,
    _PaymentMethod.orange => const Color(0xFF984508),
  };

  Color get iconBackground => switch (this) {
    _PaymentMethod.wallet => const Color(0xFF0D5E3C),
    _PaymentMethod.mtn => const Color(0xFFDD7900),
    _PaymentMethod.orange => const Color(0xFFFFEEE4),
  };
}

class PaymentCheckoutScreen extends StatefulWidget {
  const PaymentCheckoutScreen({
    super.key,
    required this.amount,
    this.projectId,
    this.projectTitle = 'Mbalmayo Cocoa Expansion',
  });

  final int amount;
  final int? projectId;
  final String projectTitle;

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  _PaymentMethod? _selectedMethod;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final shares = widget.amount ~/ 50;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _BackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Payment Checkout',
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
                      'Step 2 of 2',
                      style: TextStyle(
                        color: Color(0xFF8B430A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _InvestmentSummary(
                title: widget.projectTitle,
                amount: widget.amount,
                shares: shares,
              ),
              const SizedBox(height: 21),
              const Text(
                'Select payment method',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final method in _PaymentMethod.values) ...[
                _PaymentMethodTile(
                  method: method,
                  selected: method == _selectedMethod,
                  onTap: _isSubmitting ? () {} : () => _selectMethod(method),
                ),
                if (method != _PaymentMethod.values.last)
                  const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _selectMethod(_PaymentMethod method) {
    setState(() => _selectedMethod = method);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _PaymentAuthorizationSheet(
        method: method,
        amount: widget.amount,
        onAuthorize: () => _authorizePayment(sheetContext, method),
      ),
    );
  }

  Future<void> _authorizePayment(
    BuildContext sheetContext,
    _PaymentMethod method,
  ) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final shares = widget.amount ~/ 50;
      final payload = <String, dynamic>{
        if (widget.projectId != null) 'project_id': widget.projectId,
        'amount': widget.amount,
        'shares': shares,
        'payment_method': method.apiValue,
      };

      await Api.post('/investments', payload);

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Investment of \$${widget.amount.toStringAsFixed(2)} confirmed.',
          ),
        ),
      );
      Navigator.of(context).maybePop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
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

class _InvestmentSummary extends StatelessWidget {
  const _InvestmentSummary({
    required this.title,
    required this.amount,
    required this.shares,
  });

  final String title;
  final int amount;
  final int shares;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title ($shares shares)',
                  style: const TextStyle(
                    color: Color(0xFF5F6570),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '\$${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Escrow\nProtected',
              style: TextStyle(
                color: Color(0xFF0D5E3C),
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final _PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: double.infinity,
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF9FCF9) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected
                  ? const Color(0xFF0D5E3C)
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
                  borderRadius: BorderRadius.circular(11),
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
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.detail,
                      style: TextStyle(
                        color: method == _PaymentMethod.wallet
                            ? const Color(0xFF0D5E3C)
                            : const Color(0xFF5F6570),
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected
                    ? const Color(0xFF0D5E3C)
                    : const Color(0xFF68716D),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentAuthorizationSheet extends StatefulWidget {
  const _PaymentAuthorizationSheet({
    required this.method,
    required this.amount,
    required this.onAuthorize,
  });

  final _PaymentMethod method;
  final int amount;
  final Future<void> Function() onAuthorize;

  @override
  State<_PaymentAuthorizationSheet> createState() =>
      _PaymentAuthorizationSheetState();
}

class _PaymentAuthorizationSheetState extends State<_PaymentAuthorizationSheet> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final instruction = switch (widget.method) {
      _PaymentMethod.wallet =>
        'Touch the fingerprint sensor or enter your 4-digit\n'
            'PIN to authorize payment from your In-App Wallet.',
      _PaymentMethod.mtn =>
        'Approve the payment request in your MTN MoMo\n'
            'account to complete your investment.',
      _PaymentMethod.orange =>
        'Approve the payment request in your Orange Money\n'
            'account to complete your investment.',
    };

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFBEC8C0),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF4E9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.method == _PaymentMethod.wallet
                    ? Icons.fingerprint
                    : widget.method.icon,
                color: const Color(0xFF0D5E3C),
                size: 32,
              ),
            ),
            const SizedBox(height: 19),
            Text(
              'Confirm \$${widget.amount.toStringAsFixed(2)} Investment',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF17202D),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF5F6570),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 19),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PinProgressDot(filled: true),
                SizedBox(width: 12),
                _PinProgressDot(filled: true),
                SizedBox(width: 12),
                _PinProgressDot(filled: true),
                SizedBox(width: 12),
                _PinProgressDot(filled: false),
              ],
            ),
            const SizedBox(height: 23),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading
                    ? null
                    : () async {
                        setState(() => _loading = true);
                        await widget.onAuthorize();
                        if (mounted) {
                          setState(() => _loading = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E4D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Authorize & Pay \$${widget.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 5),
            TextButton(
              onPressed: _loading ? null : () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF5F6570),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinProgressDot extends StatelessWidget {
  const _PinProgressDot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF0D5E3C) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: filled ? const Color(0xFF0D5E3C) : const Color(0xFFBFC9C0),
          width: 1.8,
        ),
      ),
    );
  }
}
