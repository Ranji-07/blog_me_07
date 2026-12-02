import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:portfolio/core/responsive.dart';

/// Shared geometry for Contact and its loading placeholder.
class ContactLayout extends StatelessWidget {
  final Widget heading;
  final Widget status;
  final Widget copy;
  final Widget artwork;
  final Widget actions;

  const ContactLayout(
      {super.key,
      required this.heading,
      required this.status,
      required this.copy,
      required this.artwork,
      required this.actions});

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        // Decides by the width this layout is given, not the screen width.
        final mobile = constraints.maxWidth < Breakpoints.tablet;
        final desktop = constraints.maxWidth >= Breakpoints.desktop;
        final header =
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: heading),
          const SizedBox(width: 12),
          ConstrainedBox(
              constraints: BoxConstraints(maxWidth: mobile ? 112 : 164),
              child: status),
        ]);
        if (mobile) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: 20),
                copy,
                const SizedBox(height: 20),
                Center(
                    child: SizedBox(
                        width: math.min(constraints.maxWidth * .74, 280),
                        child: AspectRatio(aspectRatio: 1, child: artwork))),
                const SizedBox(height: 20),
                actions,
              ]);
        }
        final gap = desktop ? 48.0 : 24.0;
        final artworkWidth =
            (constraints.maxWidth * (desktop ? .36 : .28)).clamp(120.0, 420.0);
        final right =
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          header,
          const SizedBox(height: 20),
          copy,
          const SizedBox(height: 24),
          Center(child: actions),
        ]);
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                SizedBox(
                    width: math.max(0, artworkWidth),
                    child: AspectRatio(aspectRatio: 1, child: artwork)),
                SizedBox(width: gap),
                Expanded(child: right),
              ]),
            ]);
      });
}
