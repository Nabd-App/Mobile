import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

    Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendResetCode(_email.text.trim());
    } on AuthError catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    // Firebase بيبعت رابط مش رمز، فبنرجّعها لصفحة الدخول
    // TODO(ملك): شاشة «افحصي إيميلك» بدل شاشة الرمز
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('بعتنالك رابط على إيميلك. افتحيه وغيّري كلمة المرور، وبعدين ادخلي من جديد'),
      duration: Duration(seconds: 6),
    ));
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'استعادة كلمة المرور',
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: IconBadge(icon: Icons.lock_outline)),
              const SizedBox(height: 20),
              const AuthHeading(
                title: 'لا تقلقي، سنساعدكِ',
                subtitle: 'أدخلي بريدكِ وسنرسل لكِ رمزاً لتعيين كلمة مرور جديدة.',
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'البريد الإلكتروني',
                hint: 'name@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.done,
                validator: Validators.email,
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'تأكيد', loading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ],
    );
  }
}
