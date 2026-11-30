import 'package:flutter/material.dart';

import '../../core/services/notification_service.dart';
import '../../core/services/profile_store.dart';
import '../../core/theme/app_colors.dart';
import '../rafq/rafq_screen.dart';
import 'account_tab.dart';
import 'home_tab.dart';
import 'services_tab.dart';

/// الهيكل الرئيسي بعد تسجيل الدخول: 3 تبويبات + زر رفق العائم
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 1; // الرئيسية بالنص

  @override
  void initState() {
    super.initState();
    ProfileStore.instance.load();
    // إذا التطبيق انفتح من إشعار، بنفتح شاشة الإشعارات
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final payload = NotificationService.instance.consumeLaunchPayload();
      final b = NotificationService.onTapScreen;
      if (mounted && payload != null && b != null) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => b(payload)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [const ServicesTab(), const HomeTab(), const AccountTab()];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: IndexedStack(index: _tab, children: pages),
      ),
      // رفق: زر عائم فوق شريط التنقل، ما بيغطي المحتوى
      floatingActionButton: const RafqFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _NavBar(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class RafqFab extends StatelessWidget {
  const RafqFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'افتحي رفق، مساعدك الذكي',
      child: GestureDetector(
        onTap: () => RafqScreen.open(context),
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.buttonGradient,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [BoxShadow(color: AppColors.rose.withAlpha(90), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: const Icon(Icons.favorite_outline_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    // الترتيب من اليمين: حسابي، الرئيسية، الخدمات
    const items = [
      (Icons.volunteer_activism_outlined, 'الخدمات'),
      (Icons.home_outlined, 'الرئيسية'),
      (Icons.person_outline_rounded, 'حسابي'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(items[i].$1, color: i == index ? AppColors.roseDeep : AppColors.textSoft, size: 26),
                      const SizedBox(height: 2),
                      Text(items[i].$2,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            color: i == index ? AppColors.roseDeep : AppColors.textSoft,
                          )),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
