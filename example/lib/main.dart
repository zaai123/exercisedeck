import 'package:exercisedeck/exercisedeck.dart';
import 'package:flutter/material.dart';

/// Run with your free ExerciseDeck API key from https://exercisedeck.com:
///
/// ```sh
/// flutter run --dart-define=EXERCISEDECK_API_KEY=ed_live_your_key
/// ```
const String _envApiKey = String.fromEnvironment('EXERCISEDECK_API_KEY');

void main() {
  runApp(const ExerciseDeckExampleApp());
}

/// Complete example application showcasing `ExerciseDeckClient` and all
/// built-in Flutter widgets.
class ExerciseDeckExampleApp extends StatelessWidget {
  /// Creates an [ExerciseDeckExampleApp].
  const ExerciseDeckExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExerciseDeck Flutter SDK Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4F46E5),
        useMaterial3: true,
      ),
      home: const _HomeShell(),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _tabIndex = 0;
  String _apiKey = _envApiKey;
  ExerciseLanguage _language = ExerciseLanguage.en;
  late ExerciseDeckClient _client;

  @override
  void initState() {
    super.initState();
    _client = _createClient(_apiKey, _language);
  }

  ExerciseDeckClient _createClient(String key, ExerciseLanguage lang) {
    return ExerciseDeckClient(
      apiKey: key,
      defaultLanguage: lang,
    );
  }

  void _rebuildClient({String? apiKey, ExerciseLanguage? language}) {
    final nextKey = apiKey ?? _apiKey;
    final nextLang = language ?? _language;
    _client.close();
    setState(() {
      _apiKey = nextKey;
      _language = nextLang;
      _client = _createClient(nextKey, nextLang);
    });
  }

  Future<void> _showApiKeyDialog() async {
    final controller = TextEditingController(text: _apiKey);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ExerciseDeck API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Get a free API key (500 req/month) at https://exercisedeck.com',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'X-API-Key',
                hintText: 'ed_live_...',
                border: OutlineInputBorder(),
              ),
              autocorrect: false,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save Key'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && mounted) {
      _rebuildClient(apiKey: updated);
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brandBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'YOUR BRAND',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('ExerciseDeck SDK'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<ExerciseLanguage>(
              value: _language,
              items: [
                for (final lang in ExerciseLanguage.values)
                  DropdownMenuItem(
                    value: lang,
                    child: Text(lang.code.toUpperCase()),
                  ),
              ],
              onChanged: (lang) {
                if (lang != null) _rebuildClient(language: lang);
              },
            ),
          ),
          IconButton(
            tooltip: 'Configure API Key',
            icon: Icon(
              _apiKey.isEmpty ? Icons.key_off_rounded : Icons.key_rounded,
            ),
            onPressed: _showApiKeyDialog,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _ExerciseExplorerTab(
            key: ValueKey('explorer:$_apiKey:${_language.code}'),
            client: _client,
            brandLogo: brandBadge,
            onConfigureKey: _showApiKeyDialog,
          ),
          WorkoutPlanBuilderView(
            key: ValueKey('planner:$_apiKey:${_language.code}'),
            client: _client,
            brandLogo: brandBadge,
            onExerciseTap: (exercise) =>
                _openExerciseSheet(context, exercise, brandBadge),
          ),
          _AccountUsageTab(
            key: ValueKey('account:$_apiKey'),
            client: _client,
            onConfigureKey: _showApiKeyDialog,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Exercises',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Plan Builder',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Usage',
          ),
        ],
      ),
    );
  }

  void _openExerciseSheet(
    BuildContext context,
    Exercise exercise,
    Widget brandLogo,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            ExerciseAnimationPlayer.fromExercise(
              exercise: exercise,
              brandLogo: brandLogo,
            ),
            const SizedBox(height: 16),
            Text(
              exercise.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(exercise.overview),
            if (exercise.technique != null) ...[
              const SizedBox(height: 16),
              Text(
                'Execution',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              for (final step in exercise.technique!.execution)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $step'),
                ),
            ],
            if (exercise.tips.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Coaching Tips',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              for (final tip in exercise.tips)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $tip'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExerciseExplorerTab extends StatefulWidget {
  const _ExerciseExplorerTab({
    super.key,
    required this.client,
    required this.brandLogo,
    required this.onConfigureKey,
  });

  final ExerciseDeckClient client;
  final Widget brandLogo;
  final VoidCallback onConfigureKey;

  @override
  State<_ExerciseExplorerTab> createState() => _ExerciseExplorerTabState();
}

class _ExerciseExplorerTabState extends State<_ExerciseExplorerTab> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedMuscle;
  bool _loading = false;
  String? _errorMessage;
  List<Exercise> _exercises = const [];

  static const _quickMuscles = [
    'chest',
    'glutes',
    'quadriceps',
    'lats',
    'shoulders',
    'abdominals',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.client.apiKey.isNotEmpty) {
      _fetchExercises();
    }
  }

  Future<void> _fetchExercises() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final response = await widget.client.listExercises(
        q: _searchController.text,
        muscles: _selectedMuscle != null ? [_selectedMuscle!] : null,
        limit: 10,
      );
      if (!mounted) return;
      setState(() {
        _exercises = response.exercises;
        _loading = false;
      });
    } on ExerciseDeckException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '${e.code ?? 'ERROR'}: ${e.message}';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.client.apiKey.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.key_rounded, size: 48),
              const SizedBox(height: 12),
              Text(
                'Connect your ExerciseDeck API Key',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Create a free API key at https://exercisedeck.com to browse 1,000+ exercises with HD male & female animations in 6 languages.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: widget.onConfigureKey,
                icon: const Icon(Icons.vpn_key_rounded),
                label: const Text('Enter API Key'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SearchBar(
            controller: _searchController,
            hintText: 'Search exercises (e.g. push up, squat)...',
            leading: const Icon(Icons.search_rounded),
            onSubmitted: (_) => _fetchExercises(),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _selectedMuscle == null,
                onSelected: (_) {
                  setState(() => _selectedMuscle = null);
                  _fetchExercises();
                },
              ),
              const SizedBox(width: 8),
              for (final muscle in _quickMuscles) ...[
                FilterChip(
                  label: Text(muscle),
                  selected: _selectedMuscle == muscle,
                  onSelected: (_) {
                    setState(() => _selectedMuscle = muscle);
                    _fetchExercises();
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _exercises.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => ExerciseCard(
                    exercise: _exercises[index],
                    brandLogo: widget.brandLogo,
                  ),
                ),
        ),
      ],
    );
  }
}

class _AccountUsageTab extends StatefulWidget {
  const _AccountUsageTab({
    super.key,
    required this.client,
    required this.onConfigureKey,
  });

  final ExerciseDeckClient client;
  final VoidCallback onConfigureKey;

  @override
  State<_AccountUsageTab> createState() => _AccountUsageTabState();
}

class _AccountUsageTabState extends State<_AccountUsageTab> {
  Future<AccountUsageResponse>? _future;

  @override
  void initState() {
    super.initState();
    if (widget.client.apiKey.isNotEmpty) {
      _future = widget.client.getAccountUsage();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.client.apiKey.isEmpty) {
      return Center(
        child: FilledButton.icon(
          onPressed: widget.onConfigureKey,
          icon: const Icon(Icons.vpn_key_rounded),
          label: const Text('Enter API Key to View Usage'),
        ),
      );
    }

    return FutureBuilder<AccountUsageResponse>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: ${snapshot.error}'),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) return const SizedBox.shrink();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.workspace_premium_rounded),
                title: Text('${data.key.name} (${data.key.tierLabel})'),
                subtitle: Text('Key prefix: ${data.key.prefix}'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Usage (${data.usage.month})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'API Requests: ${data.usage.requests} / '
                      '${data.limits.monthlyQuota?.toString() ?? 'Unlimited'}',
                    ),
                    Text('Media Hits: ${data.usage.mediaHits}'),
                    Text(
                      'Media Quality: ${data.limits.mediaQuality} '
                      '(${data.limits.watermarked ? 'Watermarked' : 'Clean HD'})',
                    ),
                    Text('Hydrated Plan Days: ${data.limits.maxPlanDays}'),
                    Text(
                      'Offline Cache Allowed: ${data.limits.offlineCacheAllowed}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
