import 'package:flutter/material.dart';

/// Transición fluida de desvanecimiento (Fade)
class FadeRouteTransition<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  FadeRouteTransition({
    required this.page,
    this.duration = const Duration(milliseconds: 400),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        );
}

/// Transición fluida de deslizamiento hacia arriba con escala (Slide & Scale Up)
class SlideUpRouteTransition<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  SlideUpRouteTransition({
    required this.page,
    this.duration = const Duration(milliseconds: 500),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );

            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.15),
                end: Offset.zero,
              ).animate(curve),
              child: FadeTransition(
                opacity: curve,
                child: ScaleTransition(
                  scale: Tween<double>(
                    begin: 0.96,
                    end: 1.0,
                  ).animate(curve),
                  child: child,
                ),
              ),
            );
          },
        );
}

/// Transición fluida de deslizamiento lateral (Slide Left)
class SlideLeftRouteTransition<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  SlideLeftRouteTransition({
    required this.page,
    this.duration = const Duration(milliseconds: 450),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );

            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.12, 0.0),
                end: Offset.zero,
              ).animate(curve),
              child: FadeTransition(
                opacity: curve,
                child: child,
              ),
            );
          },
        );
}
