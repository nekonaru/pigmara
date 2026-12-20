import 'package:flutter/material.dart';

import 'theme.dart';

/// The house page transition: a gentle fade with a small scale settle.
Route<T> pigRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: PigMotion.slow,
    reverseTransitionDuration: PigMotion.normal,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: PigMotion.enter);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}
