import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

class ProfilePayoutSettingsScreen extends StatefulWidget {
  const ProfilePayoutSettingsScreen({super.key});

  @override
  State<ProfilePayoutSettingsScreen> createState() =>
      _ProfilePayoutSettingsScreenState();
}

class _ProfilePayoutSettingsScreenState
    extends State<ProfilePayoutSettingsScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();

  bool _editing = false;
  String _name = '';
  String _subtitle = '';
  String _kycStatus = '';
  List<dynamic> _accounts = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Runs a server call and shows any error
  Future<void> _run(Future<void> Function() work) async {
    try {
      await work();
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  Future<void> _load() => _run(() async {
    final user = await Api.get('/profile');
    final accounts = await Api.get('/profile/payout-methods') as List;
    if (!mounted) return;
    final role = '${user['role']}';
    setState(() {
      _name = '${user['full_name']}';
      _subtitle =
          '${role[0].toUpperCase()}${role.substring(1)} • '
          'Member since ${'${user['created_at']}'.split('-').first}';
      _kycStatus = '${user['kyc_status']}';
      _phoneController.text = '${user['phone'] ?? ''}';
      _emailController.text = '${user['email'] ?? ''}';
      _locationController.text = '${user['city'] ?? ''}';
      _accounts = accounts.where((a) => a['provider'] != 'bank').toList();
    });
  });

  Future<void> _toggleEdit() async {
    if (!_editing) {
      setState(() => _editing = true);
      return;
    }
    await _run(() async {
      await Api.patch('/profile', {
        'email': _emailController.text.trim(),
        'city': _locationController.text.trim(),
      });
      if (!mounted) return;
      setState(() => _editing = false);
      _message('Profile updated');
    });
  }

  Future<void> _makePrimary(dynamic id) => _run(() async {
    await Api.patch('/profile/payout-methods/$id/primary');
    await _load();
  });

  Future<void> _setPin() async {
    final pin = TextEditingController();
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wallet PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'New 4-digit PIN'),
            ),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Your account password',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      await Api.post('/profile/wallet-pin', {
        'pin': pin.text,
        'password': password.text,
      });
      _message('Wallet PIN saved');
    });
  }

  Future<void> _addNumber(_PayoutMethod method) async {
    final number = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${method.label} number'),
        content: TextField(
          controller: number,
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      await Api.post('/profile/payout-methods', {
        'provider': method.provider,
        'accountNumber': number.text.trim(),
      });
      await _load();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                        'Profile & Payouts',
                        style: TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 24),
              _ProfileCard(
                name: _name,
                subtitle: _subtitle,
                kycStatus: _kycStatus,
              ),
              const SizedBox(height: 24),
              _ContactDetailsCard(
                editing: _editing,
                phoneController: _phoneController,
                emailController: _emailController,
                locationController: _locationController,
                onEdit: _toggleEdit,
              ),
              const SizedBox(height: 24),
              _PayoutAccountsCard(
                accounts: _accounts,
                onSelect: _makePrimary,
                onAddMethod: _showAddMethodSheet,
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: _setPin,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Set wallet PIN'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddMethodSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFDFDFB),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add payout method',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose a supported mobile money account.',
                style: TextStyle(color: Color(0xFF5F6570), fontSize: 14),
              ),
              const SizedBox(height: 14),
              for (final method in _PayoutMethod.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _PayoutMethodIcon(method: method),
                  title: Text(method.label),
                  onTap: () {
                    Navigator.of(context).pop();
                    _addNumber(method);
                  },
                ),
            ],
          ),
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.subtitle,
    required this.kycStatus,
  });

  final String name;
  final String subtitle;
  final String kycStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF8),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0D5E3C), width: 1.5),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 16,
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
                const SizedBox(height: 7),
                if (kycStatus == 'approved')
                  const _KycVerifiedBadge()
                else if (kycStatus.isNotEmpty)
                  Text('KYC: ${kycStatus.replaceAll('_', ' ')}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KycVerifiedBadge extends StatelessWidget {
  const _KycVerifiedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4E9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_outlined, color: Color(0xFF0D715C), size: 14),
          SizedBox(width: 5),
          Text(
            'KYC Verified',
            style: TextStyle(
              color: Color(0xFF0D715C),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactDetailsCard extends StatelessWidget {
  const _ContactDetailsCard({
    required this.editing,
    required this.phoneController,
    required this.emailController,
    required this.locationController,
    required this.onEdit,
  });

  final bool editing;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController locationController;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Contact details',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0D5E3C),
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(
                  editing ? Icons.check : Icons.edit_outlined,
                  size: 15,
                ),
                label: Text(
                  editing ? 'Done' : 'Edit',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ContactField(
            label: 'Phone number',
            controller: phoneController,
            editing: false,
          ),
          const SizedBox(height: 12),
          _ContactField(
            label: 'Email address',
            controller: emailController,
            editing: editing,
          ),
          const SizedBox(height: 12),
          _ContactField(
            label: 'City & country',
            controller: locationController,
            editing: editing,
          ),
        ],
      ),
    );
  }
}

class _ContactField extends StatelessWidget {
  const _ContactField({
    required this.label,
    required this.controller,
    required this.editing,
  });

  final String label;
  final TextEditingController controller;
  final bool editing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF5F6570),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 44,
          child: TextField(
            controller: controller,
            readOnly: !editing,
            style: const TextStyle(color: Color(0xFF17202D), fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF0F2F2),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE1E6E3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF0D715C),
                  width: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _PayoutMethod { mtn, orange }

extension on _PayoutMethod {
  String get label => switch (this) {
    _PayoutMethod.mtn => 'MTN MoMo',
    _PayoutMethod.orange => 'Orange Money',
  };

  String get provider => switch (this) {
    _PayoutMethod.mtn => 'mtn_momo',
    _PayoutMethod.orange => 'orange_money',
  };

  Color get accent => switch (this) {
    _PayoutMethod.mtn => const Color(0xFFDD7900),
    _PayoutMethod.orange => const Color(0xFF984508),
  };

  Color get background => switch (this) {
    _PayoutMethod.mtn => const Color(0xFFFFEBD7),
    _PayoutMethod.orange => const Color(0xFFFFEEE4),
  };

  IconData get icon => switch (this) {
    _PayoutMethod.mtn => Icons.phone_android,
    _PayoutMethod.orange => Icons.account_balance_wallet_outlined,
  };
}

class _PayoutAccountsCard extends StatelessWidget {
  const _PayoutAccountsCard({
    required this.accounts,
    required this.onSelect,
    required this.onAddMethod,
  });

  final List<dynamic> accounts;
  final ValueChanged<dynamic> onSelect;
  final VoidCallback onAddMethod;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Linked payout account',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Where your harvest returns are sent',
            style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (accounts.isEmpty) const Text('No payout account yet.'),
          for (final item in accounts) ...[
            _PayoutAccountTile(
              method: item['provider'] == 'mtn_momo'
                  ? _PayoutMethod.mtn
                  : _PayoutMethod.orange,
              account: '${item['account_number']}',
              primary: item['is_primary'] == true,
              onTap: () => onSelect(item['id']),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 15),
          const Divider(height: 1, color: Color(0xFFE1E6E3)),
          const SizedBox(height: 11),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Instant MoMo settlements',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: onAddMethod,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0D5E3C),
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  '+ Add method',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayoutAccountTile extends StatelessWidget {
  const _PayoutAccountTile({
    required this.method,
    required this.account,
    required this.primary,
    required this.onTap,
  });

  final _PayoutMethod method;
  final String account;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: primary ? const Color(0xFFF9FCF9) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primary ? const Color(0xFF0D5E3C) : const Color(0xFFE1E6E3),
            width: primary ? 1.7 : 1,
          ),
        ),
        child: Row(
          children: [
            _PayoutMethodIcon(method: method),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.label,
                    style: const TextStyle(
                      color: Color(0xFF17202D),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    account,
                    style: const TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            if (primary)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D5E3C),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'Primary',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              const Icon(
                Icons.radio_button_unchecked,
                color: Color(0xFF68716D),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _PayoutMethodIcon extends StatelessWidget {
  const _PayoutMethodIcon({required this.method});

  final _PayoutMethod method;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: method == _PayoutMethod.mtn ? method.accent : method.background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        method.icon,
        size: 20,
        color: method == _PayoutMethod.mtn
            ? Colors.white
            : const Color(0xFF984508),
      ),
    );
  }
}
