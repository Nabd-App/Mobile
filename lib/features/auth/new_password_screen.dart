import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/primary_button.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await AuthService.instance.setNewPassword(_password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushReplacementNamed(Routes.passwordSuccess);
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'تعيين كلمة المرور الجديدة',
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
                label: 'ادخلي كلمة المرور الجديدة',
                hint: 'ثمانية أحرف على الأقل',
                controller: _password,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'أكدي كلمة المرور الجديدة',
                hint: '••••••••••',
                controller: _confirm,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.match(() => _password.text),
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
