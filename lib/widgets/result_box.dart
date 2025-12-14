import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ResultBox extends StatelessWidget {
  const ResultBox({
    Key? key,
    required this.result,
    required this.questionLength,
    required this.onPressed,
  }) : super(key: key);
  
  final int result;
  final int questionLength;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isGood = result > questionLength / 2;
    final isAverage = result == questionLength / 2;

    return AlertDialog(
      backgroundColor: Color.fromARGB(227, 30, 210, 246),
      content: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animation Container
            SizedBox(
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (isGood)
                    Lottie.asset(
                      'assets/animations/confetti.json',
                      width: 300,
                    ),
                  if (isAverage)
                    Lottie.asset(
                      'assets/animations/thinking.json',
                      width: 150,
                    ),
                  if (!isGood && !isAverage)
                    Lottie.asset(
                      'assets/animations/sad.json',
                      width: 150,
                    ),
                ],
              ),
            ),
            // Score Circle
            CircleAvatar(
              radius: 70,
              backgroundColor: isAverage
                  ? Colors.yellow
                  : result < questionLength / 2
                      ? Color(0xF1C80C06)
                      : Color(0xff32AB58),
              child: Text(
                '$result/$questionLength',
                style: TextStyle(fontSize: 30.0),
              ),
            ),
            SizedBox(height: 20.0),
            // Result Text
            Text(
              isAverage
                  ? 'Almost There'
                  : result < questionLength / 2
                      ? 'Try Again'
                      : 'Great',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 25.0),
            // Start Over Button
            GestureDetector(
              onTap: onPressed,
              child: Text(
                'Start Over',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 20.0,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}