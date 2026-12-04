import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;
  bool _loading = false;

   Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.signIn(email: _email.text.trim(), password: _password.text);
    } on AuthError catch (e) {
      // كلمة مرور غلط أو ما في نت: نوقف التحميل ونعرض الرسالة
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.afterAuth, (_) => false);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'تسجيل الدخول',
      largeTitle: true,
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeading(
                eyebrow: 'أهلاً بكِ في نبض',
                title: 'سعداء بعودتكِ',
                subtitle: 'أدخلي بياناتكِ للعودة إلى رحلة حملكِ.',
              ),
              const SizedBox(height: 26),
              AppTextField(
                label: 'البريد الإلكتروني',
                required: true,
                hint: 'name@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                validator: Validators.email,
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'كلمة المرور',
                required: true,
                hint: 'ثمانية أحرف على الأقل',
                controller: _password,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.password,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => Navigator.of(context).pushNamed(Routes.forgotPassword),
                    child: const Text('نسيتِ كلمة المرور؟', style: TextStyle(color: AppColors.link, fontSize: 13)),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => setState(() => _remember = !_remember),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('تذكّريني', style: TextStyle(color: AppColors.textSoft, fontSize: 13)),
                        Checkbox(
                          value: _remember,
                          activeColor: AppColors.rose,
                          side: const BorderSide(color: AppColors.textHint, width: 1.2),
                          visualDensity: VisualDensity.compact,
                          onChanged: (v) => setState(() => _remember = v ?? false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'تسجيل الدخول', loading: _loading, onPressed: _submit),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('ليس لديكِ حساب؟ ', style: TextStyle(color: AppColors.textSoft, fontSize: 12.5)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed(Routes.signup),
                    child: const Text('أنشئي حساباً',
                        style: TextStyle(color: AppColors.rose, fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
