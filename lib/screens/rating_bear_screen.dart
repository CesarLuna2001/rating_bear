import 'package:flutter/material.dart';
import 'package:rive/rive.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RatingBearScreen extends StatefulWidget {
  const RatingBearScreen({super.key});

  @override
  State<RatingBearScreen> createState() => _RatingBearScreenState();
}

class _RatingBearScreenState extends State<RatingBearScreen> {
  // Controladores de Rive
  StateMachineController? controller;
  SMITrigger? trigSuccess;
  SMITrigger? trigFail;

  double rating = 0;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                width: size.width,
                height: 250,
                child: RiveAnimation.asset(
                  'assets/animated_login_character.riv',
                  onInit: (artboard) {
                    controller = StateMachineController.fromArtboard(
                        artboard, 'Login Machine'); // Reemplaza con tu StateMachine
                    if (controller != null) {
                      artboard.addController(controller!);
                      // Reemplaza los nombres con tus inputs en Rive
                      trigSuccess = controller!.findSMI('trigSuccess');
                      trigFail = controller!.findSMI('trigFail');
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Enjoying Souter",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "With how many stars do you rate your experience.\nTap a star to rate!",
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Rating bar interactiva
              RatingBar.builder(
                initialRating: rating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (newRating) {
                  setState(() {
                    rating = newRating;
                  });

                  // Reacción progresiva del oso
                  if (controller != null) {
                    if (rating >= 3) {
                      trigSuccess?.fire(); // 5 estrellas
                    } 
                    else {
                      trigFail?.fire(); // 1 estrella
                    }
                  }
                },
              ),
              const SizedBox(height: 10),
              Text(
                "Your rating: ${rating.toStringAsFixed(1)}",
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

