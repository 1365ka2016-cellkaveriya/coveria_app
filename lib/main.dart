import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const MoblajApp());
}

class MoblajApp extends StatelessWidget {
  const MoblajApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مبلاژ',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates:
          GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFF3D81),
          onPrimary: Colors.white,
          secondary: Color(0xFF00BFAF),
          onSecondary: Colors.white,
          tertiary: Color(0xFFFFC400),
          onTertiary: Color(0xFF3B2B00),
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF29243A),
          error: Color(0xFFE53935),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFF3D81),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: Color(0x1AFF3D81),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF3D81),
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF3D81),
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFFAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFFB3CC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFFB3CC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFF3D81), width: 2),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFE3FAF6),
          selectedColor: const Color(0xFFFFD5E4),
          side: const BorderSide(color: Color(0xFF9AE8DE)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFFFD5E4),
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const MoblajHome(),
    );
  }
}

class MoblajHome extends StatefulWidget {
  const MoblajHome({super.key});

  @override
  State<MoblajHome> createState() => MoblajHomeState();
}

class MoblajHomeState extends State<MoblajHome> {
  int page = 0;
  String sofa = 'مبل راحتی';
  String cover = 'پارچه‌ای';
  String fabric = 'انتخاب نشده';
  String message = '';
  final Map<String, TextEditingController> fields = {};
  List<Map<String, dynamic>> savedOrders = [];
  Map<String, String> savedMeasurements = {};

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString('moblaj_orders');
    final measurementsJson = prefs.getString('moblaj_measurements');
    if (!mounted) return;
    setState(() {
      if (ordersJson != null) {
        try {
          savedOrders = (jsonDecode(ordersJson) as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        } catch (_) {
          savedOrders = [];
        }
      }
      if (measurementsJson != null) {
        try {
          savedMeasurements =
              Map<String, String>.from(jsonDecode(measurementsJson) as Map);
        } catch (_) {
          savedMeasurements = {};
        }
      }
    });
  }

  Future<void> _saveMeasurements() async {
    final names = ['عرض مبل', 'ارتفاع مبل', 'عمق مبل', 'عرض دسته', 'ارتفاع نشیمن'];
    final data = <String, String>{};
    for (final name in names) {
      final value = controller(name).text.trim();
      if (value.isNotEmpty) data[name] = value;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('moblaj_measurements', jsonEncode(data));
    if (!mounted) return;
    setState(() => savedMeasurements = data);
  }

  Future<void> _saveOrder(Map<String, dynamic> order) async {
    final prefs = await SharedPreferences.getInstance();
    savedOrders.insert(0, order);
    await prefs.setString('moblaj_orders', jsonEncode(savedOrders));
    if (mounted) setState(() {});
  }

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
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
    ),
    clipBehavior: Clip.antiAlias,
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFE4EA),
            Color(0xFFE3F8F1),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.white,
          child: Icon(
            icon,
            color: Color(0xFFE87991),
            size: 27,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_left,
          color: Color(0xFF8B6A82),
        ),
        onTap: action,
      ),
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
          Container(
  padding: const EdgeInsets.all(22),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: [
        Color(0xFFFFD5DF),
        Color(0xFFFFE6B5),
        Color(0xFFD9F7EF),
      ],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ),
    borderRadius: BorderRadius.circular(28),
  ),
  child: const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'مبلاژ',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: Color(0xFF50364D),
        ),
      ),
      SizedBox(height: 12),
      Text(
        'به مبلمانت زندگی تازه بده',
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 10),
      Text(
        'فروشگاه، آموزش و سفارش تخصصی کاور مبلمان',
        style: TextStyle(fontSize: 15),
      ),
    ],
  ),
),
const SizedBox(height: 24),     

        item(
          Icons.storefront_rounded,
          'فروشگاه مبلاژ',
          'خرید پارچه، سلفون و کاور مبلمان',
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MoblajShop( ),
            ),
          ),
        ),
        const Text(
          'مرجع تخصصی آموزش و سفارش کاور مبلمان',
        ),
        const SizedBox(height: 24),
        item(
          Icons.texture,
          'ویترین پارچه همکاران',
          'انتخاب طرح، رنگ و ثبت سفارش پارچه',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoblajFabricShowcase())),
        ),
        item(
          Icons.handshake_rounded,
          'دعوت به همکاری و نمایندگی',
          'جذب کاوردوز ماهر و نماینده در سراسر ایران',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoblajCooperationPage())),
        ),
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

  Widget measurementGuide() {
    return Card(
      color: const Color(0xFFFFF0F6),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFD5E4),
          child: Icon(Icons.straighten_rounded, color: Color(0xFFE52E75)),
        ),
        title: const Text('روش اندازه‌گیری با رسم شکل',
            style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('راهنمای تصویری مرحله‌به‌مرحله + ثبت اندازه‌ها'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Text('اندازه‌ها را با متر خیاطی، به سانتی‌متر و بدون کشیدن پارچه ثبت کنید.',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          _measurementStep(
            '۱. نمای روبه‌رو؛ عرض و ارتفاع کل',
            'عرض کل مبل را از بیرونی‌ترین لبه دسته چپ تا بیرونی‌ترین لبه دسته راست بگیرید. ارتفاع کل از زمین تا بلندترین نقطه پشتی اندازه‌گیری شود.',
            Icons.weekend_rounded,
            ['A ـ عرض کل مبل', 'B ـ ارتفاع کل از زمین'],
          ),
          _measurementStep(
            '۲. نمای جانبی؛ عمق مبل',
            'از جلوی نشیمن تا عقب‌ترین قسمت پشتی، در امتداد افقی اندازه بگیرید. کوسن‌های جداشدنی را در وضعیت معمول استفاده قرار دهید.',
            Icons.chair_alt_rounded,
            ['C ـ عمق کل مبل', 'D ـ ارتفاع دسته از زمین'],
          ),
          _measurementStep(
            '۳. نشیمن و دسته‌ها',
            'عرض و عمق سطح نشیمن، ارتفاع نشیمن از زمین و پهنای هر دسته را جداگانه ثبت کنید. اگر دو سمت یکسان نیستند، چپ و راست را جدا بنویسید.',
            Icons.table_restaurant_rounded,
            ['E ـ عرض نشیمن', 'F ـ عمق نشیمن', 'G ـ ارتفاع نشیمن', 'H ـ پهنای دسته'],
          ),
          _measurementStep(
            '۴. پشتی و جزئیات',
            'ارتفاع پشتی از روی نشیمن تا بالاترین نقطه، عرض هر بخش، تعداد کوسن‌ها و هر قسمت خاص مثل لمسه، تاج یا گوشه‌های ال‌شکل را یادداشت کنید.',
            Icons.view_agenda_rounded,
            ['I ـ ارتفاع پشتی از نشیمن', 'J ـ عرض بخش‌های پشتی'],
          ),
          const Divider(height: 26),
          const Align(
            alignment: Alignment.centerRight,
            child: Text('ثبت اندازه‌های این سفارش',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          for (final name in [
            'عرض کل مبل (سانتی‌متر)',
            'ارتفاع کل مبل (سانتی‌متر)',
            'عمق کل مبل (سانتی‌متر)',
            'عرض نشیمن (سانتی‌متر)',
            'عمق نشیمن (سانتی‌متر)',
            'ارتفاع نشیمن (سانتی‌متر)',
            'عرض دسته (سانتی‌متر)',
            'ارتفاع پشتی از نشیمن (سانتی‌متر)',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: TextField(
                controller: controller(name),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: name,
                  prefixIcon: const Icon(Icons.straighten_rounded),
                  isDense: true,
                ),
              ),
            ),
          FilledButton.icon(
            onPressed: () async {
              final names = [
                'عرض کل مبل (سانتی‌متر)',
                'ارتفاع کل مبل (سانتی‌متر)',
                'عمق کل مبل (سانتی‌متر)',
                'عرض نشیمن (سانتی‌متر)',
                'عمق نشیمن (سانتی‌متر)',
                'ارتفاع نشیمن (سانتی‌متر)',
                'عرض دسته (سانتی‌متر)',
                'ارتفاع پشتی از نشیمن (سانتی‌متر)',
              ];
              final data = <String, String>{};
              for (final name in names) {
                final value = controller(name).text.trim();
                if (value.isNotEmpty) data[name] = value;
              }
              if (data.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ابتدا حداقل یک اندازه را وارد کنید.')),
                );
                return;
              }
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('moblaj_order_measurements', jsonEncode(data));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('اندازه‌های سفارش ذخیره شد.')),
              );
            },
            icon: const Icon(Icons.save_rounded),
            label: const Text('ذخیره اندازه‌های سفارش'),
          ),
          const SizedBox(height: 8),
          const Text('نکته: برای مبل ال، سلطنتی یا مدل‌های خاص، از هر قسمت یک عکس جداگانه بگیرید و اندازه‌های چپ و راست را در توضیحات سفارش مشخص کنید.',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _measurementStep(String title, String explanation, IconData icon, List<String> labels) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFC2D7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFE52E75)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            width: double.infinity,
            child: CustomPaint(painter: _SofaMeasurePainter()),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: labels.map((label) => Chip(
              visualDensity: VisualDensity.compact,
              label: Text(label, style: const TextStyle(fontSize: 11)),
              backgroundColor: const Color(0xFFE4F8F3),
            )).toList(),
          ),
          const SizedBox(height: 6),
          Text(explanation, style: const TextStyle(fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }

  Widget orderPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('ثبت سفارش کاور'),
        measurementGuide(),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: sofa,
          decoration: const InputDecoration(labelText: 'نوع مبل'),
          items: ['مبل راحتی', 'مبل سلطنتی', 'مبل ال', 'سایر']
              .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) { if (v != null) setState(() => sofa = v); },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: cover,
          decoration: const InputDecoration(labelText: 'نوع کاور'),
          items: ['پارچه‌ای', 'سلفونی']
              .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) { if (v != null) setState(() => cover = v); },
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => fabric = v,
          decoration: const InputDecoration(labelText: 'جنس یا طرح پارچه'),
        ),
        const SizedBox(height: 16),
        input('متراژ پارچه (متر)'),
        input('قیمت هر متر (تومان)'),
        input('هزینه دوخت (تومان)'),
        input('سایر هزینه‌ها (تومان)'),
        FilledButton(
          onPressed: () async {
            final keys = ['متراژ پارچه (متر)', 'قیمت هر متر (تومان)', 'هزینه دوخت (تومان)', 'سایر هزینه‌ها (تومان)'];
            final values = keys.map((k) => double.tryParse(controller(k).text)).toList();
            if (values.any((v) => v == null || v < 0)) {
              setState(() => message = 'لطفاً اعداد معتبر وارد کنید.');
              return;
            }
            final total = values[0]! * values[1]! + values[2]! + values[3]!;
            await _saveOrder({
              'sofa': sofa, 'cover': cover, 'fabric': fabric,
              'meters': values[0], 'meterPrice': values[1],
              'sewing': values[2], 'other': values[3],
              'total': total.round(),
              'createdAt': DateTime.now().toIso8601String(),
            });
            setState(() => message = 'قیمت تمام‌شده: ${total.round()} تومان\\nسفارش در گوشی ذخیره شد.');
          },
          child: const Text('محاسبه هزینه'),
        ),
        const SizedBox(height: 16),
        Text(message, style: Theme.of(context).textTheme.titleLarge),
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
          onPressed: () async {
            await _saveMeasurements();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ابعاد با موفقیت در گوشی ذخیره شد.')),
            );
          },
          child: const Text('ذخیره ابعاد'),
        ),
        const SizedBox(height: 12),
        if (savedMeasurements.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('آخرین ابعاد ذخیره‌شده',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (final entry in savedMeasurements.entries)
                    Text('${entry.key}: ${entry.value} سانتی‌متر'),
                ],
              ),
            ),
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
          '${savedOrders.length} سفارش ذخیره‌شده روی این گوشی',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('سوابق سفارش')),
              body: savedOrders.isEmpty
                  ? const Center(child: Text('هنوز سفارشی ذخیره نشده است.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: savedOrders.length,
                      itemBuilder: (context, index) {
                        final order = savedOrders[index];
                        return Card(
                          child: ListTile(
                            title: Text('${order['sofa']} - ${order['cover']}'),
                            subtitle: Text('پارچه: ${order['fabric']}\\n'
                                'متراژ: ${order['meters']} متر'),
                            isThreeLine: true,
                            trailing: Text('${order['total']} تومان',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
            )),
          ),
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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6F61),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.weekend_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 9),
            const Text('مبلاژ'),
          ],
        ),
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
class _SofaMeasurePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sofa = Paint()
      ..color = const Color(0xFF20AFA4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accent = Paint()
      ..color = const Color(0xFFFF4F91)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final left = size.width * 0.16;
    final right = size.width * 0.84;
    final top = size.height * 0.18;
    final seat = size.height * 0.62;
    final bottom = size.height * 0.83;
    final path = Path()
      ..moveTo(left + 12, seat)
      ..lineTo(left + 12, top + 16)
      ..quadraticBezierTo(left + 12, top, left + 28, top)
      ..lineTo(right - 28, top)
      ..quadraticBezierTo(right - 12, top, right - 12, top + 16)
      ..lineTo(right - 12, seat)
      ..lineTo(right, seat + 8)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, seat + 8)
      ..close();
    canvas.drawPath(path, sofa);
    canvas.drawLine(Offset(left + 20, seat), Offset(right - 20, seat), sofa);
    canvas.drawLine(Offset(size.width * .5, top + 5), Offset(size.width * .5, seat - 4), sofa);
    canvas.drawLine(Offset(left + 4, bottom + 8), Offset(right - 4, bottom + 8), accent);
    canvas.drawLine(Offset(left + 4, bottom + 3), Offset(left + 4, bottom + 13), accent);
    canvas.drawLine(Offset(right - 4, bottom + 3), Offset(right - 4, bottom + 13), accent);
    canvas.drawLine(Offset(right + 12, top), Offset(right + 12, bottom), accent);
    canvas.drawLine(Offset(right + 7, top), Offset(right + 17, top), accent);
    canvas.drawLine(Offset(right + 7, bottom), Offset(right + 17, bottom), accent);
    final textStyle = const TextStyle(color: Color(0xFFE52E75), fontSize: 10, fontWeight: FontWeight.bold);
    for (final item in [
      ['A: عرض', Offset(size.width * .43, bottom + 10)],
      ['B: ارتفاع', Offset(right + 14, size.height * .42)],
    ]) {
      final tp = TextPainter(text: TextSpan(text: item[0] as String, style: textStyle), textDirection: TextDirection.rtl)..layout();
      tp.paint(canvas, item[1] as Offset);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MoblajShop extends StatefulWidget {
  const MoblajShop({super.key});
  @override
  State<MoblajShop> createState() => _MoblajShopState();
}

class _MoblajShopState extends State<MoblajShop> {
  final List<Map<String, dynamic>> products = [
    {'name':'پارچه کشی چهارطرف‌کش','type':'پارچه‌ای','color':0xFF19B7A5,'icon':Icons.texture_rounded,'tag':'پرفروش','image':'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?w=1000'},
    {'name':'پارچه بافت برجسته','type':'پارچه‌ای','color':0xFFFF9F43,'icon':Icons.grid_4x4_rounded,'tag':'خاص و لوکس','image':'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?w=1000'},
    {'name':'سلفون شفاف کاور','type':'سلفونی','color':0xFF55A8F5,'icon':Icons.layers_rounded,'tag':'شفاف و محافظ','image':'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=1000'},
    {'name':'کاور آماده مبلمان','type':'کاور آماده','color':0xFFFF5792,'icon':Icons.weekend_rounded,'tag':'آماده سفارش','image':'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=1000'},
  ];
  final Map<int, int> cart = {};
  final TextEditingController searchController = TextEditingController();
  String selected = 'همه';
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final visible = List<int>.generate(products.length, (i) => i)
        .where((i) => (selected == 'همه' || selected == products[i]['type']) &&
            (normalizedQuery.isEmpty ||
                (products[i]['name'] as String).toLowerCase().contains(normalizedQuery) ||
                (products[i]['tag'] as String).toLowerCase().contains(normalizedQuery)))
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8FC),
        foregroundColor: const Color(0xFF35243C),
        elevation: 0,
        title: const Text('ویترین مبلاژ', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: IconButton(
              tooltip: 'سبد انتخاب',
              onPressed: () => showCart(context),
              icon: Badge(
                isLabelVisible: cart.isNotEmpty,
                label: Text('${cart.values.fold<int>(0, (a,b) => a+b)}'),
                child: const Icon(Icons.shopping_bag_outlined, size: 27),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                colors: [Color(0xFF713B86), Color(0xFFE84F91), Color(0xFFFFA94D)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              boxShadow: const [BoxShadow(color: Color(0x33713B86), blurRadius: 22, offset: Offset(0, 10))],
            ),
            child: Stack(
              children: [
                Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(30),
                  child: Image.network('https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=1400',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.expand()))),
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft,
                    colors: [Color(0xDD713B86), Color(0xA8E84F91), Color(0x22FFAA4D)])))),
                Positioned(right: -28, top: -32, child: _ShopGlow(size: 150, color: Color(0x55FFFFFF))),
                Positioned(left: -34, bottom: -55, child: _ShopGlow(size: 170, color: Color(0x44FFE16A))),
                Positioned(left: 10, bottom: 2, child: Icon(Icons.weekend_rounded, size: 150, color: Colors.white.withOpacity(.17))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(.2), borderRadius: BorderRadius.circular(30)),
                        child: const Text('THE MOBLAJ COLLECTION  •  2027', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5)),
                      ),
                      const Spacer(),
                      const Text('دنیای بی‌انتهای\nپارچه و کاور', textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white, fontSize: 29, height: 1.25, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      const Text('انتخابی خاص برای جان تازه دادن به مبلمان شما', textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 14),
                      Row(children: [
                        const Icon(Icons.auto_awesome, color: Color(0xFFFFE58A), size: 18),
                        const SizedBox(width: 6),
                        const Text('کیفیت • زیبایی • انتخاب هوشمند', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7F0),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFC5DA)),
            ),
            child: const Row(children: [
              Icon(Icons.auto_awesome_rounded, color: Color(0xFFE64D8A), size: 28),
              SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('از ایده تا انتخاب نهایی', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF713B86))),
                SizedBox(height: 4),
                Text('رنگ‌ها را مقایسه کنید، بافت دلخواه را پیدا کنید و بعد به سراغ سفارش بروید.',
                  style: TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF6F5368))),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: searchController,
            textDirection: TextDirection.rtl,
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              hintText: 'جستجو در پارچه و کاور...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'پاک کردن جستجو',
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFF0E4EC)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFF0E4EC)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: Text('کالکشن محصولات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF35243C)))),
            Text('${visible.length} محصول', style: const TextStyle(color: Color(0xFF8D7890), fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final type in ['همه','پارچه‌ای','سلفونی','کاور آماده'])
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: selected == type,
                    selectedColor: const Color(0xFFFFD7E7),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: selected == type ? const Color(0xFFFF76A8) : const Color(0xFFF0E4EC)),
                    labelStyle: TextStyle(fontWeight: FontWeight.bold, color: selected == type ? const Color(0xFFB52E68) : const Color(0xFF66576A)),
                    onSelected: (_) => setState(() => selected = type),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF0E4EC)),
              ),
              child: const Column(children: [
                Icon(Icons.search_off_rounded, size: 34, color: Color(0xFF9B8797)),
                SizedBox(height: 8),
                Text('محصولی با این عبارت پیدا نشد.',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('عبارت دیگری جستجو کنید یا فیلتر دسته‌بندی را تغییر دهید.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Color(0xFF8D7890))),
              ]),
            ),
          for (final index in visible)
            _shopProductCard(index),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE7FAF5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBDEDE2)),
            ),
            child: const Row(children: [
              Icon(Icons.support_agent_rounded, color: Color(0xFF159D8E), size: 30),
              SizedBox(width: 12),
              Expanded(child: Text('برای انتخاب جنس و نوع مناسب کاور، از راهنمایی تخصصی مبلاژ استفاده کنید.',
                style: TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.w600, color: Color(0xFF285D58)))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _shopProductCard(int index) {
    final product = products[index];
    final color = Color(product['color'] as int);
    final count = cart[index] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6EE)),
        boxShadow: const [BoxShadow(color: Color(0x0D512D4B), blurRadius: 15, offset: Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 142,
            width: double.infinity,
            child: Stack(children: [
              Positioned.fill(child: Image.network(
                product['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withOpacity(.92), color.withOpacity(.55)], begin: Alignment.topRight, end: Alignment.bottomLeft)),
                  child: Center(child: Icon(product['icon'] as IconData, size: 90, color: Colors.white.withOpacity(.65)))),
              )),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(.06), Colors.black.withOpacity(.30)])))),
              Positioned(right: 12, bottom: 12, child: Text('MOBLAJ • انتخاب رنگ و بافت',
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black.withOpacity(.45), blurRadius: 5)]))),
              Positioned(right: 12, top: 12, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Text(product['tag'] as String, style: TextStyle(color: color.withOpacity(.95), fontSize: 10, fontWeight: FontWeight.w900)),
              )),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product['name'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF35243C))),
              const SizedBox(height: 5),
              const Text('جزئیات و قیمت پس از انتخاب و استعلام', style: TextStyle(fontSize: 11, color: Color(0xFF8D7C8D))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(count > 0 ? '$count مورد در سبد' : 'قیمت: استعلامی',
                  style: TextStyle(fontWeight: FontWeight.bold, color: count > 0 ? color : const Color(0xFF6F6171), fontSize: 12))),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9)),
                  onPressed: () => setState(() => cart[index] = count + 1),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('انتخاب'),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  void showCart(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => StatefulBuilder(builder: (context, updateSheet) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 42, height: 5, decoration: BoxDecoration(color: const Color(0xFFE7DCE5), borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 16),
            const Text('سبد انتخاب مبلاژ', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            if (cart.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('هنوز محصولی انتخاب نشده است.')),
            for (final entry in cart.entries.toList())
              ListTile(
                leading: CircleAvatar(backgroundColor: Color(products[entry.key]['color'] as int).withOpacity(.15),
                  child: Icon(products[entry.key]['icon'] as IconData, color: Color(products[entry.key]['color'] as int))),
                title: Text(products[entry.key]['name'] as String),
                subtitle: Text('${entry.value} مورد'),
                trailing: IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () {
                  setState(() { if (entry.value <= 1) { cart.remove(entry.key); } else { cart[entry.key] = entry.value - 1; } });
                  updateSheet(() {});
                }),
              ),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: cart.isEmpty ? null : () {
                Navigator.pop(context);
                ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('انتخاب‌ها ثبت موقت شدند؛ ثبت نهایی پس از تکمیل اطلاعات سفارش انجام می‌شود.')));
              },
              icon: const Icon(Icons.receipt_long_rounded), label: const Text('ادامه ثبت سفارش'),
            )),
          ]),
        );
      }),
    );
  }
}

class _ShopGlow extends StatelessWidget {
  final double size;
  final Color color;
  const _ShopGlow({required this.size, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _FabricTexturePainter extends CustomPainter {
  final Color color;
  const _FabricTexturePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.white.withOpacity(.10);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)), fill);
    final thread = Paint()..color = Colors.white.withOpacity(.48)..strokeWidth = 1.2;
    for (double x = -size.height; x < size.width + size.height; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), thread);
      canvas.drawLine(Offset(x + size.height, 0), Offset(x, size.height), thread);
    }
    final seam = Paint()..color = Colors.white.withOpacity(.8)..style = PaintingStyle.stroke..strokeWidth = 2;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(8, 8, size.width - 16, size.height - 16), const Radius.circular(12)), seam);
  }
  @override
  bool shouldRepaint(covariant _FabricTexturePainter oldDelegate) => oldDelegate.color != color;
}

class MoblajFabricShowcase extends StatefulWidget {
  const MoblajFabricShowcase({super.key});
  @override
  State<MoblajFabricShowcase> createState() => _MoblajFabricShowcaseState();
}

class _MoblajFabricShowcaseState extends State<MoblajFabricShowcase> {
  final fabrics = <Map<String, dynamic>>[
    {'name':'پارچه کشی چهارطرف‌کش','code':'MB-001','colors':['طوسی','کرم','نسکافه‌ای','ذغالی'],'patterns':['ساده','بافت ریز','بافت برجسته'],'color':const Color(0xFF8B929A)},
    {'name':'پارچه کشی بافت‌دار','code':'MB-002','colors':['استخوانی','کرم','زرشکی','سرمه‌ای'],'patterns':['بافت ریز','بافت درشت'],'color':const Color(0xFFB99B83)},
    {'name':'پارچه کشی مخملی','code':'MB-003','colors':['سبز یشمی','آبی','طوسی','زرشکی'],'patterns':['ساده','مخملی'],'color':const Color(0xFF547B70)},
  ];
  final cart = <int,int>{};
  String chosenColor='طوسی', chosenPattern='ساده', status='';
  final meters=TextEditingController(text:'1'), customer=TextEditingController(),
    phone=TextEditingController(), receiver=TextEditingController(), city=TextEditingController(),
    address=TextEditingController(), postal=TextEditingController(), note=TextEditingController();

  @override
  void dispose() {
    for(final x in [meters,customer,phone,receiver,city,address,postal,note]) { x.dispose(); }
    super.dispose();
  }

  Widget field(TextEditingController c,String label,{TextInputType type=TextInputType.text,int lines=1}) =>
    Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:c,keyboardType:type,maxLines:lines,
      decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));

  Future<void> submitOrder() async {
    final qty=double.tryParse(meters.text.trim());
    if(cart.isEmpty || qty==null || qty<=0 || customer.text.trim().isEmpty ||
      phone.text.trim().isEmpty || city.text.trim().isEmpty || address.text.trim().isEmpty) {
      setState(()=>status='پارچه، متراژ، نام، تلفن، شهر و آدرس را کامل کنید.'); return;
    }
    final prefs=await SharedPreferences.getInstance();
    List<dynamic> orders=[];
    final raw=prefs.getString('moblaj_fabric_requests');
    if(raw!=null) { try { orders=jsonDecode(raw) as List<dynamic>; } catch (_) {} }
    final invoice='MB-'+DateTime.now().millisecondsSinceEpoch.toString();
    final items=cart.entries.map((e)=>{'fabric':fabrics[e.key]['name'],'code':fabrics[e.key]['code'],
      'count':e.value,'color':chosenColor,'pattern':chosenPattern}).toList();
    orders.insert(0,{'invoice':invoice,'customer':customer.text.trim(),'phone':phone.text.trim(),
      'receiver':receiver.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
      'postal':postal.text.trim(),'meters':qty,'items':items,'note':note.text.trim(),
      'date':DateTime.now().toIso8601String(),'status':'در انتظار تأیید قیمت و موجودی'});
    await prefs.setString('moblaj_fabric_requests',jsonEncode(orders));
    if(!mounted)return;
    setState(()=>status='درخواست با شماره '+invoice+' روی همین گوشی ذخیره شد.');
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('پیش‌فاکتور درخواست خرید'),
      content:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
        Text('شماره: '+invoice),const Divider(),Text('خریدار: '+customer.text),Text('تلفن: '+phone.text),
        Text('تحویل‌گیرنده: '+receiver.text),Text('نشانی: '+city.text+'، '+address.text),
        Text('کدپستی: '+postal.text),Text('متراژ: '+qty.toString()+' متر'),
        const SizedBox(height:8),const Text('مبلغ نهایی پس از تأیید قیمت روز و موجودی اعلام می‌شود.'),
        const Text('این پیش‌فاکتور رسید پرداخت یا تأیید ارسال نیست.')
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('بستن'))]));
    setState(()=>cart.clear());
  }

  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('ویترین پارچه همکاران')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(
        borderRadius:BorderRadius.circular(22),
        gradient:const LinearGradient(colors:[Color(0xFFFFE1E8),Color(0xFFDDF7EF)])),
        child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('بازار پارچه مبلاژ',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
          Text('نمونه‌ها را انتخاب کنید و درخواست خرید همکاران را ثبت کنید.') ])),
      const SizedBox(height:16),
      const Text('نمونه پارچه‌ها',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
      for(int i=0;i<fabrics.length;i++) Card(margin:const EdgeInsets.only(top:10),child:Padding(
        padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Container(height:100,width:double.infinity,decoration:BoxDecoration(
            color:fabrics[i]['color'] as Color,borderRadius:BorderRadius.circular(13)),
            child:Center(child:Text(fabrics[i]['code'] as String,
              style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:20)))),
          const SizedBox(height:8),Text(fabrics[i]['name'] as String,
            style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
          const Text('قیمت و موجودی: استعلامی'),
          Wrap(spacing:5,children:[for(final x in fabrics[i]['colors'] as List<String>)
            ChoiceChip(label:Text(x),selected:chosenColor==x,onSelected:(_)=>setState(()=>chosenColor=x))]),
          Wrap(spacing:5,children:[for(final x in fabrics[i]['patterns'] as List<String>)
            ChoiceChip(label:Text(x),selected:chosenPattern==x,onSelected:(_)=>setState(()=>chosenPattern=x))]),
          Align(alignment:Alignment.centerLeft,child:FilledButton.icon(
            onPressed:()=>setState(()=>cart[i]=(cart[i]??0)+1),
            icon:const Icon(Icons.add_shopping_cart),label:const Text('انتخاب پارچه')))
        ]))),
      const Divider(height:30),
      Text('سبد انتخاب: '+cart.values.fold<int>(0,(a,b)=>a+b).toString()+' مورد',
        style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
      for(final e in cart.entries) ListTile(title:Text(fabrics[e.key]['name'] as String),
        subtitle:Text('تعداد انتخاب: '+e.value.toString()),
        trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>cart.remove(e.key)))),
      const SizedBox(height:12),const Text('اطلاعات خریدار و ارسال',
        style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
      field(meters,'متراژ موردنیاز (متر)',type:TextInputType.number),
      field(customer,'نام و نام خانوادگی'),field(phone,'شماره تماس',type:TextInputType.phone),
      field(receiver,'نام تحویل‌گیرنده'),field(city,'استان و شهر'),
      field(address,'آدرس کامل پستی',lines:3),field(postal,'کدپستی',type:TextInputType.number),
      field(note,'توضیحات سفارش (اختیاری)',lines:2),
      FilledButton.icon(onPressed:submitOrder,icon:const Icon(Icons.receipt_long),
        label:const Text('ثبت درخواست و صدور پیش‌فاکتور')),
      if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status)),
      const SizedBox(height:8),const Text('نمونه‌های این نسخه نمایشی هستند؛ مدیریت آنلاین موجودی، قیمت، تصاویر واقعی، پرداخت و ارسال هنوز متصل نشده است.',
        style:TextStyle(fontSize:12,color:Colors.black54))
    ]));
}


class MoblajCooperationPage extends StatefulWidget {
  const MoblajCooperationPage({super.key});

  @override
  State<MoblajCooperationPage> createState() => _MoblajCooperationPageState();
}

class _MoblajCooperationPageState extends State<MoblajCooperationPage> {
  String role = 'کاوردوز ماهر';
  final name = TextEditingController();
  final phone = TextEditingController();
  final province = TextEditingController();
  final city = TextEditingController();
  final experience = TextEditingController();
  final skills = TextEditingController();
  final address = TextEditingController();
  final portfolio = TextEditingController();
  String status = '';

  @override
  void dispose() {
    for (final c in [name, phone, province, city, experience, skills, address, portfolio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty ||
        province.text.trim().isEmpty || city.text.trim().isEmpty) {
      setState(() => status = 'لطفاً نام، شماره تماس، استان و شهر را تکمیل کنید.');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('moblaj_cooperation_requests');
    List<dynamic> requests = [];
    if (raw != null) {
      try { requests = jsonDecode(raw) as List<dynamic>; } catch (_) {}
    }
    requests.insert(0, {
      'role': role, 'name': name.text.trim(), 'phone': phone.text.trim(),
      'province': province.text.trim(), 'city': city.text.trim(),
      'experience': experience.text.trim(), 'skills': skills.text.trim(),
      'address': address.text.trim(), 'portfolio': portfolio.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    await prefs.setString('moblaj_cooperation_requests', jsonEncode(requests));
    if (!mounted) return;
    setState(() => status = 'درخواست روی همین دستگاه ذخیره شد. برای ارسال به مدیریت، اتصال سامانه آنلاین هنوز لازم است.');
  }

  Widget field(TextEditingController c, String label, {int lines = 1, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c, maxLines: lines, keyboardType: type,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دعوت به همکاری مبلاژ')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE1E8), Color(0xFFDDF7EF)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('همراه مبلاژ، در شهر خودت بدرخش!', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('از کاوردوزهای حرفه‌ای تا فعالان توانمند حوزه مبلمان دعوت می‌کنیم برای همکاری و توسعه شبکه مبلاژ در سراسر ایران درخواست خود را ثبت کنند.'),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('نوع همکاری موردنظر', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: role,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'کاوردوز ماهر', child: Text('کاوردوز ماهر')),
            DropdownMenuItem(value: 'نمایندگی مبلاژ', child: Text('درخواست نمایندگی شهر')),
            DropdownMenuItem(value: 'همکار فروش پارچه و ملزومات', child: Text('همکار فروش پارچه و ملزومات')),
            DropdownMenuItem(value: 'مربی و مدرس کاوردوزی', child: Text('مربی و مدرس کاوردوزی')),
          ],
          onChanged: (v) { if (v != null) setState(() => role = v); },
        ),
        const SizedBox(height: 16),
        field(name, 'نام و نام خانوادگی'),
        field(phone, 'شماره تماس', type: TextInputType.phone),
        field(province, 'استان'),
        field(city, 'شهر'),
        field(experience, 'سابقه فعالیت (سال)', type: TextInputType.number),
        field(skills, 'مهارت‌ها و نوع خدمات قابل ارائه', lines: 3),
        field(address, 'آدرس محل کار یا کارگاه (اختیاری)', lines: 2),
        field(portfolio, 'لینک یا توضیح نمونه‌کارها (اختیاری)', lines: 2),
        FilledButton.icon(onPressed: submit, icon: const Icon(Icons.send_rounded), label: const Text('ثبت درخواست همکاری')),
        if (status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(status)),
        const SizedBox(height: 8),
        const Text('توجه: در این نسخه، درخواست فقط روی همین گوشی ذخیره می‌شود و هنوز برای مدیریت ارسال نمی‌گردد. اتصال امن و آنلاین برای دریافت درخواست‌های همه شهرها در مرحله زیرساخت انجام می‌شود.', style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    );
  }
}
