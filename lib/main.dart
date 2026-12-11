import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:video1/models/module_offline_model.dart';
import 'package:video1/providers/module_provider.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const MyApp());
}

/// Luxury design tokens: deep charcoal surfaces, warm ivory text and a
/// restrained gold accent.
abstract final class Luxe {
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0xFFE9CE7A);
  static const Color background = Color(0xFF0C0C0F);
  static const Color surface = Color(0xFF16161B);
  static const Color surfaceRaised = Color(0xFF1E1E25);
  static const Color ivory = Color(0xFFF5F1E6);
  static const Color muted = Color(0xFFA2A2AB);
  static const Color faint = Color(0xFF6E6E78);
  static const Color goldBorder = Color(0x40C9A227);
  static const Color goldBorderStrong = Color(0x80C9A227);
  static const Color darkOnGold = Color(0xFF191505);

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1E26), Color(0xFF141419)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold],
  );

  static BoxDecoration get cardDecoration => BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: goldBorder),
    boxShadow: const [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
    ],
  );
}

ThemeData _buildLuxeTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Luxe.background,
    colorScheme: const ColorScheme.dark(
      primary: Luxe.gold,
      onPrimary: Luxe.darkOnGold,
      secondary: Luxe.goldLight,
      onSecondary: Luxe.darkOnGold,
      surface: Luxe.surface,
      onSurface: Luxe.ivory,
      error: Color(0xFFE57373),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Luxe.background,
      foregroundColor: Luxe.ivory,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: Luxe.ivory,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: Luxe.ivory,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleMedium: TextStyle(
        color: Luxe.ivory,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      bodyMedium: TextStyle(color: Luxe.ivory, fontSize: 14, height: 1.5),
      bodySmall: TextStyle(color: Luxe.muted, fontSize: 12, height: 1.4),
      labelSmall: TextStyle(
        color: Luxe.gold,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
      ),
    ),
    iconTheme: const IconThemeData(color: Luxe.gold),
    dividerTheme: const DividerThemeData(
      color: Color(0x1FFFFFFF),
      thickness: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Luxe.gold,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Luxe.gold,
      foregroundColor: Luxe.darkOnGold,
      elevation: 6,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Luxe.surfaceRaised,
      contentTextStyle: TextStyle(color: Luxe.ivory),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: Luxe.goldBorder),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Luxe.gold,
      textColor: Luxe.ivory,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ModuleProvider()..loadFromDB(),
      child: MaterialApp(
        title: 'Module Library',
        debugShowCheckedModeBanner: false,
        theme: _buildLuxeTheme(),
        themeMode: ThemeMode.dark,
        home: const ModuleScreen(),
      ),
    );
  }
}

/// Fetches the demo module (id 97) and shows a message if it fails.
Future<void> _fetchDemoModule(BuildContext context) async {
  try {
    await context.read<ModuleProvider>().fetchFromAPI(97);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not fetch module: $e')));
    }
  }
}

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ModuleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Module Library'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                '${provider.modules.length} SAVED',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const _FeaturedCarousel(),
          Expanded(
            child: provider.loading
                ? const _LuxeLoading(message: 'Curating your library…')
                : provider.modules.isEmpty
                ? _EmptyLibrary(onFetch: () => _fetchDemoModule(context))
                : _ModuleList(modules: provider.modules),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _fetchDemoModule(context),
        icon: const Icon(Icons.download_rounded),
        label: const Text(
          'Fetch Demo Module',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
        ),
      ),
    );
  }
}

/// Featured-lessons carousel shown at the top of the home screen, above
/// the module list / empty state. Dummy images come from picsum.photos.
class _FeaturedCarousel extends StatefulWidget {
  const _FeaturedCarousel();

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  static const List<({String imageUrl, String title, String caption})>
  _slides = [
    (
      imageUrl: 'https://picsum.photos/seed/lesson1/800/400',
      title: 'Featured Lessons',
      caption: 'Learn anywhere, anytime',
    ),
    (
      imageUrl: 'https://picsum.photos/seed/lesson2/800/400',
      title: 'Download & Watch Offline',
      caption: 'Save lessons for later',
    ),
    (
      imageUrl: 'https://picsum.photos/seed/lesson3/800/400',
      title: 'Interactive Quizzes',
      caption: 'Test what you learned',
    ),
    (
      imageUrl: 'https://picsum.photos/seed/lesson4/800/400',
      title: 'New Modules Weekly',
      caption: 'Fresh content every week',
    ),
    (
      imageUrl: 'https://picsum.photos/seed/lesson5/800/400',
      title: 'Learn at Your Pace',
      caption: 'Your library, your rhythm',
    ),
  ];

  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: [
              Text(
                'FEATURED',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(width: 12),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        CarouselSlider(
          items: _slides
              .map((slide) => _CarouselSlide(slide: slide))
              .toList(),
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: true,
            viewportFraction: 0.92,
            enableInfiniteScroll: true,
            onPageChanged: (index, _) =>
                setState(() => _current = index),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _slides.asMap().entries.map((entry) {
            final isActive = _current == entry.key;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isActive ? 20 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: isActive ? Luxe.gold : Luxe.faint,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _CarouselSlide extends StatelessWidget {
  const _CarouselSlide({required this.slide});

  final ({String imageUrl, String title, String caption}) slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Luxe.goldBorderStrong),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              slide.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  decoration: const BoxDecoration(
                    gradient: Luxe.cardGradient,
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Luxe.gold,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: const BoxDecoration(
                  gradient: Luxe.cardGradient,
                ),
                child: const Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 40,
                    color: Luxe.gold,
                  ),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC0C0C0F)],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: Luxe.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'FEATURED',
                  style: TextStyle(
                    color: Luxe.darkOnGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    slide.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Luxe.ivory,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    slide.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Luxe.goldSoft,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuxeLoading extends StatelessWidget {
  const _LuxeLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Luxe.muted,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onFetch});

  final VoidCallback onFetch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Luxe.goldBorderStrong),
                gradient: const RadialGradient(
                  colors: [Color(0x33C9A227), Color(0x00C9A227)],
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 36,
                color: Luxe.gold,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No modules yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fetch the demo module to begin your offline collection.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Luxe.muted, height: 1.5),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              onPressed: onFetch,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Fetch Demo Module'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Luxe.gold,
                side: const BorderSide(color: Luxe.goldBorderStrong),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleList extends StatelessWidget {
  const _ModuleList({required this.modules});

  final List<ModuleOfflineModel> modules;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(
            children: [
              Text(
                'COLLECTION',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(width: 12),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: modules.length,
            itemBuilder: (context, index) =>
                _ModuleCard(module: modules[index]),
          ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module});

  final ModuleOfflineModel module;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: Luxe.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ModuleDetailScreen(moduleId: module.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: Luxe.goldGradient,
                  ),
                  child: const Icon(
                    Icons.play_lesson_rounded,
                    color: Luxe.darkOnGold,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.titleEn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (module.titleMm.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          module.titleMm,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Luxe.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _CountChip(
                            icon: Icons.ondemand_video_rounded,
                            label: '${module.lessons.length} lessons',
                          ),
                          const SizedBox(width: 8),
                          _CountChip(
                            icon: Icons.quiz_rounded,
                            label: '${module.quizzes.length} quizzes',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Luxe.muted,
                  ),
                  tooltip: 'Delete module',
                  onPressed: () =>
                      context.read<ModuleProvider>().deleteModule(module.id),
                ),
                const Icon(Icons.chevron_right_rounded, color: Luxe.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x14C9A227),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Luxe.goldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Luxe.gold),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Luxe.goldSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class ModuleDetailScreen extends StatelessWidget {
  final int moduleId;
  const ModuleDetailScreen({super.key, required this.moduleId});

  @override
  Widget build(BuildContext context) {
    final module = context.select<ModuleProvider, ModuleOfflineModel?>(
      (p) => p.modules.firstWhere(
        (m) => m.id == moduleId,
        orElse: () => ModuleOfflineModel(
          id: -1,
          titleEn: '',
          titleMm: '',
          lessons: [],
          quizzes: [],
        ),
      ),
    );
    if (module == null || module.id == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Module')),
        body: const Center(
          child: Text('Not found', style: TextStyle(color: Luxe.muted)),
        ),
      );
    }

    final downloadedCount = module.lessons
        .where((l) => (l.localVideoPath ?? '').isNotEmpty)
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(module.titleEn)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (module.titleMm.isNotEmpty)
                  Text(
                    module.titleMm,
                    style: const TextStyle(fontSize: 15, color: Luxe.muted),
                  ),
                const SizedBox(height: 6),
                Text(
                  '$downloadedCount of ${module.lessons.length} lessons saved offline',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: module.lessons.isEmpty
                ? const Center(
                    child: Text(
                      'No lessons in this module yet.',
                      style: TextStyle(color: Luxe.muted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: module.lessons.length,
                    itemBuilder: (context, i) => _LessonCard(
                      module: module,
                      lesson: module.lessons[i],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.module, required this.lesson});

  final ModuleOfflineModel module;
  final LessonOfflineModel lesson;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ModuleProvider>();

    final downloading = provider.isDownloading(module.id, lesson.id);
    final downloaded = provider.isDownloaded(module.id, lesson.id);
    final pct = (provider.progressFor(module.id, lesson.id) * 100).clamp(
      0,
      100,
    );
    final pctText = '${pct.toStringAsFixed(0)}%';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: Luxe.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: downloaded
                    ? const Color(0x1FC9A227)
                    : const Color(0x14FFFFFF),
                border: Border.all(
                  color: downloaded
                      ? Luxe.goldBorderStrong
                      : const Color(0x22FFFFFF),
                ),
              ),
              child: Icon(
                downloaded
                    ? Icons.check_circle_rounded
                    : Icons.cloud_download_rounded,
                color: downloaded ? Luxe.gold : Luxe.muted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.titleEn,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    downloaded ? 'Saved offline' : 'Remote video',
                    style: const TextStyle(fontSize: 12, color: Luxe.muted),
                  ),
                  if (downloading) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct.isNaN ? null : pct / 100.0,
                        minHeight: 5,
                        color: Luxe.gold,
                        backgroundColor: const Color(0x22FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Downloading… $pctText',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Luxe.goldSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                _RoundActionButton(
                  icon: Icons.download_rounded,
                  tooltip: downloaded
                      ? 'Already downloaded'
                      : (downloading ? 'Downloading…' : 'Download'),
                  filled: false,
                  enabled: !downloaded && !downloading,
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await context
                          .read<ModuleProvider>()
                          .downloadLessonVideo(
                            moduleId: module.id,
                            lessonId: lesson.id,
                          );
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Download complete.')),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Download failed: $e')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                _RoundActionButton(
                  icon: Icons.play_arrow_rounded,
                  tooltip: downloaded
                      ? 'Play offline'
                      : 'Download to enable play',
                  filled: true,
                  enabled: downloaded,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonPlayerScreen(
                        moduleId: module.id,
                        lessonId: lesson.id,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = !enabled
        ? const Color(0x14FFFFFF)
        : filled
        ? Luxe.gold
        : Colors.transparent;
    final Color foregroundColor = !enabled
        ? Luxe.faint
        : filled
        ? Luxe.darkOnGold
        : Luxe.gold;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        shape: CircleBorder(
          side: BorderSide(
            color: filled ? Colors.transparent : Luxe.goldBorderStrong,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: foregroundColor, size: 21),
          ),
        ),
      ),
    );
  }
}

class LessonPlayerScreen extends StatefulWidget {
  final int moduleId;
  final int lessonId;

  const LessonPlayerScreen({
    super.key,
    required this.moduleId,
    required this.lessonId,
  });

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  VideoPlayerController? _controller;
  File? _localFile;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final provider = context.read<ModuleProvider>();
    final f = await provider.getPlayableFile(widget.moduleId, widget.lessonId);
    if (f == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No local file found.')));
      Navigator.pop(context);
      return;
    }
    setState(() => _localFile = f);

    _controller = VideoPlayerController.file(f);
    try {
      await _controller!.initialize();
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Player init failed: $e')));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson Player')),
      body: controller == null || !controller.value.isInitialized
          ? const _LuxeLoading(message: 'Preparing your video…')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Luxe.goldBorderStrong),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            VideoPlayer(controller),
                            VideoProgressIndicator(
                              controller,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: Luxe.gold,
                                bufferedColor: Color(0x55FFFFFF),
                                backgroundColor: Color(0x33FFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      return Row(
                        children: [
                          _RoundActionButton(
                            icon: value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            tooltip: value.isPlaying ? 'Pause' : 'Play',
                            filled: true,
                            enabled: true,
                            onPressed: () {
                              setState(() {
                                value.isPlaying
                                    ? controller.pause()
                                    : controller.play();
                              });
                            },
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '${_formatDuration(value.position)}  /  ${_formatDuration(value.duration)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Luxe.muted,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.offline_pin_rounded,
                        size: 16,
                        color: Luxe.gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Playing offline: ${_localFile?.path.split('/').last ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Luxe.muted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final hours = duration.inHours;
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}
