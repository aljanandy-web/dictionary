import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const DictionaryApp());
}

class DictionaryApp extends StatelessWidget {
  const DictionaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BrainByte Dictionary',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFF121420),
      ),
      home: const DictionaryHomePage(),
    );
  }
}

class DictionaryHomePage extends StatefulWidget {
  const DictionaryHomePage({super.key});

  @override
  State<DictionaryHomePage> createState() => _DictionaryHomePageState();
}

class _DictionaryHomePageState extends State<DictionaryHomePage> {
  final TextEditingController _controller = TextEditingController();
  final String _apiKey = "9f06f95a-08e2-4d1d-a3fd-b11de7803aea";
  
  bool _isLoading = false;
  String _word = "";
  String _type = "";
  List<String> _definitions = [];
  String _errorMessage = "";

  Future<void> fetchDefinition(String word) async {
    if (word.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = "";
      _definitions.clear();
    });

    // Merriam-Webster Collegiate Dictionary API Endpoint
    final String url = "https://www.dictionaryapi.com/api/v3/references/collegiate/json/$word?key=$_apiKey";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        if (data.isEmpty) {
          setState(() {
            _errorMessage = "Walang nahanap na kahulugan para sa '$word'.";
            _isLoading = false;
          });
          return;
        }

        // Kung ang ibinalik ay listahan ng alternatibong salita (String lang, hindi Map)
        if (data[0] is String) {
          setState(() {
            _errorMessage = "Hindi nahanap ang salita. Baka ang ibig mong sabihin ay: ${data.take(3).join(', ')}?";
            _isLoading = false;
          });
          return;
        }

        // Kunin ang unang resulta sa array
        final firstResult = data[0];

        setState(() {
          _word = firstResult['meta']['id'].toString().split(':').first; // Linisin ang id
          _type = firstResult['fl'] ?? "noun/verb/adj"; // Functional label (Part of speech)
          
          // Kunin ang lahat ng short definitions
          if (firstResult['shortdef'] != null) {
            _definitions = List<String>.from(firstResult['shortdef']);
          } else {
            _definitions = ["Walang maikling kahulugan na nahanap."];
          }
          
          _isLoading = false;
        });

      } else {
        setState(() {
          _errorMessage = "Nagka-error sa server: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Hindi makakonekta sa internet. Pakisuri ang iyong koneksyon.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BrainByte Dictionary'),
        backgroundColor: const Color(0xFF1E1E2C),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Input Box para sa paghahanap
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Mag-type ng salitang Ingles...",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.indigoAccent),
                  onPressed: () => fetchDefinition(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: const Color(0xFF1E1E2C),
              ),
              onSubmitted: (value) => fetchDefinition(value),
            ),
            const SizedBox(height: 20),

            // 2. Loading Indicator o Result Area
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
                  : _errorMessage.isNotEmpty
                      ? Center(
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _word.isEmpty
                          ? const Center(
                              child: Text(
                                'Maghanap ng salita para makita ang kahulugan.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : SingleChildScrollView(
                              child: Card(
                                color: const Color(0xFF1E1E2C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Pangalan ng Salita
                                      Text(
                                        _word.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigoAccent,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      // Uri ng Salita (noun, verb, etc.)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          _type,
                                          style: const TextStyle(
                                            fontStyle: FontStyle.italic,
                                            color: Colors.lightBlueAccent,
                                          ),
                                        ),
                                      ),
                                      const Divider(height: 30, color: Colors.grey),
                                      const Text(
                                        "Definitions:",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      // Listahan ng mga kahulugan
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: _definitions.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                                            key: ValueKey(index),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "${index + 1}. ",
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.indigoAccent,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    _definitions[index],
                                                    style: const TextStyle(fontSize: 16, height: 1.4),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}