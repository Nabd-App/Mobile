import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/widgets/area_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  AreaChoice? _area;
  bool _agree = false;
  bool _loading = false;
  bool _showAgreeError = false;

  Future<void> _submit() async {
    final valid = _form.currentState!.validate();
    setState(() => _showAgreeError = !_agree);
    if (!valid || !_agree) return;
    setState(() => _loading = true);
        try {
      await AuthService.instance.signUp(
        name: _name.text,
        phone: _phone.text,
        email: _email.text.trim(),
        password: _password.text,
      );
    } on AuthError catch (e) {
      // إيميل مستخدم، كلمة مرور ضعيفة، أو ما في نت
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    await ProfileStore.instance.setArea(
      governorateId: _area!.governorateId,
      locality: _area!.locality,
      displaced: _area!.displaced,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.setup, (_) => false);
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'إنشاء حساب',
      titleSize: 21,
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeading(
                eyebrow: 'أهلاً بكِ في نبض',
                title: 'لنبدأ رحلتكِ معاً',
                subtitle: 'بيانات بسيطة لإنشاء مساحتكِ الخاصة.',
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'الاسم الكامل',
                required: true,
                hint: 'مثال: سارة أحمد',
                controller: _name,
                validator: (v) => Validators.required(v, 'الاسم'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'رقم الهاتف',
                required: true,
                hint: '05X XXX XXXX',
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                validator: Validators.phone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'البريد الإلكتروني',
                required: true,
                hint: 'name@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              AreaField(onChanged: (a) => _area = a),
              const SizedBox(height: 16),
              AppTextField(
                label: 'كلمة المرور',
                required: true,
                hint: 'ثمانية أحرف على الأقل',
                controller: _password,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'تأكيد كلمة المرور',
                required: true,
                hint: 'أعيدي كتابة كلمة المرور',
                controller: _confirm,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.match(() => _password.text),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() {
                  _agree = !_agree;
                  if (_agree) _showAgreeError = false;
                }),
                child: Row(
                  children: [
                    Checkbox(
                      value: _agree,
                      activeColor: AppColors.checkbox,
                      side: const BorderSide(color: AppColors.textHint, width: 1.2),
                      onChanged: (v) => setState(() {
                        _agree = v ?? false;
                        if (_agree) _showAgreeError = false;
                      }),
                    ),
                    const Expanded(
                      child: Text.rich(TextSpan(
                        text: 'أوافق على ',
                        style: TextStyle(fontSize: 13, color: AppColors.textSoft),
                        children: [
                          TextSpan(
                            text: 'الشروط وسياسة الخصوصية',
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
                          ),
                        ],
                      )),
                    ),
                  ],
                ),
              ),
              if (_showAgreeError)
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 12),
                  child: Text('لازم توافقي على الشروط لإنشاء الحساب',
                      style: TextStyle(color: AppColors.error, fontSize: 12)),
                ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'إنشاء الحساب', loading: _loading, onPressed: _submit),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('لديكِ حساب بالفعل؟', style: TextStyle(color: AppColors.textSoft, fontSize: 12.5)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacementNamed(Routes.login),
                    child: const Text('سجّلي الدخول',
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
