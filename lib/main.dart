//Rolena Williams
import 'package:flutter/material.dart';
import 'dart:async'; //imported for timer

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Moon";
  int happinessLevel = 50;
  int hungerLevel = 50;
  final TextEditingController _petName = TextEditingController();
  Timer? _hungerTimer;
  Timer? _winTimer; // win/loss conditions
  int _happinessDuration = 0;
  bool _gameLoss = false;
  bool _gameWon = false;
  int _energyLevel = 100; //energy level

  @override
  void initState() {
    super.initState();
    _startHungerTimer();
  }

  void _startHungerTimer() { //hunger timer
    _hungerTimer = Timer.periodic(
      Duration(seconds: 30),
      (timer) {
        setState(() {
          hungerLevel += 5;
          _gameStatus();
        });
      },
    );
  }

  void _startWinTimer() { // timer to track wins
    _winTimer?.cancel();
    _winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        _happinessDuration++;
        if (_happinessDuration >= 180) {
          setState(() {
            _gameWon = true;
          });
          _winTimer?.cancel();
        }
      } else {
        _happinessDuration = 0;
      }
    });
  }

  void _gameStatus() { //game status to check if you won or loss
    if (happinessLevel > 80) {
      _startWinTimer();
    }
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() {
        _gameLoss = true;
      });
      _hungerTimer?.cancel();
      _winTimer?.cancel();
    }
  }

  void _playWithPet() {
    if (_gameLoss || _gameWon) return;
    setState(() {
      happinessLevel += 10;
      _energyLevel -= 20;
      if (_energyLevel < 0) _energyLevel = 0;
      _updateHunger();
      _gameStatus();
    });
  }

  void _feedPet() {
    if (_gameLoss || _gameWon) return;
    setState(() {
      hungerLevel -= 10;
      _energyLevel += 15;
      if (_energyLevel > 100) _energyLevel = 100;
      _updateHappiness();
      _gameStatus();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  Color _moodColor(double happinessLevel) { //dynamic pet color change
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String petMoodIndicator() { //pet mood indicator
    if (happinessLevel > 70) {
      return "Happy🙂";
    } else if (happinessLevel >= 30) {
      return "Neutral😐";
    } else {
      return "Unhappy☹️";
    }
  }

  void petNameCustomization() { //pet name customization
    setState(() {
      if (_petName.text.isNotEmpty) {
        petName = _petName.text;
        _petName.clear();
      }
    });
  }
  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (_gameLoss)
              Text("Game Over", style: TextStyle(fontSize: 20.0, color: Colors.red)), //game over if you lost
            ColorFiltered( //change color of pet based on mood
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel.toDouble()),
                BlendMode.modulate,
              ),
              child: Image.asset('assets/pet_image.png', width: 150, height: 150,) //picture added
            ),
            Text('Name: $petName',
                style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Happiness Level: $happinessLevel',
                style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Hunger Level: $hungerLevel',
                style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16), //energy level bar
            Text("Energy Level: $_energyLevel"),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: LinearProgressIndicator(minHeight: 10),
            ),

            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
          ],
        ),
      ),
    );
  }
}
