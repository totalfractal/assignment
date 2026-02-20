import 'package:flutter/material.dart';
import 'package:pipes/presentation/screens/home_screen.dart';
import 'package:pipes/presentation/widgets/audio_scope.dart';
import 'package:pipes/presentation/widgets/vibration_scope.dart';

void main() {
  runApp(
    VibrationScope(
      child: AudioScope(
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'Rubik'),
          darkTheme: ThemeData.dark().copyWith(
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Rubik'),
          ),
          themeMode: ThemeMode.system,
          debugShowCheckedModeBanner: false,
          home: HomeScreen(),
        ),
      ),
    ),
  );
}
