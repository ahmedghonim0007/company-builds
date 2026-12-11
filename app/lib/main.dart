import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SabhaApp());
}

class SabhaApp extends StatelessWidget {
  const SabhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سبحة',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1B14),
        primaryColor: const Color(0xFF1DB954),
        fontFamily: 'Cairo',
        colorScheme: const ColorScheme.dark(
          background: Color(0xFF0F1B14),
          surface: Color(0xFF0F1B14),
          primary: Color(0xFF1DB954),
          secondary: Color(0xFF9AA5A0),
          onBackground: Color(0xFFF2F2F2),
          onSurface: Color(0xFFF2F2F2),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: Uri.base.queryParameters['screen'] == 'settings'
          ? SettingsScreen(
              vibrationEnabled: true,
              target: 33,
              onVibrationChanged: (_) {},
              onTargetChanged: (_) {},
              onResetAll: () {},
            )
          : const SabhaHomeScreen(),
    );
  }
}

class SabhaHomeScreen extends StatefulWidget {
  const SabhaHomeScreen({super.key});

  @override
  State<SabhaHomeScreen> createState() => _SabhaHomeScreenState();
}

class _SabhaHomeScreenState extends State<SabhaHomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<String> _dhikrs = ['سبحان الله', 'الحمد لله', 'الله أكبر'];
  
  final Map<String, int> _counts = {
    'سبحان الله': 0,
    'الحمد لله': 0,
    'الله أكبر': 0,
  };

  int _target = 33;
  bool _vibrationEnabled = true;
  bool _isLoading = true;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(_animController);
    _loadPrefs();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    
    String todayStr = DateTime.now().toIso8601String().substring(0, 10);
    String? lastDate = prefs.getString('last_date');

    if (lastDate != todayStr) {
      await prefs.setString('last_date', todayStr);
      await prefs.setInt('count_سبحان_الله', 0);
      await prefs.setInt('count_الحمد_لله', 0);
      await prefs.setInt('count_الله_أكبر', 0);
    }

    setState(() {
      _counts['سبحان الله'] = prefs.getInt('count_سبحان_الله') ?? 0;
      _counts['الحمد لله'] = prefs.getInt('count_الحمد_لله') ?? 0;
      _counts['الله أكبر'] = prefs.getInt('count_الله_أكبر') ?? 0;
      _target = prefs.getInt('target') ?? 33;
      _vibrationEnabled = prefs.getBool('vibration') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveCount(String dhikr, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('count_$dhikr', value);
  }

  Future<void> _saveTarget(int target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('target', target);
  }

  Future<void> _saveVibration(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration', value);
  }

  void _increment() {
    String currentDhikr = _dhikrs[_currentIndex];
    setState(() {
      _counts[currentDhikr] = (_counts[currentDhikr] ?? 0) + 1;
    });

    _saveCount(currentDhikr, _counts[currentDhikr]!);

    if (_vibrationEnabled) {
      HapticFeedback.lightImpact();
    }

    _animController.forward().then((_) => _animController.reverse());

    if (_counts[currentDhikr] == _target) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم الهدف', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF0F1B14))),
          backgroundColor: Color(0xFF1DB954),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _resetCurrent() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F1B14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF9AA5A0), width: 0.5),
        ),
        title: const Text('تصفير الذكر', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFFF2F2F2))),
        content: const Text('هل أنت متأكد من تصفير عداد الذكر الحالي؟', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF9AA5A0))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF9AA5A0))),
          ),
          TextButton(
            onPressed: () {
              String currentDhikr = _dhikrs[_currentIndex];
              setState(() {
                _counts[currentDhikr] = 0;
              });
              _saveCount(currentDhikr, 0);
              Navigator.pop(context);
            },
            child: const Text('تأكيد', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF1DB954))),
          ),
        ],
      ),
    );
  }

  void _resetAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F1B14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF9AA5A0), width: 0.5),
        ),
        title: const Text('تصفير كل الأذكار', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFFF2F2F2))),
        content: const Text('هل أنت متأكد من تصفير جميع عدادات الأذكار؟', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF9AA5A0))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF9AA5A0))),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                for (var key in _counts.keys) {
                  _counts[key] = 0;
                  _saveCount(key, 0);
                }
              });
              Navigator.pop(context);
            },
            child: const Text('تأكيد', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF1DB954))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1DB954)),
        ),
      );
    }

    String currentDhikr = _dhikrs[_currentIndex];
    int currentCount = _counts[currentDhikr] ?? 0;
    bool isTargetReached = currentCount >= _target;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'سبحة',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF2F2F2),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFFF2F2F2)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    vibrationEnabled: _vibrationEnabled,
                    target: _target,
                    onVibrationChanged: (val) {
                      setState(() {
                        _vibrationEnabled = val;
                      });
                      _saveVibration(val);
                    },
                    onTargetChanged: (val) {
                      setState(() {
                        _target = val;
                      });
                      _saveTarget(val);
                    },
                    onResetAll: _resetAll,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_dhikrs.length, (index) {
                  bool isSelected = _currentIndex == index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isSelected ? const Color(0xFF1DB954) : Colors.transparent,
                        side: const BorderSide(color: Color(0xFF1DB954)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        _dhikrs[index],
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: isSelected ? const Color(0xFF0F1B14) : const Color(0xFFF2F2F2),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const Spacer(),
              Text(
                '$currentCount',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: isTargetReached ? const Color(0xFF1DB954) : const Color(0xFFF2F2F2),
                ),
              ),
              Text(
                'من هدف $_target',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  color: Color(0xFF9AA5A0),
                ),
              ),
              const Spacer(),
              Center(
                child: GestureDetector(
                  onTap: _increment,
                  child: AnimatedBuilder(
                    animation: _scaleAnimation,
                    builder: (context, child) {
                      double scale = 1.0 - _animController.value;
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1DB954),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1DB954).withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'سبّح',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F1B14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _resetCurrent,
                child: const Text(
                  'تصفير',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    color: Color(0xFF9AA5A0),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final bool vibrationEnabled;
  final int target;
  final ValueChanged<bool> onVibrationChanged;
  final ValueChanged<int> onTargetChanged;
  final VoidCallback onResetAll;

  const SettingsScreen({
    super.key,
    required this.vibrationEnabled,
    required this.target,
    required this.onVibrationChanged,
    required this.onTargetChanged,
    required this.onResetAll,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'الإعدادات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF2F2F2),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFF2F2F2)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الاهتزاز',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    color: Color(0xFFF2F2F2),
                  ),
                ),
                Switch(
                  value: vibrationEnabled,
                  onChanged: onVibrationChanged,
                  activeColor: const Color(0xFF1DB954),
                ),
              ],
            ),
            const Divider(color: Color(0xFF9AA5A0), height: 32),
            const Text(
              'الهدف اليومي',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                color: Color(0xFFF2F2F2),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(value: 33, label: Text('33', style: TextStyle(fontFamily: 'Cairo'))),
                  ButtonSegment<int>(value: 99, label: Text('99', style: TextStyle(fontFamily: 'Cairo'))),
                  ButtonSegment<int>(value: 100, label: Text('100', style: TextStyle(fontFamily: 'Cairo'))),
                ],
                selected: {target},
                onSelectionChanged: (Set<int> newSelection) {
                  onTargetChanged(newSelection.first);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                    (states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFF1DB954);
                      }
                      return Colors.transparent;
                    },
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith<Color>(
                    (states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFF0F1B14);
                      }
                      return const Color(0xFFF2F2F2);
                    },
                  ),
                ),
              ),
            ),
            const Divider(color: Color(0xFF9AA5A0), height: 32),
            TextButton(
              onPressed: onResetAll,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerRight,
              ),
              child: const Text(
                'تصفير كل الأذكار',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  color: Color(0xFF1DB954),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
