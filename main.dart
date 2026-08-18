import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:ui' as ui;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather Pro',
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      themeMode: ThemeMode.dark,
      home: const WeatherHomeScreen(),
    );
  }
}

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen>
    with TickerProviderStateMixin {
  bool _isDark = true;
  bool _isLoading = true;
  int _currentTab = 0;
  String _condition = 'Sunny';
  bool _showNotifications = false;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();

  late AnimationController _sunController;
  late AnimationController _rainController;
  late AnimationController _cloudController;
  late AnimationController _fadeController;
  late Animation<double> _sunRotation;
  late Animation<double> _fadeAnim;
  late Animation<double> _cloudSlide;

  final List<Map<String, dynamic>> _hourlyData = [
    {'time': 'Now', 'temp': 32, 'rain': 0, 'wind': '8 km/h'},
    {'time': '1 PM', 'temp': 33, 'rain': 0, 'wind': '10 km/h'},
    {'time': '2 PM', 'temp': 32, 'rain': 5, 'wind': '12 km/h'},
    {'time': '3 PM', 'temp': 31, 'rain': 15, 'wind': '15 km/h'},
    {'time': '4 PM', 'temp': 30, 'rain': 10, 'wind': '14 km/h'},
    {'time': '5 PM', 'temp': 29, 'rain': 0, 'wind': '11 km/h'},
    {'time': '6 PM', 'temp': 28, 'rain': 0, 'wind': '9 km/h'},
    {'time': '7 PM', 'temp': 27, 'rain': 0, 'wind': '7 km/h'},
    {'time': '8 PM', 'temp': 26, 'rain': 2, 'wind': '6 km/h'},
  ];

  final List<Map<String, dynamic>> _weeklyData = [
    {'day': 'Today', 'icon': 'sunny', 'high': 35, 'low': 25, 'rain': 0},
    {'day': 'Wed', 'icon': 'cloudy', 'high': 33, 'low': 24, 'rain': 10},
    {'day': 'Thu', 'icon': 'thunder', 'high': 30, 'low': 23, 'rain': 60},
    {'day': 'Fri', 'icon': 'rain', 'high': 28, 'low': 22, 'rain': 85},
    {'day': 'Sat', 'icon': 'partly', 'high': 31, 'low': 23, 'rain': 20},
    {'day': 'Sun', 'icon': 'sunny', 'high': 34, 'low': 26, 'rain': 0},
    {'day': 'Mon', 'icon': 'sunny', 'high': 36, 'low': 27, 'rain': 0},
  ];

  @override
  void initState() {
    super.initState();

    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _sunRotation = Tween<double>(begin: 0, end: 2 * pi).animate(_sunController);
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _cloudSlide = Tween<double>(begin: 0, end: 30).animate(
      CurvedAnimation(parent: _cloudController, curve: Curves.easeInOut),
    );

    _loadApp();
  }

  void _loadApp() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isLoading = false);
      _fadeController.forward();
    }
  }

  @override
  void dispose() {
    _sunController.dispose();
    _rainController.dispose();
    _cloudController.dispose();
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  IconData _getWeatherIcon(String type) {
    switch (type) {
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'cloudy':
        return Icons.cloud_rounded;
      case 'rain':
        return Icons.water_drop_rounded;
      case 'thunder':
        return Icons.thunderstorm_rounded;
      case 'partly':
        return Icons.wb_cloudy_rounded;
      case 'night':
        return Icons.nights_stay_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  String _getWeatherEmoji(String type) {
    switch (type) {
      case 'sunny':
        return '☀️';
      case 'cloudy':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'thunder':
        return '⛈️';
      case 'partly':
        return '⛅';
      case 'night':
        return '🌙';
      default:
        return '☀️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isDark
              ? _condition == 'Rain'
                    ? [
                        const Color(0xFF1a1a2e),
                        const Color(0xFF16213e),
                        const Color(0xFF0f3460),
                      ]
                    : _condition == 'Cloudy'
                    ? [
                        const Color(0xFF2d3436),
                        const Color(0xFF636e72),
                        const Color(0xFFb2bec3),
                      ]
                    : [
                        const Color(0xFF0c1445),
                        const Color(0xFF1a237e),
                        const Color(0xFF283593),
                      ]
              : _condition == 'Rain'
              ? [
                  const Color(0xFF90a4ae),
                  const Color(0xFFb0bec5),
                  const Color(0xFFcfd8dc),
                ]
              : [
                  const Color(0xFF42a5f5),
                  const Color(0xFF64b5f6),
                  const Color(0xFF90caf9),
                ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _isLoading
            ? _buildLoadingScreen()
            : Stack(
                children: [
                  SafeArea(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: IndexedStack(
                        index: _currentTab,
                        children: [
                          _buildHomePage(size),
                          _buildAIPage(size),
                          _buildLocationsPage(),
                          _buildSettingsPage(),
                        ],
                      ),
                    ),
                  ),
                  if (_showSearch) _buildSearchOverlay(),
                  if (_showNotifications) _buildNotificationPanel(),
                  _buildBottomNav(),
                ],
              ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _sunController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _sunRotation.value * 0.5,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Colors.amber, Colors.orange, Colors.transparent],
                      stops: [0.0, 0.5, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        blurRadius: 40,
                        spreadRadius: 15,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 30),
          const Text(
            'Weather Pro',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.white.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage(Size size) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          _buildMainWeatherCard(size),
          const SizedBox(height: 20),
          _buildQuickStatsRow(),
          const SizedBox(height: 20),
          _buildHourlyForecast(),
          const SizedBox(height: 20),
          _buildAIInsights(),
          const SizedBox(height: 20),
          _buildWeeklyForecast(),
          const SizedBox(height: 20),
          _buildSunMoonCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => setState(() => _showSearch = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Colors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Nawabshah, PK',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white60,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              _buildHeaderButton(
                Icons.search_rounded,
                () => setState(() => _showSearch = true),
              ),
              const SizedBox(width: 8),
              _buildHeaderButton(
                Icons.notifications_outlined,
                () => setState(() => _showNotifications = !_showNotifications),
              ),
              const SizedBox(width: 8),
              _buildHeaderButton(
                _isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                () => setState(() => _isDark = !_isDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.15),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildMainWeatherCard(Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(35),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Tuesday, August 8 • 2:30 PM',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.amber.withOpacity(0.2),
                        Colors.orange.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.4),
                        blurRadius: 50,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),
                AnimatedBuilder(
                  animation: _sunController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _sunRotation.value * 0.3,
                      child: const Icon(
                        Icons.wb_sunny_rounded,
                        size: 100,
                        color: Colors.amber,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              '32°',
              style: TextStyle(
                color: Colors.white,
                fontSize: size.width * 0.22,
                fontWeight: FontWeight.bold,
                height: 1,
                letterSpacing: -6,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Text(
                '☀️ Sunny',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTempBadge('H: 35°', Colors.red),
                const SizedBox(width: 20),
                Container(
                  width: 80,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      colors: [Colors.blue, Colors.orange, Colors.red],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                _buildTempBadge('L: 25°', Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTempBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color.withOpacity(0.9),
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    final stats = [
      {
        'icon': Icons.water_drop_rounded,
        'label': 'Humidity',
        'value': '45%',
        'color': Colors.lightBlue,
      },
      {
        'icon': Icons.air_rounded,
        'label': 'Wind',
        'value': '12 km/h',
        'color': Colors.tealAccent,
      },
      {
        'icon': Icons.speed_rounded,
        'label': 'Pressure',
        'value': '1012 hPa',
        'color': Colors.purpleAccent,
      },
      {
        'icon': Icons.visibility_rounded,
        'label': 'Visibility',
        'value': '10 km',
        'color': Colors.orangeAccent,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: stats.map((s) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (s['color'] as Color).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      s['icon'] as IconData,
                      color: s['color'] as Color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s['value'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s['label'] as String,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHourlyForecast() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Hourly Forecast',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '48 Hours →',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _hourlyData.length,
              itemBuilder: (context, index) {
                final h = _hourlyData[index];
                final isNow = index == 0;
                final isRain = (h['rain'] as int) > 30;
                return Container(
                  width: 85,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isNow
                          ? [
                              Colors.white.withOpacity(0.2),
                              Colors.white.withOpacity(0.08),
                            ]
                          : isRain
                          ? [
                              Colors.blue.withOpacity(0.15),
                              Colors.blue.withOpacity(0.05),
                            ]
                          : [
                              Colors.white.withOpacity(0.08),
                              Colors.white.withOpacity(0.02),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isNow
                          ? Colors.amber.withOpacity(0.5)
                          : Colors.white.withOpacity(0.08),
                      width: isNow ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isNow
                              ? Colors.amber.withOpacity(0.2)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          h['time'] as String,
                          style: TextStyle(
                            color: isNow ? Colors.amber : Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Icon(
                        isRain
                            ? Icons.water_drop_rounded
                            : Icons.wb_sunny_rounded,
                        color: isNow
                            ? Colors.amber
                            : isRain
                            ? Colors.lightBlue
                            : Colors.white60,
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${h['temp']}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      if ((h['rain'] as int) > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${h['rain']}%',
                          style: TextStyle(
                            color: Colors.lightBlue.shade300,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsights() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.3),
                      Colors.blue.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.amber,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'AI Insights',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                _buildInsightRow(
                  '☀️',
                  'Sun Exposure',
                  'Moderate UV (7) - Apply SPF 50+',
                  Colors.orange,
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.white.withOpacity(0.08), height: 1),
                const SizedBox(height: 12),
                _buildInsightRow(
                  '💧',
                  'Humidity',
                  '45% - Comfortable, no alert',
                  Colors.lightBlue,
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.white.withOpacity(0.08), height: 1),
                const SizedBox(height: 12),
                _buildInsightRow(
                  '🌡️',
                  'Future Forecast',
                  'Clear skies expected for next 3 days',
                  Colors.greenAccent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(
    String emoji,
    String title,
    String desc,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                desc,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyForecast() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7-Day Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: List.generate(_weeklyData.length, (index) {
                final d = _weeklyData[index];
                final isToday = index == 0;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: index < _weeklyData.length - 1
                        ? Border(
                            bottom: BorderSide(
                              color: Colors.white.withOpacity(0.05),
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        child: Text(
                          d['day'] as String,
                          style: TextStyle(
                            color: isToday ? Colors.amber : Colors.white70,
                            fontWeight: isToday
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        _getWeatherEmoji(d['icon'] as String),
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(width: 10),
                      if ((d['rain'] as int) > 0) ...[
                        Icon(
                          Icons.water_drop_rounded,
                          color: Colors.lightBlue.shade300,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${d['rain']}%',
                          style: TextStyle(
                            color: Colors.lightBlue.shade300,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else
                        const SizedBox(width: 26),
                      Expanded(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.withOpacity(0.5),
                                Colors.orange.withOpacity(0.5),
                                Colors.red.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${d['low']}°',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '${d['high']}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSunMoonCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.withOpacity(0.15),
                    Colors.orange.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.orange.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _sunController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _sunRotation.value * 0.2,
                        child: const Icon(
                          Icons.wb_sunny_rounded,
                          color: Colors.orange,
                          size: 40,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Sunrise',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '5:42 AM',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sunset: 7:15 PM',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.withOpacity(0.15),
                    Colors.indigo.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.indigo.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _sunController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1 + sin(_sunRotation.value) * 0.1,
                        child: const Icon(
                          Icons.nights_stay_rounded,
                          color: Colors.indigoAccent,
                          size: 40,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Moon Phase',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Waxing',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Full in 5 days',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIPage(Size size) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.3),
                      Colors.blue.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.amber,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Weather Assistant',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Powered by Machine Learning',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.amber.withOpacity(0.15),
                  Colors.orange.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.amber.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🤖', style: TextStyle(fontSize: 30)),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'AI Summary',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Today is a sunny day with temperatures around 32°C. Perfect weather for outdoor activities! '
                  'UV index is moderate at 7, so sunscreen is recommended. No rain expected for the next 48 hours.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Detailed Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          _buildAICard(
            '☀️',
            'Sun & UV',
            'UV Index 7 (High)\nSun exposure: 8h 45m\nPeak hours: 11 AM - 3 PM',
            Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildAICard(
            '💧',
            'Humidity & Comfort',
            'Humidity: 45%\nDew point: 18°C\nComfort level: Pleasant',
            Colors.lightBlue,
          ),
          const SizedBox(height: 12),
          _buildAICard(
            '🌡️',
            'Temperature Trend',
            'Rising from 28°C to 32°C\nPeak at 2:30 PM\nCooling after 5 PM',
            Colors.redAccent,
          ),
          const SizedBox(height: 12),
          _buildAICard(
            '🌧️',
            'Precipitation',
            'Rain chance: 5%\nNo significant rainfall expected\nDry conditions continue',
            Colors.tealAccent,
          ),
          const SizedBox(height: 12),
          _buildAICard(
            '🔮',
            'Future Forecast',
            'Clear skies for 3 days\nSlight cooling on Thursday\nRain possible on Friday',
            Colors.purpleAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildAICard(String emoji, String title, String desc, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.12), color.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationsPage() {
    final locations = [
      {
        'name': 'Nawabshah, PK',
        'temp': 32,
        'icon': Icons.wb_sunny_rounded,
        'desc': 'Sunny • Clear sky',
      },
      {
        'name': 'Karachi, PK',
        'temp': 34,
        'icon': Icons.wb_sunny_rounded,
        'desc': 'Sunny • Hot',
      },
      {
        'name': 'Lahore, PK',
        'temp': 30,
        'icon': Icons.cloud_rounded,
        'desc': 'Cloudy • Mild',
      },
      {
        'name': 'Islamabad, PK',
        'temp': 28,
        'icon': Icons.water_drop_rounded,
        'desc': 'Rain • Cool',
      },
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Saved Locations',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${locations.length} locations',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ...locations.map((loc) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  Icon(loc['icon'] as IconData, color: Colors.amber, size: 32),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc['name'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          loc['desc'] as String,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${loc['temp']}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white30,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: Colors.white70),
                SizedBox(width: 8),
                Text(
                  'Add New Location',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPage() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildSettingTile(
            Icons.dark_mode_rounded,
            'Dark Mode',
            _isDark,
            () => setState(() => _isDark = !_isDark),
          ),
          _buildSettingTile(
            Icons.notifications_rounded,
            'Weather Alerts',
            true,
            () {},
          ),
          _buildSettingTile(
            Icons.my_location_rounded,
            'Auto Location',
            true,
            () {},
          ),
          _buildSettingTile(
            Icons.thermostat_rounded,
            'Temperature Unit',
            false,
            () {},
            subtitle: 'Celsius',
          ),
          _buildSettingTile(
            Icons.speed_rounded,
            'Wind Speed',
            false,
            () {},
            subtitle: 'km/h',
          ),
          _buildSettingTile(Icons.refresh_rounded, 'Auto Refresh', true, () {}),
          _buildSettingTile(
            Icons.info_outline_rounded,
            'About',
            false,
            () {},
            subtitle: 'v2.1.0',
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    IconData icon,
    String title,
    bool isOn,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white60, size: 22),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (subtitle == null)
            Switch(
              value: isOn,
              onChanged: (_) => onTap(),
              activeColor: Colors.blueAccent,
            )
          else
            const Icon(Icons.chevron_right_rounded, color: Colors.white30),
        ],
      ),
    );
  }

  Widget _buildSearchOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _showSearch = false),
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a237e),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Search cities...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Colors.white60,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                        onPressed: () => setState(() => _showSearch = false),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _buildSearchResult('Nawabshah, Pakistan', '32°', 'Sunny'),
                      _buildSearchResult('Karachi, Pakistan', '34°', 'Clear'),
                      _buildSearchResult('Lahore, Pakistan', '30°', 'Cloudy'),
                      _buildSearchResult('Islamabad, Pakistan', '28°', 'Rain'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResult(String name, String temp, String condition) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded, color: Colors.amber, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  condition,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            temp,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationPanel() {
    return Positioned(
      top: 0,
      right: 0,
      child: GestureDetector(
        onTap: () {},
        child: Container(
          width: 300,
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            color: const Color(0xFF1a1a2e).withOpacity(0.98),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              bottomLeft: Radius.circular(30),
            ),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                        onPressed: () =>
                            setState(() => _showNotifications = false),
                      ),
                    ],
                  ),
                ),
                ...List.generate(4, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.info_outline_rounded,
                            color: Colors.blueAccent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Weather Update',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${index + 1}h ago',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.12),
              Colors.white.withOpacity(0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_rounded, Icons.home_rounded, 'Home', 0),
            _buildNavItem(
              Icons.auto_awesome_outlined,
              Icons.auto_awesome_rounded,
              'AI',
              1,
            ),
            _buildNavItem(
              Icons.location_on_outlined,
              Icons.location_on_rounded,
              'Places',
              2,
            ),
            _buildNavItem(
              Icons.settings_outlined,
              Icons.settings_rounded,
              'Settings',
              3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentTab = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? Colors.amber : Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.amber : Colors.white,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
