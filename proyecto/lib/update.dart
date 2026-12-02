
import 'package:flutter/material.dart';
import 'package:proyecto/models/game.dart';

class Update extends StatefulWidget {
  
  final Game game;

   const Update({
    super.key,
    required this.game,
  });

  @override
  State<Update> createState() => _Update();
}

class _Update extends State<Update> {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}