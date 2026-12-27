import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const NilaApp());

class NilaApp extends StatelessWidget {
  const NilaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NILA AI',
    theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
    home: const NilaHome(),
  );
}

class NilaHome extends StatefulWidget {
  const NilaHome({super.key});
  @override
  State<NilaHome> createState() => _NilaHomeState();
}

class _NilaHomeState extends State<NilaHome> {
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();
  String language = 'ta-IN';
  String heard = 'வணக்கம்! நான் நிலா. பேச மைக்ரோஃபோனை அழுத்துங்கள்.';
  String status = 'தயார்';
  bool listening = false;

  Future<void> startListening() async {
    final available = await speech.initialize(
      onStatus: (s) { if (mounted) setState(() => status = s); },
      onError: (e) { if (mounted) setState(() => status = 'குரல் பிழை: ${e.errorMsg}'); },
    );
    if (!available) {
      setState(() => status = 'குரல் அங்கீகாரம் கிடைக்கவில்லை. மொபைல் அமைப்புகளைச் சரிபார்க்கவும்.');
      return;
    }
    setState(() { listening = true; status = 'கேட்கிறேன்...'; });
    await speech.listen(
      localeId: language,
      onResult: (result) {
        setState(() => heard = result.recognizedWords);
        if (result.finalResult) respond(result.recognizedWords);
      },
    );
  }

  Future<void> respond(String text) async {
    if (text.trim().isEmpty) return;
    final reply = language == 'ta-IN'
      ? 'நீங்கள் சொன்னது: $text. இது நிலா செயலியின் தொடக்க மாதிரி. முழுமையான AI பதில்களுக்கு AI சேவையை இணைக்க வேண்டும்.'
      : 'You said: $text. This is the NILA starter prototype. Connect an AI service for intelligent answers.';
    setState(() { heard = '$text\n\nநிலா: $reply'; listening = false; status = 'பதில் தயார்'; });
    await tts.setLanguage(language);
    await tts.setSpeechRate(0.45);
    await tts.speak(reply);
  }

  Future<void> stopListening() async {
    await speech.stop();
    setState(() { listening = false; status = 'நிறுத்தப்பட்டது'; });
  }

  Future<void> changeLanguage(String? value) async {
    if (value == null) return;
    setState(() => language = value);
    await tts.setLanguage(value);
  }

  @override
  void dispose() {
    speech.stop();
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NILA AI'), centerTitle: true),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 28),
          const Icon(Icons.record_voice_over, size: 76, color: Colors.deepPurple),
          const SizedBox(height: 12),
          const Text('வணக்கம்! நான் நிலா', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(labelText: 'மொழி', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'ta-IN', child: Text('தமிழ்')),
              DropdownMenuItem(value: 'en-US', child: Text('English')),
            ],
            onChanged: changeLanguage,
          ),
          const SizedBox(height: 20),
          Expanded(child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(child: Text(heard, style: const TextStyle(fontSize: 18))),
          )),
          const SizedBox(height: 12),
          Text(status, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: listening ? stopListening : startListening,
            icon: Icon(listening ? Icons.stop : Icons.mic),
            label: Text(listening ? 'கேட்பதை நிறுத்து' : 'நிலாவிடம் பேசுங்கள்'),
          ),
          const SizedBox(height: 12),
          const Text('குறிப்பு: இது தொடக்க மாதிரி. உண்மையான AI உரையாடல் மற்றும் இயல்பான தொடர்ச்சியான குரல் வசதி இன்னும் இணைக்கப்படவில்லை.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );
}
