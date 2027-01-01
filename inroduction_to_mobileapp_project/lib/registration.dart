import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'otp_verification.dart';

enum RegistrationRole { investor, farmer }

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, this.role = RegistrationRole.investor});

  final RegistrationRole role;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool _passwordVisible = false;
  bool _phoneSelected = true;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _createAccount() async {
    final login = (_phoneSelected ? _phone : _email).text.trim();
    try {
      await Api.register(
        fullName: _name.text.trim(),
        login: login,
        password: _password.text,
        role: widget.role.name,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const OtpVerificationScreen(),
          settings: RouteSettings(arguments: login),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInvestor = widget.role == RegistrationRole.investor;
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE1E6E3)),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back, size: 19),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isInvestor ? Icons.trending_up : Icons.agriculture_outlined,
                    size: 16,
                    color: Color(0xFF0D715C),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    isInvestor ? 'Investor Account' : 'Farmer Account',
                    style: const TextStyle(
                      color: Color(0xFF0D715C),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                'Create your account',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isInvestor
                    ? 'Sign up with your mobile number or email to start\n'
                          'investing in verified farms.'
                    : 'Sign up with your mobile number or email to start\n'
                          'raising capital for your farm.',
                style: const TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 19, 20, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE1E6E3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 54,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _phoneSelected = true),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _phoneSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                  border: _phoneSelected
                                      ? Border.all(
                                          color: const Color(0xFFE4E8E6),
                                        )
                                      : null,
                                ),
                                child: const Text(
                                  'Phone Number',
                                  style: TextStyle(
                                    color: Color(0xFF17202D),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _phoneSelected = false),
                              child: Container(
                                alignment: Alignment.center,
                                child: const Text(
                                  'Email',
                                  style: TextStyle(
                                    color: Color(0xFF5F6570),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Full name',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _textField(_name, 'Amara Ndiaye'),
                    const SizedBox(height: 7),
                    const Text(
                      'Matches your national ID for fast KYC verification',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _phoneSelected ? 'Mobile number' : 'Email address',
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_phoneSelected)
                      SizedBox(
                        height: 54,
                        child: Row(
                          children: [
                            Container(
                              width: 82,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F3F2),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: const Color(0xFFE1E6E3),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '+237',
                                    style: TextStyle(
                                      color: Color(0xFF17202D),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 17,
                                    color: Color(0xFF5F6570),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: _textField(_phone, '674289104')),
                          ],
                        ),
                      )
                    else
                      _textField(_email, 'amara@example.com'),
                    const SizedBox(height: 8),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: Color(0xFF0D715C),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Valid Cameroon MTN/Orange format — SMS OTP\n'
                            'will be sent',
                            style: TextStyle(
                              color: Color(0xFF0D715C),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    const Text(
                      'Create password or 6-digit PIN',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 54,
                      child: TextField(
                        obscureText: !_passwordVisible,
                        controller: _password,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 16,
                          letterSpacing: 4,
                        ),
                        decoration: _inputDecoration().copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              size: 20,
                              color: const Color(0xFF5F6570),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: Color(0xFF0D715C),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'At least 8 characters',
                            style: TextStyle(
                              color: Color(0xFF0D715C),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: Color(0xFF0D715C),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Includes a number and symbol',
                            style: TextStyle(
                              color: Color(0xFF0D715C),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 58),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  key: const ValueKey('registration-create-account'),
                  onPressed: _createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF075E4D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Create Account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              const Center(
                child: Text(
                  'By creating an account, you agree to Fambase\'s Terms and\n'
                  'Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF5F6570),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint) {
    return SizedBox(
      height: 54,
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: Color(0xFF17202D),
          fontSize: 15,
          letterSpacing: 1,
        ),
        decoration: _inputDecoration().copyWith(hintText: hint),
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE1E6E3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFF0D715C), width: 1.2),
      ),
    );
  }
}
