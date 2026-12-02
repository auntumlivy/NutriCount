import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/bmi_utils.dart';
import '../widgets/app_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _dob = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = false;
  bool _loadingGoogle = false;
  bool _sembunyi = true;

  bool get _sedangProses => _loading || _loadingGoogle;

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (d != null) _dob.text = BmiUtils.fmtTanggal(d);
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate() || _sedangProses) return;
    setState(() => _loading = true);
    try {
      await AuthService().signUp(
        nama: _nama.text,
        email: _email.text,
        password: _pass.text,
        tglLahir: _dob.text,
      );

      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AuthService.pesanError(e))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signUpGoogle() async {
    if (_sedangProses) return;
    setState(() => _loadingGoogle = true);
    try {
      await AuthService().loginDenganGoogle();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AuthService.pesanError(e))));
      }
    } finally {
      if (mounted) setState(() => _loadingGoogle = false);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _pass.dispose();
    _dob.dispose();
    super.dispose();
  }

  Widget _kolomPassword() {
    return Column(
      children: [
        Text('PASSWORD',
            style: serif(
                size: AppText.small,
                weight: FontWeight.w400,
                color: AppColors.textHint,
                spacing: 2.5)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _pass,
          obscureText: _sembunyi,
          textAlign: TextAlign.center,
          validator: (v) => (v == null || v.length < 6)
              ? 'Password minimal 6 karakter'
              : null,
          decoration: InputDecoration(
            hintText: 'Minimal 6 karakter',
            prefixIcon: const SizedBox(width: 48),
            suffixIcon: IconButton(
              tooltip: _sembunyi ? 'Tampilkan password' : 'Sembunyikan password',
              icon: Icon(
                _sembunyi
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textHint,
              ),
              onPressed: () => setState(() => _sembunyi = !_sembunyi),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tombolGoogle() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _sedangProses ? null : _signUpGoogle,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textDark,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          side: const BorderSide(color: AppColors.sage, width: 1.5),
          shape: const StadiumBorder(),
        ),
        child: _loadingGoogle
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
              strokeWidth: 2.5, color: AppColors.sageDark),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.sageLight.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: const Text(
                'G',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.sageDark,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Daftar dengan Google',
                overflow: TextOverflow.ellipsis,
                style: serif(
                  size: AppText.body,
                  weight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
          child: Form(
            key: _form,
            child: Column(
              children: [
                Text('Create New\nAccount',
                    textAlign: TextAlign.center,
                    style: serif(size: AppText.hero, color: AppColors.sageLight)),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('Already Registered? Log in here.',
                      style: serif(
                          size: AppText.body,
                          weight: FontWeight.w400,
                          color: AppColors.textHint)),
                ),
                const SizedBox(height: 28),
                LabeledField(
                  label: 'Name',
                  controller: _nama,
                  hint: 'Nama lengkap',
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 18),
                LabeledField(
                  label: 'Email',
                  controller: _email,
                  hint: 'email@contoh.com',
                  keyboard: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Email tidak valid'
                      : null,
                ),
                const SizedBox(height: 18),
                _kolomPassword(),
                const SizedBox(height: 18),
                LabeledField(
                  label: 'Date of Birth',
                  controller: _dob,
                  hint: 'DD/MM/YYYY',
                  readOnly: true,
                  onTap: _pilihTanggal,
                  validator: (v) =>
                  (v == null || v.isEmpty) ? 'Tanggal lahir wajib diisi' : null,
                ),
                const SizedBox(height: 34),
                PrimaryButton(
                    label: 'Sign up',
                    onPressed: _sedangProses ? () {} : _signUp,
                    loading: _loading),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                        child: Divider(
                            color: AppColors.sageLight.withValues(alpha: 0.8))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('atau',
                          style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: AppText.small)),
                    ),
                    Expanded(
                        child: Divider(
                            color: AppColors.sageLight.withValues(alpha: 0.8))),
                  ],
                ),
                const SizedBox(height: 14),
                _tombolGoogle(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}ssss