import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Indicateur de chargement : Cupertino sur iOS, Material ailleurs.
class PlatformLoading extends StatelessWidget {
  const PlatformLoading({super.key});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const CupertinoActivityIndicator(radius: 14);
    }
    return const Padding(
      padding: EdgeInsets.all(8),
      child: CircularProgressIndicator(strokeCap: StrokeCap.round),
    );
  }
}
