import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class NShopProfileSetupScreen extends StatefulWidget {
  const NShopProfileSetupScreen({super.key});

  @override
  State<NShopProfileSetupScreen> createState() =>
      _NShopProfileSetupScreenState();
}

class _NShopProfileSetupScreenState extends State<NShopProfileSetupScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _cityCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = NShopScope.of(context);
    if (_nameCtrl.text.isEmpty) _nameCtrl.text = state.userName;
    if (_phoneCtrl.text.isEmpty) _phoneCtrl.text = state.phoneNumber;
    if (_addressCtrl.text.isEmpty) _addressCtrl.text = state.shippingAddress;
    if (_cityCtrl.text.isEmpty) _cityCtrl.text = state.city;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final city = _cityCtrl.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMsg = 'Please enter your full name.');
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      setState(
        () => _errorMsg = 'Please enter a valid 10-digit mobile number.',
      );
      return;
    }
    if (address.isEmpty) {
      setState(() => _errorMsg = 'Please enter your delivery address.');
      return;
    }

    final state = NShopScope.of(context);
    state.completeProfileDetails(
      name: name,
      phone: phone,
      address: address,
      cityValue: city,
    );

    showNShopToast(
      context,
      'Profile saved · Welcome to ${NShopState.brandName}',
      icon: Icons.check_circle_outline_rounded,
    );
    Navigator.of(context).pushAndRemoveUntil(
      nshopRoute<void>(const NShopMainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: NShopResponsiveFrame(
          maxWidth: 480,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(NShopSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    NShopIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onTap: () => Navigator.of(context).canPop()
                          ? Navigator.of(context).pop()
                          : Navigator.of(context).pushReplacement(
                              nshopRoute<void>(const NShopLoginScreen()),
                            ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterSm),
                    const Expanded(
                      child: NShopAnimatedBrandHeader(subtitle: 'MEMBER PROFILE'),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterXl),
                NShopStaggerEntrance(
                  index: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete your details',
                        style: NShopTextStyles.displayLgMobile,
                      ),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      Text(
                        'Signed in as ${state.userEmail}. Add your contact and courier details for insured watch delivery.',
                        style: NShopTextStyles.bodyMd.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: NShopSpacing.gutterXl),
                if (_errorMsg != null)
                  Container(
                    margin:
                        const EdgeInsets.only(bottom: NShopSpacing.gutterMd),
                    padding: const EdgeInsets.all(NShopSpacing.gutterMd),
                    decoration: BoxDecoration(
                      color: NShopColors.errorContainer,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.error,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: NShopTextStyles.bodySm.copyWith(
                        color: NShopColors.onErrorContainer,
                      ),
                    ),
                  ),
                NShopStaggerEntrance(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Full name', style: NShopTextStyles.labelMd),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                          hintText: 'Alex Rivera',
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Text('Mobile number (10 digits)',
                          style: NShopTextStyles.labelMd),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.phone_outlined, size: 20),
                          hintText: '10-digit mobile number',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Text('Delivery address', style: NShopTextStyles.labelMd),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _addressCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          prefixIcon:
                              Icon(Icons.location_on_outlined, size: 20),
                          hintText: '42 MG Road, Indiranagar',
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Text('City / State', style: NShopTextStyles.labelMd),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.public_rounded, size: 20),
                          hintText: 'Bengaluru, India',
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterXl),
                      NShopPrimaryButton(
                        label: 'Save & enter storefront',
                        trailingIcon: Icons.arrow_forward_rounded,
                        onTap: _saveAndContinue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
