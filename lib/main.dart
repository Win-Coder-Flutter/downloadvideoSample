import 'dart:io';
import 'package:flutter/material.dart';
// import 'package:offline_test/models/module_offline_model.dart';
// import 'package:offline_test/providers/module_provider.dart';
import 'package:provider/provider.dart';
import 'package:video1/models/module_offline_model.dart';
import 'package:video1/providers/module_provider.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ModuleProvider()..loadFromDB(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Module CRUD + Offline',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const ModuleScreen(),
    );
  }
}

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ModuleProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Module CRUD")),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.modules.isEmpty
          ? const Center(child: Text("No modules found"))
          : ListView.builder(
              itemCount: provider.modules.length,
              itemBuilder: (context, index) {
                final module = provider.modules[index];
                return ListTile(
                  title: Text(module.titleEn),
                  subtitle: Row(
                    children: [
                      Text("${module.lessons.length} lessons"),
                      const SizedBox(width: 10),
                      Text("${module.quizzes.length} quizzes"),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => provider.deleteModule(module.id),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModuleDetailScreen(moduleId: module.id),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.read<ModuleProvider>().fetchFromAPI(97),
        icon: const Icon(Icons.download),
        label: const Text('Fetch Demo Module'),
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
        body: const Center(child: Text('Not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(module.titleEn)),
      body: ListView.separated(
        itemCount: module.lessons.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final lesson = module.lessons[i];
          final provider = context.watch<ModuleProvider>();

          final downloading = provider.isDownloading(module.id, lesson.id);
          final downloaded = provider.isDownloaded(module.id, lesson.id);
          final pct = (provider.progressFor(module.id, lesson.id) * 100).clamp(
            0,
            100,
          );
          final pctText = '${pct.toStringAsFixed(0)}%';

          return ListTile(
            title: Text(lesson.titleEn),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  downloaded
                      ? 'Saved: ${lesson.localVideoPath}'
                      : 'Remote: ${lesson.videoUrl}',
                ),
                const SizedBox(height: 8),
                // Percent indicator while downloading
                if (downloading) ...[
                  LinearProgressIndicator(
                    value: pct.isNaN ? null : pct / 100.0,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Downloading… $pctText',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
            leading: Icon(
              downloaded ? Icons.check_circle : Icons.cloud_download,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Download button disabled if already downloaded or currently downloading
                IconButton(
                  tooltip: downloaded
                      ? 'Already downloaded'
                      : (downloading ? 'Downloading…' : 'Download'),
                  onPressed: (downloaded || downloading)
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await context
                                .read<ModuleProvider>()
                                .downloadLessonVideo(
                                  moduleId: module.id,
                                  lessonId: lesson.id,
                                );
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Download complete.'),
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(content: Text('Download failed: $e')),
                            );
                          }
                        },
                  icon: const Icon(Icons.download_for_offline),
                ),
                // Play button is ENABLED ONLY AFTER download complete
                IconButton(
                  tooltip: downloaded
                      ? 'Play offline'
                      : 'Download to enable play',
                  onPressed: downloaded
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonPlayerScreen(
                              moduleId: module.id,
                              lessonId: lesson.id,
                            ),
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.play_circle_fill),
                ),
              ],
            ),
          );
        },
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
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson Player')),
      body: _controller == null || !_controller!.value.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        VideoPlayer(_controller!),
                        VideoProgressIndicator(
                          _controller!,
                          allowScrubbing: true,
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: FloatingActionButton.small(
                            onPressed: () {
                              setState(() {
                                final v = _controller!;
                                v.value.isPlaying ? v.pause() : v.play();
                              });
                            },
                            child: Icon(
                              _controller!.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Playing offline: ${_localFile?.path}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }
}
