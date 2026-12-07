import 'dart:io';
import 'package:flutter/material.dart';
import '../models/schedule_models.dart';

class PecsCardWidget extends StatelessWidget {
  final PecsCardType cardType;
  final String cardRef;
  final double size;

  const PecsCardWidget({
    super.key,
    required this.cardType,
    required this.cardRef,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: size,
        height: size,
        color: Colors.grey.shade100,
        child: _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    if (cardType == PecsCardType.customPhoto) {
      final file = File(cardRef);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      }
      return _buildFallback();
    }

    if (cardType == PecsCardType.preset) {
      return Image.asset(
        'assets/pecs/$cardRef.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    return _buildFallback();
  }

  Widget _buildFallback() {
    return Center(
      child: Icon(
        Icons.image_outlined,
        size: size * 0.5,
        color: Colors.blueGrey.shade300,
      ),
    );
  }
}