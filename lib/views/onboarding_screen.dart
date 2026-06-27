import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Selamat Datang di',
      'titleHighlight': 'Saku+',
      'description':
          'Aplikasi manajemen keuangan yang dirancang khusus untuk mahasiswa Indonesia.',
      'icon': Icons.wallet_rounded,
      'iconColor': Color(0xFF4CAF50),
      'bgColor': Color(0xFFE8F5E9),
      'illustration': [
        _IllustrationItem(Icons.wallet_rounded, const Color(0xFF4CAF50), 80),
        _IllustrationItem(Icons.attach_money_rounded, const Color(0xFF81C784), 40),
        _IllustrationItem(Icons.trending_up_rounded, const Color(0xFF388E3C), 36),
      ],
    },
    {
      'title': 'Catat & Pantau',
      'titleHighlight': 'Keuanganmu',
      'description':
          'Lacak pemasukan dan pengeluaranmu dari berbagai sumber — tunai, bank, maupun e-wallet — dalam satu aplikasi.',
      'icon': Icons.bar_chart_rounded,
      'iconColor': Color(0xFF1976D2),
      'bgColor': Color(0xFFE3F2FD),
      'illustration': [
        _IllustrationItem(Icons.bar_chart_rounded, const Color(0xFF1976D2), 80),
        _IllustrationItem(Icons.account_balance_wallet_rounded, const Color(0xFF42A5F5), 40),
        _IllustrationItem(Icons.receipt_long_rounded, const Color(0xFF1565C0), 36),
      ],
    },
    {
      'title': 'Belajar & Capai',
      'titleHighlight': 'Targetmu',
      'description':
          'Tetapkan target tabungan dan tingkatkan literasi keuanganmu melalui konten edukasi yang tersedia.',
      'icon': Icons.emoji_events_rounded,
      'iconColor': Color(0xFFF57F17),
      'bgColor': Color(0xFFFFFDE7),
      'illustration': [
        _IllustrationItem(Icons.emoji_events_rounded, const Color(0xFFF9A825), 80),
        _IllustrationItem(Icons.savings_rounded, const Color(0xFFFFCA28), 40),
        _IllustrationItem(Icons.menu_book_rounded, const Color(0xFFF57F17), 36),
      ],
    },
  ];

  void _onNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    await Provider.of<AuthViewModel>(context, listen: false).setOnboardingSeen();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: _currentPage < _slides.length - 1
                  ? TextButton(
                      onPressed: _finishOnboarding,
                      child: const Text(
                        'Lewati',
                        style: TextStyle(
                          color: Color(0xFF9E9E9E),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : const SizedBox(height: 40),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return _buildSlide(slide);
                },
              ),
            ),

            // Dot indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _onNext,
                  child: Text(
                    _currentPage == _slides.length - 1
                        ? 'Ayo Mulai!'
                        : 'Selanjutnya',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> slide) {
    final illustrations = slide['illustration'] as List<_IllustrationItem>;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Illustration area
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: slide['bgColor'] as Color,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background circle
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: (slide['iconColor'] as Color).withValues(
                        alpha: 0.1,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Main icon
                  Icon(
                    illustrations[0].icon,
                    size: illustrations[0].size.toDouble(),
                    color: illustrations[0].color,
                  ),
                  // Floating icon top right
                  Positioned(
                    top: 40,
                    right: 50,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        illustrations[1].icon,
                        size: illustrations[1].size.toDouble(),
                        color: illustrations[1].color,
                      ),
                    ),
                  ),
                  // Floating icon bottom left
                  Positioned(
                    bottom: 40,
                    left: 50,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        illustrations[2].icon,
                        size: illustrations[2].size.toDouble(),
                        color: illustrations[2].color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 36),

          // Title
          Expanded(
            flex: 3,
            child: Column(
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${slide['title']} ',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      TextSpan(
                        text: slide['titleHighlight'] as String,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  slide['description'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF9E9E9E),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationItem {
  final IconData icon;
  final Color color;
  final int size;
  const _IllustrationItem(this.icon, this.color, this.size);
}