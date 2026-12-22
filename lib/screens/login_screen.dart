import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';
import 'profile_setup_screen.dart';

/// Redirects unauthenticated users to [NShopLoginScreen] before liking,
/// adding to bag, or checking out.
bool requireNShopLogin(
  BuildContext context, {
  String action = 'like or add timepieces',
}) {
  final state = NShopScope.of(context);
  if (state.isSignedIn) return true;
  showNShopToast(
    context,
    'Please sign in to $action',
    icon: Icons.lock_outline_rounded,
  );
  Navigator.of(context).push(
    nshopRoute<void>(const NShopLoginScreen()),
  );
  return false;
}

class NShopLoginScreen extends StatefulWidget {
  const NShopLoginScreen({super.key});

  @override
  State<NShopLoginScreen> createState() => _NShopLoginScreenState();
}

class _NShopLoginScreenState extends State<NShopLoginScreen> {
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _googleLoading = false;
  bool _sendingVerification = false;
  String? _errorMsg;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  DateTime? _lastOtpSentAt;
  String? _lastOtpEmail;

  int _otpCooldownRemaining(String email) {
    final clean = email.trim().toLowerCase();
    if (_lastOtpSentAt == null || _lastOtpEmail != clean) return 0;
    final elapsed = DateTime.now().difference(_lastOtpSentAt!).inSeconds;
    return elapsed >= 60 ? 0 : 60 - elapsed;
  }

  void _recordOtpSent(String email) {
    _lastOtpSentAt = DateTime.now();
    _lastOtpEmail = email.trim().toLowerCase();
  }

  Future<void> _submitAuth() async {
    final state = NShopScope.of(context);
    if (_isSignUp) {
      final err = state.validateNewAccount(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
      if (err != null) {
        setState(() => _errorMsg = err);
        return;
      }
      final cooldown = _otpCooldownRemaining(_emailCtrl.text);
      if (cooldown > 0) {
        setState(() => _errorMsg =
            'Please wait ${cooldown}s before requesting another OTP.');
        return;
      }
      setState(() {
        _errorMsg = null;
        _sendingVerification = true;
      });
      final code = (100000 + Random.secure().nextInt(900000)).toString();
      final emailErr = await NShopSupabaseService.sendVerificationEmail(
        to: _emailCtrl.text.trim(),
        customerName: _nameCtrl.text.trim(),
        code: code,
      );
      if (!mounted) return;
      _recordOtpSent(_emailCtrl.text);
      setState(() => _sendingVerification = false);
      _showEmailVerificationSheet(
        expectedCode: code,
        emailErr: emailErr,
      );
      return;
    }

    final err = await state.signInAsync(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }

    setState(() => _errorMsg = null);
    _navigateHome('Signed in as ${state.userName}');
  }

  void _showEmailVerificationSheet({
    required String expectedCode,
    String? emailErr,
  }) {
    final state = NShopScope.of(context);
    final codeCtrl = TextEditingController();
    String? sheetError;
    String activeCode = expectedCode;
    String? statusMsg = emailErr == null
        ? 'Verification code sent via Resend to ${_emailCtrl.text.trim()}'
        : (NShopSupabaseService.client == null
            ? 'Offline preview code: $activeCode'
            : 'Could not send email ($emailErr). Check Resend domain/key.');

    int cooldownSeconds = 60;
    Timer? cooldownTimer;
    bool timerStarted = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NShopColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NShopSpacing.radiusLg),
        ),
        side: BorderSide(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          if (!timerStarted) {
            timerStarted = true;
            cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
              if (!ctx.mounted) {
                t.cancel();
                return;
              }
              if (cooldownSeconds > 0) {
                setSheetState(() => cooldownSeconds--);
              } else {
                t.cancel();
              }
            });
          }
          return Padding(
          padding: EdgeInsets.fromLTRB(
            NShopSpacing.pageMargin,
            NShopSpacing.gutterLg,
            NShopSpacing.pageMargin,
            MediaQuery.viewInsetsOf(ctx).bottom + NShopSpacing.gutterXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Verify your email', style: NShopTextStyles.headlineSm),
              const SizedBox(height: NShopSpacing.gutterXs),
              Text(
                statusMsg ?? '',
                style: NShopTextStyles.bodySm.copyWith(
                  color: emailErr == null
                      ? NShopColors.primary
                      : NShopColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: NShopSpacing.gutterMd),
              TextField(
                controller: codeCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: NShopTextStyles.monoHeadlineSm,
                decoration: const InputDecoration(
                  labelText: '6-digit verification code',
                  hintText: '123456',
                  counterText: '',
                ),
              ),
              if (sheetError != null) ...[
                const SizedBox(height: NShopSpacing.gutterSm),
                Text(
                  sheetError!,
                  style: NShopTextStyles.bodySm.copyWith(
                    color: NShopColors.error,
                  ),
                ),
              ],
              const SizedBox(height: NShopSpacing.gutterLg),
              NShopPrimaryButton(
                label: 'Verify & create account',
                onTap: () {
                  if (codeCtrl.text.trim() != activeCode) {
                    setSheetState(
                      () => sheetError = 'Invalid code. Please try again.',
                    );
                    return;
                  }
                  final validationErr = state.validateNewAccount(
                    name: _nameCtrl.text,
                    email: _emailCtrl.text,
                    password: _passwordCtrl.text,
                  );
                  if (validationErr != null) {
                    setSheetState(() => sheetError = validationErr);
                    return;
                  }
                  // Close the modal sheet BEFORE createAccount triggers
                  // main.dart's pushAndRemoveUntil, otherwise Navigator.pop
                  // would pop the newly pushed ProfileSetupScreen.
                  Navigator.pop(ctx);
                  final err = state.createAccount(
                    name: _nameCtrl.text,
                    email: _emailCtrl.text,
                    password: _passwordCtrl.text,
                  );
                  if (err != null && mounted) {
                    setState(() => _errorMsg = err);
                    return;
                  }
                  if (mounted) {
                    _navigateHome(
                      'Email verified · Welcome, ${state.userName}!',
                    );
                  }
                },
              ),
              const SizedBox(height: NShopSpacing.gutterSm),
              NShopSecondaryButton(
                label: cooldownSeconds > 0
                    ? 'Resend OTP (${cooldownSeconds}s)'
                    : 'Resend verification code',
                onTap: cooldownSeconds > 0
                    ? () {}
                    : () async {
                        final nextCode = (100000 + Random.secure().nextInt(900000))
                            .toString();
                        final resendErr =
                            await NShopSupabaseService.sendVerificationEmail(
                          to: _emailCtrl.text.trim(),
                          customerName: _nameCtrl.text.trim(),
                          code: nextCode,
                        );
                        _recordOtpSent(_emailCtrl.text);
                        cooldownTimer?.cancel();
                        setSheetState(() {
                          activeCode = nextCode;
                          sheetError = null;
                          cooldownSeconds = 60;
                          timerStarted = false;
                          statusMsg = resendErr == null
                              ? 'New OTP sent to ${_emailCtrl.text.trim()}'
                              : (NShopSupabaseService.client == null
                                  ? 'Offline preview code: $activeCode'
                                  : 'Resend failed ($resendErr)');
                        });
                      },
              ),
            ],
          ),
        );
        },
      ),
    ).whenComplete(() => cooldownTimer?.cancel());
  }

  void _navigateHome(String message) {
    final state = NShopScope.of(context);
    showNShopToast(context, message, icon: Icons.check_circle_outline_rounded);
    Future.delayed(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        nshopRoute<void>(
          state.profileCompleted
              ? const NShopMainShell()
              : const NShopProfileSetupScreen(),
        ),
        (route) => false,
      );
    });
  }

  void _showForgotPasswordSheet() {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text);
    final codeCtrl = TextEditingController();
    final newPwCtrl = TextEditingController();
    String? sheetError;
    String? statusMsg;
    String? sentCode;
    bool sending = false;
    int cooldownSeconds = 0;
    Timer? cooldownTimer;

    void startCooldown(StateSetter setSheetState, BuildContext sheetCtx) {
      cooldownTimer?.cancel();
      cooldownSeconds = 60;
      cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!sheetCtx.mounted) {
          t.cancel();
          return;
        }
        if (cooldownSeconds > 0) {
          setSheetState(() => cooldownSeconds--);
        } else {
          t.cancel();
        }
      });
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NShopColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NShopSpacing.radiusLg),
        ),
        side: BorderSide(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final codeSent = sentCode != null;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                NShopSpacing.pageMargin,
                NShopSpacing.gutterLg,
                NShopSpacing.pageMargin,
                MediaQuery.viewInsetsOf(ctx).bottom + NShopSpacing.gutterXl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reset password · OTP',
                          style: NShopTextStyles.headlineSm),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: NShopSpacing.gutterSm),
                  Text('Account email', style: NShopTextStyles.labelMd),
                  const SizedBox(height: NShopSpacing.gutterXs),
                  TextField(
                    controller: resetEmailCtrl,
                    enabled: !codeSent,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'you@example.com',
                    ),
                  ),
                  if (statusMsg != null) ...[
                    const SizedBox(height: NShopSpacing.gutterSm),
                    Text(
                      statusMsg!,
                      style: NShopTextStyles.bodySm.copyWith(
                        color: NShopColors.primary,
                      ),
                    ),
                  ],
                  if (codeSent) ...[
                    const SizedBox(height: NShopSpacing.gutterMd),
                    Text('6-digit OTP code', style: NShopTextStyles.labelMd),
                    const SizedBox(height: NShopSpacing.gutterXs),
                    TextField(
                      controller: codeCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: NShopTextStyles.monoMd,
                      decoration: const InputDecoration(
                        hintText: '123456',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: NShopSpacing.gutterMd),
                    Text('New password', style: NShopTextStyles.labelMd),
                    const SizedBox(height: NShopSpacing.gutterXs),
                    TextField(
                      controller: newPwCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Minimum 6 characters',
                      ),
                    ),
                  ],
                  if (sheetError != null) ...[
                    const SizedBox(height: NShopSpacing.gutterSm),
                    Text(
                      sheetError!,
                      style: NShopTextStyles.bodySm.copyWith(
                        color: NShopColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: NShopSpacing.gutterLg),
                  NShopPrimaryButton(
                    label: sending
                        ? 'Sending OTP...'
                        : (codeSent
                            ? 'Verify OTP & update password'
                            : 'Send OTP code'),
                    onTap: sending
                        ? () {}
                        : () async {
                            final email = resetEmailCtrl.text.trim();
                            if (!codeSent) {
                              if (!email.contains('@') ||
                                  !email.contains('.')) {
                                setSheetState(() => sheetError =
                                    'Please enter a valid email address.');
                                return;
                              }
                              final existingCooldown =
                                  _otpCooldownRemaining(email);
                              if (existingCooldown > 0) {
                                setSheetState(() => sheetError =
                                    'Please wait ${existingCooldown}s before requesting another OTP.');
                                return;
                              }
                              setSheetState(() {
                                sending = true;
                                sheetError = null;
                              });
                              final code =
                                  (100000 + Random.secure().nextInt(900000))
                                      .toString();
                              final err = await NShopSupabaseService
                                  .sendVerificationEmail(
                                to: email,
                                customerName: email.split('@').first,
                                code: code,
                              );
                              _recordOtpSent(email);
                              if (!ctx.mounted) return;
                              startCooldown(setSheetState, ctx);
                              setSheetState(() {
                                sending = false;
                                sentCode = code;
                                statusMsg = err == null
                                    ? 'OTP sent via Resend to $email'
                                    : (NShopSupabaseService.client == null
                                        ? 'Offline preview code: $code'
                                        : 'Could not send email ($err)');
                              });
                              return;
                            }

                            if (codeCtrl.text.trim() != sentCode) {
                              setSheetState(
                                  () => sheetError = 'Invalid OTP code.');
                              return;
                            }
                            final err = NShopScope.of(context).resetPassword(
                              email: email,
                              newPassword: newPwCtrl.text,
                            );
                            if (err != null) {
                              setSheetState(() => sheetError = err);
                              return;
                            }
                            _emailCtrl.text = email;
                            _passwordCtrl.text = newPwCtrl.text;
                            Navigator.pop(ctx);
                            showNShopToast(
                              context,
                              'Password updated for ${_emailCtrl.text}',
                              icon: Icons.lock_reset_rounded,
                            );
                          },
                  ),
                  if (codeSent) ...[
                    const SizedBox(height: NShopSpacing.gutterSm),
                    NShopSecondaryButton(
                      label: cooldownSeconds > 0
                          ? 'Resend OTP (${cooldownSeconds}s)'
                          : 'Resend OTP code',
                      onTap: cooldownSeconds > 0
                          ? () {}
                          : () async {
                              final email = resetEmailCtrl.text.trim();
                              final nextCode =
                                  (100000 + Random.secure().nextInt(900000))
                                      .toString();
                              final resendErr = await NShopSupabaseService
                                  .sendVerificationEmail(
                                to: email,
                                customerName: email.split('@').first,
                                code: nextCode,
                              );
                              _recordOtpSent(email);
                              if (!ctx.mounted) return;
                              startCooldown(setSheetState, ctx);
                              setSheetState(() {
                                sentCode = nextCode;
                                sheetError = null;
                                statusMsg = resendErr == null
                                    ? 'New OTP sent to $email'
                                    : (NShopSupabaseService.client == null
                                        ? 'Offline preview code: $nextCode'
                                        : 'Resend failed ($resendErr)');
                              });
                            },
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() => cooldownTimer?.cancel());
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: NShopResponsiveFrame(
          maxWidth: 460,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              NShopSpacing.pageMargin,
              NShopSpacing.gutterXl,
              NShopSpacing.pageMargin,
              NShopSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Brand Header
                NShopStaggerEntrance(
                  index: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          NShopIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Back',
                            onTap: () => Navigator.of(context).canPop()
                                ? Navigator.of(context).pop()
                                : Navigator.of(context).pushReplacement(
                                    nshopRoute<void>(
                                        const NShopOnboardingScreen()),
                                  ),
                          ),
                          const SizedBox(width: NShopSpacing.gutterSm),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border: Border.all(
                                color: NShopColors.onSurface,
                                width: NShopSpacing.borderWidth,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/images/nshop_logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: NShopSpacing.gutterSm),
                          Text('NShop', style: NShopTextStyles.headlineSm),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NShopSpacing.gutterSm,
                          vertical: NShopSpacing.gutterXs,
                        ),
                        decoration: BoxDecoration(
                          color: NShopColors.secondaryContainer,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radiusFull),
                          border: Border.all(color: NShopColors.secondary),
                        ),
                        child: Text(
                          'EDITION 01',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.section),

                // Headline
                NShopStaggerEntrance(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Curated essentials, ready to ship.',
                        style: NShopTextStyles.displayLgMobile,
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Text(
                        _isSignUp
                            ? 'Create your NShop profile to unlock member drops, saved sizing, and live tracking.'
                            : 'Sign in to access member drops, saved sizing, and live order tracking.',
                        style: NShopTextStyles.bodyMd.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Animated Mode Switcher
                NShopStaggerEntrance(
                  index: 2,
                  child: Container(
                    padding: const EdgeInsets.all(NShopSpacing.gutterXs),
                    decoration: BoxDecoration(
                      color: NShopColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.outlineVariant,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final halfWidth = constraints.maxWidth / 2;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: NShopMotion.surfaceEnter,
                              curve: NShopMotion.easeStateChange,
                              left: _isSignUp ? halfWidth : 0,
                              top: 0,
                              bottom: 0,
                              width: halfWidth,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: NShopColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(
                                      NShopSpacing.radiusSm),
                                  border: Border.all(
                                    color: NShopColors.onSurface,
                                    width: NShopSpacing.borderWidth,
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() {
                                      _isSignUp = false;
                                      _errorMsg = null;
                                    }),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: NShopSpacing.gutterSm,
                                      ),
                                      child: Text(
                                        'Sign in',
                                        textAlign: TextAlign.center,
                                        style: NShopTextStyles.labelLg.copyWith(
                                          color: !_isSignUp
                                              ? NShopColors.onSurface
                                              : NShopColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() {
                                      _isSignUp = true;
                                      _errorMsg = null;
                                      if (_emailCtrl.text ==
                                          'maya@nshop.studio') {
                                        _emailCtrl.clear();
                                        _passwordCtrl.clear();
                                      }
                                    }),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: NShopSpacing.gutterSm,
                                      ),
                                      child: Text(
                                        'Create account',
                                        textAlign: TextAlign.center,
                                        style: NShopTextStyles.labelLg.copyWith(
                                          color: _isSignUp
                                              ? NShopColors.onSurface
                                              : NShopColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterLg),

                // Inline Validation Banner
                AnimatedSize(
                  duration: NShopMotion.stateChange,
                  child: _errorMsg != null
                      ? Container(
                          margin: const EdgeInsets.only(
                              bottom: NShopSpacing.gutterMd),
                          padding: const EdgeInsets.all(NShopSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: NShopColors.errorContainer,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.error,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 18,
                                color: NShopColors.onErrorContainer,
                              ),
                              const SizedBox(width: NShopSpacing.gutterSm),
                              Expanded(
                                child: Text(
                                  _errorMsg!,
                                  style: NShopTextStyles.bodySm.copyWith(
                                    color: NShopColors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Form
                NShopStaggerEntrance(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSize(
                        duration: NShopMotion.surfaceEnter,
                        curve: NShopMotion.easeDrawerSlide,
                        child: _isSignUp
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    bottom: NShopSpacing.gutterLg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Full name',
                                        style: NShopTextStyles.labelMd),
                                    const SizedBox(
                                        height: NShopSpacing.gutterXs),
                                    TextField(
                                      controller: _nameCtrl,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      style: NShopTextStyles.bodyMd,
                                      decoration: const InputDecoration(
                                        hintText: 'Alex Rivera',
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      Text('Email', style: NShopTextStyles.labelMd),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: NShopTextStyles.bodyMd,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            size: 20,
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                      ),

                      const SizedBox(height: NShopSpacing.gutterLg),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Password', style: NShopTextStyles.labelMd),
                          if (!_isSignUp)
                            GestureDetector(
                              onTap: _showForgotPasswordSheet,
                              child: Text(
                                'Forgot password?',
                                style: NShopTextStyles.labelMd.copyWith(
                                  color: NShopColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: NShopSpacing.gutterXs),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        onSubmitted: (_) => _submitAuth(),
                        style: NShopTextStyles.bodyMd,
                        decoration: InputDecoration(
                          hintText: _isSignUp
                              ? 'Minimum 6 characters'
                              : 'Enter password',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: NShopColors.onSurfaceVariant,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: NShopColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: NShopSpacing.gutterLg),

                      NShopPrimaryButton(
                        label: _sendingVerification
                            ? 'Sending verification...'
                            : (_isSignUp
                                ? 'Create NShop account'
                                : 'Sign in to NShop'),
                        trailingIcon: Icons.arrow_forward_rounded,
                        onTap: _sendingVerification ? () {} : _submitAuth,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Google Sign-In Only
                NShopStaggerEntrance(
                  index: 4,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                              child: Divider(color: NShopColors.outlineVariant)),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: NShopSpacing.gutterMd),
                            child: Text(
                              'OR CONTINUE WITH',
                              style: NShopTextStyles.labelSm.copyWith(
                                color: NShopColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Expanded(
                              child: Divider(color: NShopColors.outlineVariant)),
                        ],
                      ),
                      const SizedBox(height: NShopSpacing.gutterMd),
                      NShopPressScale(
                        onTap: _googleLoading
                            ? null
                            : () async {
                                setState(() {
                                  _googleLoading = true;
                                  _errorMsg = null;
                                });
                                final err = await state.signInWithGoogle();
                                if (!mounted) return;
                                setState(() => _googleLoading = false);
                                if (err != null) {
                                  setState(() => _errorMsg = err);
                                  return;
                                }
                                if (state.isSignedIn) {
                                  _navigateHome('Signed in with Google');
                                }
                              },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: NShopSpacing.gutterXl,
                            vertical: NShopSpacing.gutterMd,
                          ),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLowest,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.onSurface,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_googleLoading)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: NShopColors.primary,
                                  ),
                                )
                              else
                                const NShopGoogleLogo(size: 20),
                              const SizedBox(width: NShopSpacing.gutterMd),
                              Flexible(
                                child: Text(
                                  _googleLoading
                                      ? 'Connecting to Google...'
                                      : 'Continue with Google',
                                  overflow: TextOverflow.ellipsis,
                                  style: NShopTextStyles.labelLg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterXl),
                      const Divider(color: NShopColors.outlineVariant),
                      const SizedBox(height: NShopSpacing.gutterMd),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'NShop Horology · Edition 01',
                              overflow: TextOverflow.ellipsis,
                              style: NShopTextStyles.bodySm,
                            ),
                          ),
                          const SizedBox(width: NShopSpacing.gutterSm),
                          GestureDetector(
                            onTap: () => Navigator.of(context)
                                .pushNamed('/admin-login'),
                            child: Text(
                              'Admin Login',
                              style: NShopTextStyles.labelSm.copyWith(
                                color: NShopColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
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
