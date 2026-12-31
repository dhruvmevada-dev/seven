import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'models/pillar.dart';
import 'services/json_storage_service.dart';
import 'ui/pillar_view.dart';
import 'ui/settings_page.dart';
import 'ui/splash_screen.dart';
import 'ui/widgets/pillar_bottom_nav.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SevenApp());
}

class SevenApp extends StatefulWidget {
  const SevenApp({super.key, this.storageService});

  final JsonStorageService? storageService;

  @override
  State<SevenApp> createState() => _SevenAppState();
}

class _SevenAppState extends State<SevenApp> {
  late final JsonStorageService _storage;
  late final bool _ownsStorage;
  late bool _splashComplete;

  @override
  void initState() {
    super.initState();
    _ownsStorage = widget.storageService == null;
    _storage = widget.storageService ?? JsonStorageService();
    _splashComplete = widget.storageService != null;
    if (!_storage.isLoaded) {
      _storage.init();
    }
    if (!_splashComplete) {
      final delayMs = 1000 + Random().nextInt(1001);
      Future<void>.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) {
          setState(() => _splashComplete = true);
        }
      });
    }
  }

  @override
  void dispose() {
    if (_ownsStorage) {
      _storage.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'seven',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
      ),
      home: ListenableBuilder(
        listenable: _storage,
        builder: (context, _) {
          final ready = _splashComplete && _storage.isLoaded;
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: ready
                ? SevenHomePage(storage: _storage)
                : const SplashScreen(),
          );
        },
      ),
    );
  }
}

class SevenHomePage extends StatefulWidget {
  const SevenHomePage({super.key, required this.storage});

  final JsonStorageService storage;

  @override
  State<SevenHomePage> createState() => _SevenHomePageState();
}

class _SevenHomePageState extends State<SevenHomePage> {
  PillarType _selectedPillar = PillarType.fitness;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeConfig = pillarConfigFor(_selectedPillar);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search ${activeConfig.title.toLowerCase()}...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: activeConfig.accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: activeConfig.accentColor.withValues(alpha: 0.85),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 11),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.4,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: 'SE'),
                        TextSpan(
                          text: 'V',
                          style: TextStyle(
                            color: Color.lerp(
                              const Color(0xFF6B6B75),
                              activeConfig.accentColor,
                              0.28,
                            ),
                          ),
                        ),
                        const TextSpan(text: 'EN'),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: _toggleSearch,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF15151C),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Icon(
                  _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  size: 19,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsPage(storage: widget.storage),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF15151C),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Icon(
                  Icons.settings_outlined,
                  size: 19,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.storage,
        builder: (context, _) {
          if (!widget.storage.isLoaded) {
            return Center(
              child: CircularProgressIndicator(
                color: activeConfig.accentColor,
              ),
            );
          }

          return Stack(
            children: [
              // Subtle ambient accent spots on page background
              Positioned(
                top: -40,
                right: -60,
                child: IgnorePointer(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          activeConfig.accentColor.withValues(alpha: 0.14),
                          activeConfig.accentColor.withValues(alpha: 0.03),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: -90,
                child: IgnorePointer(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          activeConfig.accentColor.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PillarView(
                key: ValueKey(_selectedPillar),
                pillar: activeConfig,
                storage: widget.storage,
                searchQuery: _searchQuery,
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: PillarBottomNav(
        selectedPillar: _selectedPillar,
        onSelect: (pillar) => setState(() => _selectedPillar = pillar),
      ),
    );
  }
}
