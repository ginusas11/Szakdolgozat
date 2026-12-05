import 'package:flutter/material.dart';
import 'package:app/games/color_matcher/color_matcher_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  void _openColorMatcher(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ColorMatcherEntry(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Játékok',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 360;
            final iconSize = isNarrow ? 44.0 : 56.0;
            final gap = isNarrow ? 10.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isNarrow ? 12 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Készségfejlesztő minijátékok',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      RepaintBoundary(
                        child: Card(
                          elevation: 2,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openColorMatcher(context),
                            child: Padding(
                              padding: EdgeInsets.all(isNarrow ? 12 : 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: iconSize,
                                    height: iconSize,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C63FF),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.palette,
                                      color: Colors.white,
                                      size: iconSize * 0.54,
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Text(
                                          'Színpárosító',
                                          maxLines: 1,
                                          softWrap: false,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Alakzatok és színek összekapcsolása',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: gap * 0.5),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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