import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef StringMap = Map<String, String>;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ViralCutStudioProApp());
}

class ViralCutStudioProApp extends StatelessWidget {
  const ViralCutStudioProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ViralCut Studio PRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C12),
        primaryColor: const Color(0xFFF59E0B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          secondary: Color(0xFF06B6D4),
          surface: Color(0xFF131722),
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const MainNavigationHub(),
    );
  }
}

class MainNavigationHub extends StatefulWidget {
  const MainNavigationHub({super.key});

  @override
  State<MainNavigationHub> createState() => _MainNavigationHubState();
}

class _MainNavigationHubState extends State<MainNavigationHub> {
  int _selectedIndex = 0;
  int _credits = 5;
  String _apiKey = '';
  List<String> _savedItems = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _credits = prefs.getInt('credits') ?? 5;
      _apiKey = prefs.getString('gemini_api_key') ?? '';
      _savedItems = prefs.getStringList('saved_items') ?? [];
    });
  }

  Future<void> _updateCredits(int newCredits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('credits', newCredits);
    setState(() => _credits = newCredits);
  }

  Future<void> _saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key.trim());
    setState(() => _apiKey = key.trim());
  }

  Future<void> _addSavedItem(String item) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = [item, ..._savedItems];
    await prefs.setStringList('saved_items', updated);
    setState(() => _savedItems = updated);
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : const Color(0xFFD97706),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HookAnalyzerScreen(
        credits: _credits,
        apiKey: _apiKey,
        onUseCredit: () => _updateCredits(_credits - 1),
        onSaveHook: (text) {
          _addSavedItem(text);
          _showToast('Saved to Studio Vault!');
        },
        onNoCredits: () => setState(() => _selectedIndex = 3),
        onToast: _showToast,
      ),
      TrendsStudioScreen(
        credits: _credits,
        apiKey: _apiKey,
        onUseCredit: () => _updateCredits(_credits - 1),
        onSaveScript: (text) {
          _addSavedItem(text);
          _showToast('Script & Prompts Saved!');
        },
        onNoCredits: () => setState(() => _selectedIndex = 3),
        onToast: _showToast,
      ),
      SplitScreenStudioTab(onToast: _showToast),
      StudioVaultScreen(
        credits: _credits,
        apiKey: _apiKey,
        savedItems: _savedItems,
        onAddCredits: (bonus) {
          _updateCredits(_credits + bonus);
          _showToast('+$bonus Citrine Credits Unlocked!');
        },
        onSaveApiKey: (key) {
          _saveApiKey(key);
          _showToast('Gemini API Key Saved!');
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            Expanded(child: screens[_selectedIndex]),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E121B),
          border: Border(
            top: BorderSide(color: const Color(0xFFF59E0B).withOpacity(0.22)),
          ),
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFFF59E0B).withOpacity(0.18),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt, color: Color(0xFFF59E0B)),
              label: 'Hook AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_fire_department_outlined),
              selectedIcon: Icon(Icons.local_fire_department,
                  color: Color(0xFFF59E0B)),
              label: 'Trends',
            ),
            NavigationDestination(
              icon: Icon(Icons.splitscreen_outlined),
              selectedIcon:
                  Icon(Icons.splitscreen, color: Color(0xFFF59E0B)),
              label: 'Split 9:16',
            ),
            NavigationDestination(
              icon: Icon(Icons.diamond_outlined),
              selectedIcon: Icon(Icons.diamond, color: Color(0xFFF59E0B)),
              label: 'Vault',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0E121B).withOpacity(0.9),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withOpacity(0.35),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.black, size: 20),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ViralCut Studio',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Text(
                'PRO CREATOR SUITE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Color(0xFFFBBF24),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _selectedIndex = 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.diamond, size: 15, color: Color(0xFFFBBF24)),
                  const SizedBox(width: 5),
                  Text(
                    '$_credits Credits',
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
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
}

// ==================== TAB 1: HOOK & RETENTION ANALYZER ====================
class HookAnalyzerScreen extends StatefulWidget {
  final int credits;
  final String apiKey;
  final VoidCallback onUseCredit;
  final Function(String) onSaveHook;
  final VoidCallback onNoCredits;
  final Function(String, {bool isError}) onToast;

  const HookAnalyzerScreen({
    super.key,
    required this.credits,
    required this.apiKey,
    required this.onUseCredit,
    required this.onSaveHook,
    required this.onNoCredits,
    required this.onToast,
  });

  @override
  State<HookAnalyzerScreen> createState() => _HookAnalyzerScreenState();
}

class _HookAnalyzerScreenState extends State<HookAnalyzerScreen> {
  final _titleController = TextEditingController();
  final _hookController = TextEditingController();
  String _platform = 'YouTube Shorts';
  String _language = 'Roman Urdu';
  bool _loading = false;

  int _score = 86;
  String _weakness =
      'Opening line starts slow; add immediate curiosity in the first 2 seconds.';
  List<StringMap> _generatedHooks = [
    {
      'tag': 'SUSPENSE',
      'text':
          'Us ek khat ke khulte hi poore gaon mein sannata chha gaya...'
    },
    {
      'tag': 'EMOTIONAL',
      'text':
          'Maa ne apni aakhri roti bhi bete ke liye chhupa kar rakh di...'
    },
    {
      'tag': 'QUESTION',
      'text':
          'Kya aap jaante hain is purani haveli ke band darwaze ke peeche kya hai?'
    },
    {
      'tag': 'SHOCK',
      'text':
          '99% log yeh ghalti karte hain aur phir poori zindagi pachtate hain!'
    },
  ];

  void _fillSample() {
    setState(() {
      _titleController.text = 'Gaon ki gareeb maa aur bete ki kahani';
      _hookController.text =
          'Aaj main aapko ek gareeb maa ki kahani sunane ja raha hun';
    });
  }

  Future<void> _analyzeHook() async {
    if (_titleController.text.trim().isEmpty &&
        _hookController.text.trim().isEmpty) {
      widget.onToast('Pehle Title ya First 3 Seconds likhein!', isError: true);
      return;
    }
    if (widget.credits <= 0) {
      widget.onToast('Credits khatam! Vault se +5 Free Credits lein.',
          isError: true);
      widget.onNoCredits();
      return;
    }

    setState(() => _loading = true);
    widget.onUseCredit();

    if (widget.apiKey.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 900));
      setState(() {
        _score = 88;
        _weakness =
            'Demo Mode Active: Add free Gemini API Key in Vault for live custom AI analysis.';
        _generatedHooks = [
          {
            'tag': 'SUSPENSE',
            'text':
                'Jab bete ne 10 saal baad ghar ka darwaza khola, to andar ka manzar dekh kar ro pada...'
          },
          {
            'tag': 'EMOTIONAL',
            'text':
                'Tooti hui chappal aur phate kapdon mein bhi us maa ne kabhi shikayat nahi ki...'
          },
          {
            'tag': 'CURIOSITY',
            'text':
                'Is ek tasveer ne poore gaon ki soch badal kar rakh di!'
          },
        ];
        _loading = false;
      });
      return;
    }

    try {
      final prompt = '''
You are an expert viral short-form content strategist for $_platform.
Analyze this video hook in $_language language:
Title: ${_titleController.text}
First 3 Seconds: ${_hookController.text}

Respond ONLY in valid JSON with this exact schema:
{
  "score": 85,
  "weakness": "short 1-line diagnosis in $_language",
  "hooks": [
    {"tag": "SUSPENSE", "text": "viral hook 1 in $_language"},
    {"tag": "EMOTIONAL", "text": "viral hook 2 in $_language"},
    {"tag": "QUESTION", "text": "viral hook 3 in $_language"},
    {"tag": "SHOCK", "text": "viral hook 4 in $_language"}
  ]
}
''';

      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${widget.apiKey}',
      );
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {'responseMimeType': 'application/json'}
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rawText =
            data['candidates'][0]['content']['parts'][0]['text'] as String;
        final parsed = jsonDecode(rawText);
        final List rawList = parsed['hooks'] as List;
        setState(() {
          _score = (parsed['score'] ?? 85) as int;
          _weakness = parsed['weakness'] ?? 'Hook analyzed successfully.';
          _generatedHooks = rawList
              .map<StringMap>((e) => {
                    'tag': (e['tag'] ?? 'VIRAL').toString(),
                    'text': (e['text'] ?? '').toString(),
                  })
              .toList();
        });
      } else {
        widget.onToast('API Error (${response.statusCode}): Check Key in Vault',
            isError: true);
      }
    } catch (e) {
      widget.onToast('Network slow hai, dobara try karein.', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '🎯 Hook & Retention AI',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: _fillSample,
              icon: const Icon(Icons.auto_fix_high,
                  size: 16, color: Color(0xFFFBBF24)),
              label: const Text(
                'Try Sample',
                style: TextStyle(color: Color(0xFFFBBF24), fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                label: 'Platform',
                value: _platform,
                items: ['YouTube Shorts', 'TikTok', 'Instagram Reels'],
                onChanged: (v) => setState(() => _platform = v!),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdown(
                label: 'Language',
                value: _language,
                items: ['Roman Urdu', 'Urdu', 'Hindi', 'English'],
                onChanged: (v) => setState(() => _language = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildInputCard(),
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _analyzeHook,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.black,
                    ),
                  )
                : const Text(
                    '✨ ANALYZE & GENERATE VIRAL HOOKS',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        _buildScoreResultCard(),
        const SizedBox(height: 14),
        const Text(
          '🔥 High-Retention Hooks (Tap to Copy)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFFFDE68A),
          ),
        ),
        const SizedBox(height: 8),
        ..._generatedHooks.map(_buildHookTile),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A2030),
          style: const TextStyle(fontSize: 13, color: Colors.white),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.25)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Video Title likhein...',
              hintStyle: TextStyle(color: Colors.white38),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.title, color: Color(0xFFF59E0B), size: 18),
            ),
          ),
          Divider(color: Colors.white.withOpacity(0.08)),
          TextField(
            controller: _hookController,
            maxLines: 2,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Pehle 3 seconds ka dialogue ya line likhein...',
              hintStyle: TextStyle(color: Colors.white38),
              border: InputBorder.none,
              prefixIcon:
                  Icon(Icons.record_voice_over, color: Color(0xFF06B6D4), size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreResultCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFF59E0B).withOpacity(0.16),
            const Color(0xFF141824),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.4),
              border: Border.all(color: const Color(0xFFFBBF24), width: 3),
            ),
            child: Center(
              child: Text(
                '$_score%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFBBF24),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HOOK RETENTION POTENTIAL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFBBF24),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _weakness,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHookTile(StringMap hook) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF06B6D4).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hook['tag']!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF22D3EE),
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.bookmark_add_outlined,
                    size: 18, color: Colors.white60),
                onPressed: () => widget.onSaveHook(hook['text']!),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.copy, size: 18, color: Color(0xFFFBBF24)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: hook['text']!));
                  widget.onToast('Hook Copied!');
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hook['text']!,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ==================== TAB 2: DAILY TRENDS & SCRIPT STUDIO ====================
class TrendsStudioScreen extends StatefulWidget {
  final int credits;
  final String apiKey;
  final VoidCallback onUseCredit;
  final Function(String) onSaveScript;
  final VoidCallback onNoCredits;
  final Function(String, {bool isError}) onToast;

  const TrendsStudioScreen({
    super.key,
    required this.credits,
    required this.apiKey,
    required this.onUseCredit,
    required this.onSaveScript,
    required this.onNoCredits,
    required this.onToast,
  });

  @override
  State<TrendsStudioScreen> createState() => _TrendsStudioScreenState();
}

class _TrendsStudioScreenState extends State<TrendsStudioScreen> {
  String _selectedCategory = 'Village Drama';
  final List<String> _categories = [
    'Village Drama',
    'Horror',
    'Islamic History',
    'AI Facts',
    'Motivation',
  ];

  final List<StringMap> _trendPacks = [
    {
      'cat': 'Village Drama',
      'title': 'Aakhri Khat aur Purana Sandook',
      'potential': '94% Viral',
      'script':
          'Scene 1: Baarish ki raat mein Baba Kareem purana sandook kholte hain.\nScene 2: Andar se ek peela khat nikalta hai jis par 20 saal purani tareekh likhi hai.\nVoiceover: "Kuch raaz dafan hi rahein to acha hota hai..."',
      'prompt':
          'Cinematic rural Pakistani village at night, elderly man in white shalwar kameez opening an old wooden trunk by lantern light, emotional expression, 9:16 vertical, photorealistic.',
    },
    {
      'cat': 'Horror',
      'title': 'Raat 2 Baje Station Par Khada Musafir',
      'potential': '91% Viral',
      'script':
          'Scene 1: Sunsaan railway station par aakhri train guzar chuki hai.\nScene 2: Bench par baitha musafir mud kar dekhta hai to uska saya nahi hota.\nVoiceover: "Agar raat ko koi lift maange, to peeche mud kar mat dekhna..."',
      'prompt':
          'Foggy abandoned train station at 2 AM, dim flickering yellow bulb, mysterious silhouette sitting on bench, eerie cinematic horror atmosphere, 9:16.',
    },
    {
      'cat': 'AI Facts',
      'title': '3 Aisi Jagah Jahan Insan Kabhi Nahi Ja Sakta',
      'potential': '89% Viral',
      'script':
          'Hook: Duniya mein 3 aisi jagah hain jahan jaana maut ko dawat dena hai!\nFact 1: Snake Island Brazil.\nFact 2: North Sentinel Island.\nCTA: Konsi jagah sab se khatarnak lagi? Comment karein!',
      'prompt':
          'Dramatic aerial shot of a mysterious forbidden tropical island surrounded by dark ocean waves, moody storm clouds, ultra-detailed 9:16.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '🔥 Daily Viral Trends & Script Packs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                selectedColor: const Color(0xFFF59E0B),
                backgroundColor: const Color(0xFF141824),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ..._trendPacks.map((pack) => _buildTrendCard(pack)),
      ],
    );
  }

  Widget _buildTrendCard(StringMap pack) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.25)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        iconColor: const Color(0xFFFBBF24),
        title: Text(
          pack['title']!,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${pack['cat']} • ${pack['potential']}',
            style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11),
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📜 30-SEC VOICEOVER SCRIPT:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF22D3EE),
                  ),
                ),
                const SizedBox(height: 4),
                Text(pack['script']!, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 10),
                const Text(
                  '🎨 AI IMAGE / VIDEO PROMPT:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFBBF24),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pack['prompt']!,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final full =
                        '${pack['title']}\n\nSCRIPT:\n${pack['script']}\n\nAI PROMPT:\n${pack['prompt']}';
                    Clipboard.setData(ClipboardData(text: full));
                    widget.onToast('Full Script & Prompt Copied!');
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy All'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => widget.onSaveScript(
                      '${pack['title']}: ${pack['script']}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.bookmark, size: 16),
                  label: const Text('Save Pack'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== TAB 3: SPLIT-SCREEN STUDIO (PHASE 2 READY) ====================
class SplitScreenStudioTab extends StatefulWidget {
  final Function(String, {bool isError}) onToast;
  const SplitScreenStudioTab({super.key, required this.onToast});

  @override
  State<SplitScreenStudioTab> createState() => _SplitScreenStudioTabState();
}

class _SplitScreenStudioTabState extends State<SplitScreenStudioTab> {
  String _layout = '50 / 50';
  bool _muteBottom = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              '🎬 9:16 Split-Screen Studio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF06B6D4).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'HD 1080x1920',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF22D3EE),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            width: 210,
            height: 340,
            decoration: BoxDecoration(
              color: const Color(0xFF141824),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withOpacity(0.2),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  flex: _layout == '60 / 40' ? 6 : 5,
                  child: InkWell(
                    onTap: () => widget.onToast(
                        'Phase 2 FFmpeg Engine next update mein connect hoga!'),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E2536),
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20)),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.video_call,
                              color: Color(0xFFFBBF24), size: 32),
                          SizedBox(height: 4),
                          Text('TOP: Main Story',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(height: 2, color: const Color(0xFFF59E0B)),
                Expanded(
                  flex: _layout == '60 / 40' ? 4 : 5,
                  child: InkWell(
                    onTap: () => widget.onToast(
                        'Phase 2 FFmpeg Engine next update mein connect hoga!'),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF151B28),
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(20)),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.sports_esports,
                              color: Color(0xFF22D3EE), size: 30),
                          SizedBox(height: 4),
                          Text('BOTTOM: Retention Clip',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['50 / 50', '60 / 40'].map((mode) {
            final active = _layout == mode;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ChoiceChip(
                label: Text('Ratio $mode'),
                selected: active,
                selectedColor: const Color(0xFFF59E0B),
                labelStyle: TextStyle(
                  color: active ? Colors.black : Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _layout = mode),
              ),
            );
          }).toList(),
        ),
        SwitchListTile(
          title: const Text('Auto-Mute Bottom Retention Video',
              style: TextStyle(fontSize: 13)),
          value: _muteBottom,
          activeColor: const Color(0xFFF59E0B),
          onChanged: (v) => setState(() => _muteBottom = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => widget.onToast(
                'Phase 1 UI Ready! Next update mein offline MP4 export add karenge.'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.movie_creation),
            label: const Text(
              'EXPORT 9:16 HD MP4',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}

// ==================== TAB 4: STUDIO VAULT & CREDITS ====================
class StudioVaultScreen extends StatefulWidget {
  final int credits;
  final String apiKey;
  final List<String> savedItems;
  final Function(int) onAddCredits;
  final Function(String) onSaveApiKey;

  const StudioVaultScreen({
    super.key,
    required this.credits,
    required this.apiKey,
    required this.savedItems,
    required this.onAddCredits,
    required this.onSaveApiKey,
  });

  @override
  State<StudioVaultScreen> createState() => _StudioVaultScreenState();
}

class _StudioVaultScreenState extends State<StudioVaultScreen> {
  late TextEditingController _keyController;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.apiKey);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD97706), Color(0xFF92400E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '💎 CITRINE CREDIT VAULT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFEF3C7),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.credits} Free AI Credits Available',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => widget.onAddCredits(5),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: const Color(0xFFFBBF24),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.play_circle_fill),
                  label: const Text(
                    'Watch Rewarded Ad (+5 Free Credits)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          '🔑 Free Google Gemini API Key',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _keyController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'AIzaSy... paste your free key here',
            filled: true,
            fillColor: const Color(0xFF141824),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.save, color: Color(0xFFFBBF24)),
              onPressed: () => widget.onSaveApiKey(_keyController.text),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '📂 Saved Hooks & Scripts (${widget.savedItems.length})',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (widget.savedItems.isEmpty)
          const Text(
            'Abhi tak koi hook ya script save nahi kiya gaya.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          )
        else
          ...widget.savedItems.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF141824),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(item, style: const TextStyle(fontSize: 12)),
            ),
          ),
      ],
    );
  }
}
