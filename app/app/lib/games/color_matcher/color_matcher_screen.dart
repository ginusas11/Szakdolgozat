import 'dart:math';
import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import 'color_matcher_models.dart';
import 'shape_painter.dart';

/// A GamesScreen által meghívható belépési widget
class ColorMatcherEntry extends StatelessWidget {
  final List<Shape> shapes;
  final VoidCallback? onExitToGames;

  const ColorMatcherEntry({
    super.key,
    List<Shape>? shapes,
    this.onExitToGames,
  }) : shapes = shapes ?? defaultShapes;

  Shape _pickRandomShape() {
    final random = Random();
    return shapes[random.nextInt(shapes.length)];
  }

  @override
  Widget build(BuildContext context) {
    return ColorMatcherGameScreen(
      shapes: shapes,
      initialShape: _pickRandomShape(),
      onExitToGames: onExitToGames,
    );
  }
}

/// Hardveresen gyorsított, reszponzív játékképernyő
class ColorMatcherGameScreen extends StatefulWidget {
  final List<Shape> shapes;
  final Shape initialShape;
  final VoidCallback? onExitToGames;

  const ColorMatcherGameScreen({
    super.key,
    required this.shapes,
    required this.initialShape,
    this.onExitToGames,
  });

  @override
  State<ColorMatcherGameScreen> createState() => _ColorMatcherGameScreenState();
}

class _ColorMatcherGameScreenState extends State<ColorMatcherGameScreen> {
  late final Shape _currentShape;
  late final Map<Shape, Color> _shapeColorMap;
  final ValueNotifier<bool> _isCompletedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isHoveredNotifier = ValueNotifier<bool>(false);
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _currentShape = widget.initialShape;
    _shapeColorMap = buildShapeColorMap(widget.shapes);
  }

  @override
  void dispose() {
    _isCompletedNotifier.dispose();
    _isHoveredNotifier.dispose();
    super.dispose();
  }

  void _onMatched() {
    if (_navigated) return;
    _navigated = true;
    _isCompletedNotifier.value = true;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ColorMatcherEndScreen(
            shapes: widget.shapes,
            lastShape: _currentShape,
            onGamesPressed: widget.onExitToGames,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final mappedColor = _shapeColorMap[_currentShape] ?? _currentShape.color;
    final targetCircle = ColorCircle(mappedColor, colorName: _currentShape.colorName);
    final fillColor = _currentShape.color == Colors.white
        ? Colors.grey.shade200
        : _currentShape.color;
    final strokeColor = _currentShape.color == const Color(0xFFF32020)
        ? Colors.white
        : Colors.black;

    return Scaffold(
      backgroundColor: const Color(0xFFBDD8FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isVeryNarrow = constraints.maxWidth < 460;
            final horizontalPadding = (constraints.maxWidth * 0.03).clamp(10.0, 28.0);
            final verticalPadding = (constraints.maxHeight * 0.03).clamp(10.0, 24.0);

            final itemSize = min(
              constraints.maxWidth * (isVeryNarrow ? 0.25 : 0.22),
              constraints.maxHeight * 0.36,
            ).clamp(64.0, 185.0);

            final labelFontSize = (itemSize * 0.16).clamp(14.0, 28.0);
            final headerFontSize = (constraints.maxWidth * 0.035).clamp(13.0, 21.0);

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Column(
                children: [
                  RepaintBoundary(
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.94,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'KÖSD ÖSSZE AZ ALAKOT A MEGFELELŐ SZÍNNEL!',
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: headerFontSize,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        // Bal oldal: GPU-rétegre izolált húzható Shape + név
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: RepaintBoundary(
                                  child: Draggable<Shape>(
                                    data: _currentShape,
                                    onDragEnd: (_) => _isHoveredNotifier.value = false,
                                    feedback: RepaintBoundary(
                                      child: Material(
                                        color: Colors.transparent,
                                        child: ShapeVisual(
                                          shape: _currentShape,
                                          size: itemSize,
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: RepaintBoundary(
                                      child: Opacity(
                                        opacity: 0.3,
                                        child: ShapeVisual(
                                          shape: _currentShape,
                                          size: itemSize,
                                        ),
                                      ),
                                    ),
                                    child: ShapeVisual(
                                      shape: _currentShape,
                                      size: itemSize,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              RepaintBoundary(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: OutlinedLabelText(
                                    text: _currentShape.name,
                                    fillColor: fillColor,
                                    strokeColor: strokeColor,
                                    fontSize: labelFontSize,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Közép: statikus GPU-rétegre tett szaggatott nyíl
                        Expanded(
                          flex: 2,
                          child: RepaintBoundary(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: SizedBox(
                                height: (itemSize * 0.35).clamp(28.0, 60.0),
                                child: const CustomPaint(
                                  painter: DashedArrowPainter(
                                    color: Color(0xFF6C769B),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Jobb oldal: ColorCircle célpont + színnév
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: DragTarget<Shape>(
                                  onWillAcceptWithDetails: (details) {
                                    final matched = details.data == _currentShape;
                                    _isHoveredNotifier.value = matched;
                                    if (matched) {
                                      _onMatched();
                                    }
                                    return matched;
                                  },
                                  onLeave: (_) => _isHoveredNotifier.value = false,
                                  onAcceptWithDetails: (details) {
                                    if (details.data == _currentShape) {
                                      _onMatched();
                                    }
                                  },
                                  builder: (context, _, _) {
                                    return ValueListenableBuilder<bool>(
                                      valueListenable: _isHoveredNotifier,
                                      builder: (context, hovered, _) {
                                        return ValueListenableBuilder<bool>(
                                          valueListenable: _isCompletedNotifier,
                                          builder: (context, completed, _) {
                                            final highlighted = hovered || completed;
                                            return RepaintBoundary(
                                              child: ColorCircleVisual(
                                                circle: targetCircle,
                                                size: highlighted ? itemSize * 1.06 : itemSize,
                                                highlighted: highlighted,
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              RepaintBoundary(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: OutlinedLabelText(
                                    text: _currentShape.colorName,
                                    fillColor: fillColor,
                                    strokeColor: strokeColor,
                                    fontSize: labelFontSize,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Reszponzív "Vége" képernyő
class ColorMatcherEndScreen extends StatelessWidget {
  final List<Shape> shapes;
  final Shape lastShape;
  final VoidCallback? onGamesPressed;

  const ColorMatcherEndScreen({
    super.key,
    required this.shapes,
    required this.lastShape,
    this.onGamesPressed,
  });

  Shape _pickNextRandomShape() {
    final random = Random();
    if (shapes.length <= 1) return shapes.first;

    Shape next;
    do {
      next = shapes[random.nextInt(shapes.length)];
    } while (next == lastShape);

    return next;
  }

  void _handleExit(BuildContext context) {
    if (onGamesPressed != null) {
      onGamesPressed!();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.games,
        (route) => route.settings.name == AppRoutes.learningApp || route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF425A78),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 500;
            final buttonSize = ((constraints.maxWidth - (isCompact ? 96 : 160)) / 2)
                .clamp(84.0, min(155.0, constraints.maxHeight * 0.34))
                .toDouble();
            final gapWidth = (constraints.maxWidth * 0.05).clamp(10.0, 36.0);
            final fontSize = (buttonSize * 0.16).clamp(14.0, 24.0);

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: RepaintBoundary(
                  child: Container(
                    padding: EdgeInsets.all(isCompact ? 8 : 14),
                    color: const Color(0xFFB58900),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 14 : 36,
                        vertical: isCompact ? 18 : 30,
                      ),
                      color: const Color(0xFF7CA5DE),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: _EndActionButton(
                              label: 'Játékok',
                              icon: Icons.home,
                              buttonSize: buttonSize,
                              fontSize: fontSize,
                              onTap: () => _handleExit(context),
                            ),
                          ),
                          SizedBox(width: gapWidth),
                          Flexible(
                            child: _EndActionButton(
                              label: 'Újra',
                              icon: Icons.autorenew,
                              buttonSize: buttonSize,
                              fontSize: fontSize,
                              onTap: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => ColorMatcherGameScreen(
                                      shapes: shapes,
                                      initialShape: _pickNextRandomShape(),
                                      onExitToGames: onGamesPressed,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EndActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final double buttonSize;
  final double fontSize;
  final VoidCallback onTap;

  const _EndActionButton({
    required this.label,
    required this.icon,
    required this.buttonSize,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              color: const Color(0xFFC89100),
              borderRadius: BorderRadius.circular(buttonSize * 0.18),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 6,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: buttonSize * 0.58,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: OutlinedLabelText(
            text: label,
            fillColor: Colors.white,
            strokeColor: Colors.black,
            fontSize: fontSize,
          ),
        ),
      ],
    );
  }
}