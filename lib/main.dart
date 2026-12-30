import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const CoveriaApp());
}

class CoveriaApp extends StatelessWidget {
  const CoveriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کاوریا',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates:
          GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14584C),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5EF),
      ),
      home: const CoveriaHome(),
    );
  }
}

class CoveriaHome extends StatefulWidget {
  const CoveriaHome({super.key});

  @override
  State<CoveriaHome> createState() => _CoveriaHomeState();
}

class _CoveriaHomeState extends State<CoveriaHome> {
  int page = 0;
  String sofa = 'مبل راحتی';
  String cover = 'پارچه‌ای';
  String fabric = 'انتخاب نشده';
  String message = '';
  final Map<String, TextEditingController> fields = {};

  TextEditingController controller(String key) {
    return fields.putIfAbsent(
      key,
      () => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }

  Widget item(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback action,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: action,
      ),
    );
  }

  Widget input(String name) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller(name),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: name,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('کاوریا'),
        const Text(
          'مرجع تخصصی آموزش و سفارش کاور مبلمان',
        ),
        const SizedBox(height: 24),
        item(
          Icons.school,
          'آموزش دوخت',
          'یادگیری مرحله‌به‌مرحله',
          () => setState(() => page = 1),
        ),
        item(
          Icons.receipt_long,
          'ثبت سفارش',
          'انتخاب کاور و محاسبه هزینه',
          () => setState(() => page = 2),
        ),
        item(
          Icons.straighten,
          'اندازه‌گیری',
          'ثبت ابعاد مبلمان',
          () => setState(() => page = 3),
        ),
        item(
          Icons.person,
          'حساب کاربری',
          'اشتراک و اطلاعات کاربر',
          () => setState(() => page = 4),
        ),
      ],
    );
  }

  Widget trainingPage() {
    final lessons = [
      'شناخت انواع مبلمان',
      'اندازه‌گیری صحیح مبل',
      'الگوبرداری',
      'برش پارچه',
      'دوخت کاور',
      'نصب کاور روی مبلمان',
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('آموزش تخصصی دوخت'),
        for (final lesson in lessons)
          item(
            Icons.play_circle_outline,
            lesson,
            'درس مقدماتی',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(lesson)),
                    body: const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'محتوای آموزشی این بخش '
                        'در نسخه بعدی تکمیل می‌شود.',
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget orderPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('ثبت سفارش کاور'),
        DropdownButtonFormField<String>(
          value: sofa,
          decoration: const InputDecoration(
            labelText: 'نوع مبل',
          ),
          items: [
            'مبل راحتی',
            'مبل سلطنتی',
            'مبل ال',
            'سایر',
          ].map(
            (v) => DropdownMenuItem(
              value: v,
              child: Text(v),
            ),
          ).toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() => sofa = v);
            }
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: cover,
          decoration: const InputDecoration(
            labelText: 'نوع کاور',
          ),
          items: ['پارچه‌ای', 'سلفونی'].map(
            (v) => DropdownMenuItem(
              value: v,
              child: Text(v),
            ),
          ).toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() => cover = v);
            }
          },
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => fabric = v,
          decoration: const InputDecoration(
            labelText: 'جنس یا طرح پارچه',
          ),
        ),
        const SizedBox(height: 16),
        input('متراژ پارچه (متر)'),
        input('قیمت هر متر (تومان)'),
        input('هزینه دوخت (تومان)'),
        input('سایر هزینه‌ها (تومان)'),
        FilledButton(
          onPressed: () {
            final keys = [
              'متراژ پارچه (متر)',
              'قیمت هر متر (تومان)',
              'هزینه دوخت (تومان)',
              'سایر هزینه‌ها (تومان)',
            ];

            final values = keys.map(
              (k) => double.tryParse(
                controller(k).text,
              ),
            ).toList();

            if (values.any(
              (v) => v == null || v < 0,
            )) {
              setState(() {
                message = 'لطفاً اعداد معتبر وارد کنید.';
              });
              return;
            }

            final total =
                values[0]! * values[1]! +
                values[2]! +
                values[3]!;

            setState(() {
              message =
                  'قیمت تمام‌شده: '
                  '${total.round()} تومان';
            });
          },
          child: const Text('محاسبه هزینه'),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }

  Widget measurementPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('اندازه‌گیری مبلمان'),
        const Text(
          'تمام ابعاد را به سانتی‌متر وارد کنید.',
        ),
        const SizedBox(height: 16),
        for (final name in [
          'عرض مبل',
          'ارتفاع مبل',
          'عمق مبل',
          'عرض دسته',
          'ارتفاع نشیمن',
        ])
          input(name),
        FilledButton(
          onPressed: () {
            ScaffoldMessenger.of(context)
                .showSnackBar(
              const SnackBar(
                content: Text(
                  'ابعاد در فرم فعلی باقی می‌ماند. '
                  'ذخیره دائمی هنوز فعال نیست.',
                ),
              ),
            );
          },
          child: const Text('ثبت موقت ابعاد'),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('حساب کاربری'),
        item(
          Icons.workspace_premium,
          'اشتراک آموزشی',
          'به‌زودی',
          () {},
        ),
        item(
          Icons.history,
          'سوابق سفارش',
          'در حال توسعه',
          () {},
        ),
        item(
          Icons.settings,
          'تنظیمات',
          'در حال توسعه',
          () {},
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      trainingPage(),
      orderPage(),
      measurementPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('کاوریا'),
        centerTitle: true,
      ),
      body: pages[page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (value) {
          setState(() => page = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'خانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.school),
            label: 'آموزش',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt),
            label: 'سفارش',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten),
            label: 'ابعاد',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'حساب',
          ),
        ],
      ),
    );
  }
}
