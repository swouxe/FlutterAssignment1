//Saman Aryal//
//Prog20261 ; Assignment 1//

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const MyApp());
}


const Color appBarColor = Color(0xFF147CD3);
const Color bodyColor = Color(0xFF2196F3);
const Color buttonColor = Color(0xFF147CD3);
const Color textColor = Colors.white;

const TextStyle numberStyle =
TextStyle(fontSize: 80, color: textColor, fontWeight: FontWeight.bold);

const TextStyle statsStyle =
TextStyle(fontSize: 20, color: textColor);

final ButtonStyle buttonStyle = ElevatedButton.styleFrom(
  backgroundColor: buttonColor,
  foregroundColor: textColor,
  minimumSize: const Size(200, 50),
  elevation: 5,
);



class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}
//used some AI to help generate the logic and debug the code//
//https://chatgpt.com/share/69900693-5430-800a-b48f-89302c721887//
class _MyAppState extends State<MyApp> {
  int? lastNumber;
  Map<int, int> stats = {for (int i = 1; i <= 9; i++) i: 0};

  void generate(int number) {
    setState(() {
      lastNumber = number;
      stats[number] = stats[number]! + 1;
    });
  }

  void reset() {
    setState(() {
      for (int i = 1; i <= 9; i++) {
        stats[i] = 0;
      }
      lastNumber = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bodyColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: appBarColor,
          foregroundColor: textColor,
        ),
      ),
      home: HomePage(
        lastNumber: lastNumber,
        onGenerate: generate,
        stats: stats,
        onReset: reset,
      ),
    );
  }
}


//used some AI to debug some constructors to help show correct data on homepage//
class HomePage extends StatefulWidget {
  final int? lastNumber;
  final Function(int) onGenerate;
  final Map<int, int> stats;
  final VoidCallback onReset;

  const HomePage({
    super.key,
    required this.lastNumber,
    required this.onGenerate,
    required this.stats,
    required this.onReset,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;
  Timer? timer;
  Random random = Random();
  int tempNumber = 1;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  void start() {
    controller.forward(from: 0);

    timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      setState(() {
        tempNumber = random.nextInt(9) + 1;
      });
    });

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        timer?.cancel();
        widget.onGenerate(tempNumber);
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Random Number Generator"),
        leading: const IconButton(
          icon: Icon(Icons.home),
          onPressed: null, // Disabled
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            if (widget.lastNumber != null)
              Text(
                widget.lastNumber.toString(),
                style: numberStyle,
              )
            else
              const SizedBox(height: 100),

            const SizedBox(height: 40),

            ElevatedButton(
              style: buttonStyle,
              onPressed: start,
              child: const Text("Generate"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: buttonStyle,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StatisticsPage(
                      stats: widget.stats,
                      onReset: widget.onReset,
                    ),
                  ),
                );
              },
              child: const Text("View Statistics"),
            ),
          ],
        ),
      ),
    );
  }
}

//used AI in this page to help generate statistics for the logic//
//https://chatgpt.com/share/69900693-5430-800a-b48f-89302c721887//
class StatisticsPage extends StatelessWidget {
  final Map<int, int> stats;
  final VoidCallback onReset;

  const StatisticsPage({
    super.key,
    required this.stats,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistics"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [

          Expanded(
            child: ListView(
              children: stats.entries.map((e) {
                return ListTile(
                  title: Text(
                    "Number ${e.key}: ${e.value}",
                    style: statsStyle,
                  ),
                );
              }).toList(),
            ),
          ),

          ElevatedButton(
            style: buttonStyle,
            onPressed: onReset,
            child: const Text("Reset"),
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            style: buttonStyle,
            onPressed: () => Navigator.pop(context),
            child: const Text("Back to Home"),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
