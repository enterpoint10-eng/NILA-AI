
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const NilaAI());
}

class NilaAI extends StatelessWidget {
  const NilaAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NILA AI',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const NilaHome(),
    );
  }
}

class NilaHome extends StatefulWidget {
  const NilaHome({super.key});

  @override
  State<NilaHome> createState() => _NilaHomeState();
}

class _NilaHomeState extends State<NilaHome> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _controller = TextEditingController();

  static const String backendUrl =
      'https://nila-ai-backend.enterpoint10.workers.dev/';

  bool _isListening = false;
  bool _isLoading = false;
  String _reply = 'வணக்கம்! நான் நிலா. என்னிடம் பேசுங்கள்.';

  @override
  void initState() {
    super.initState();
    _setupVoice();
  }

  Future<void> _setupVoice() async {
    await _tts.setLanguage('ta-IN');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.05);
    await _speech.initialize();
  }

  Future<void> _startListening() async {
    bool available = await _speech.initialize();

    if (!available) {
      _showMessage('மைக்ரோஃபோன் அனுமதியைச் சரிபார்க்கவும்.');
      return;
    }

    setState(() => _isListening = true);

    await _speech.listen(
      localeId: 'ta_IN',
      onResult: (result) {
        setState(() {
          _controller.text = result.recognizedWords;
        });
      },
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();

    if (message.isEmpty || _isLoading) return;

    setState(() {
      _isLoading = true;
      _reply = 'நிலா யோசித்துக் கொண்டிருக்கிறேன்...';
    });

    _controller.clear();
    await _tts.stop();

    try {
      final response = await http
          .post(
            Uri.parse(backendUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': message}),
          )
          .timeout(const Duration(seconds: 45));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data is Map &&
          data['reply'] != null) {
        final answer = data['reply'].toString();

        if (!mounted) return;
        setState(() => _reply = answer);

        await _tts.speak(answer);
      } else {
        throw Exception(
          data is Map ? (data['error'] ?? response.body) : response.body,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _reply = 'மன்னிக்கவும். இணைப்பில் சிக்கல் ஏற்பட்டுள்ளது.';
        });
        _showMessage('பிழை: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: const Text(
          'NILA AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Colors.deepPurple,
              child: Icon(
                Icons.face_3,
                color: Colors.white,
                size: 65,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'வணக்கம்! நான் நிலா',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _reply,
                    style: const TextStyle(fontSize: 18, height: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'நிலாவிடம் பேசுங்கள்...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isListening
                        ? _stopListening
                        : _startListening,
                    icon: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                    ),
                    label: Text(
                      _isListening ? 'நிறுத்து' : 'பேசு',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                    label: Text(_isLoading ? 'காத்திருங்கள்' : 'அனுப்பு'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
