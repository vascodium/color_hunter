import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../extensions/color_extensions.dart';
import '../../domain/entities/color_entity.dart';
import 'package:intl/intl.dart';

// An expandable card that displays a single [ColorEntity].
class ColorCardWidget extends StatefulWidget {
  // The colour entity this card represents.
  final ColorEntity item;

  // Whether the card starts in the expanded state.
  //
  // Defaults to `false`.
  final bool initiallyExpanded;

  // Whether the card can be expanded to show the image.
  final bool isExpandable;

  // Creates a [ColorCardWidget].
  const ColorCardWidget({
    super.key,
    required this.item,
    this.initiallyExpanded = false,
    this.isExpandable = true,
  });

  @override
  State<ColorCardWidget> createState() => _ColorCardWidgetState();
}

class _ColorCardWidgetState extends State<ColorCardWidget> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.item.unlocked ? widget.item.flutterColor : Colors.grey.shade600;
    final textColor = widget.item.unlocked
        ? (bgColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white)
        : Colors.white;

    String dateStr = '';
    String timeStr = '';
    if (widget.item.dateUnlocked != null) {
      dateStr = DateFormat('dd/MM/yyyy').format(widget.item.dateUnlocked!);
      timeStr = DateFormat('HH:mm').format(widget.item.dateUnlocked!);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: bgColor,
        child: Column(
          children: [
            InkWell(
              onTap: widget.isExpandable ? () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              } : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.unlocked
                                ? widget.item.name
                                : AppStrings.notDiscoveredLabel,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.item.unlocked
                                ? widget.item.hex
                                : AppStrings.hiddenHexLabel,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.item.unlocked)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            dateStr,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            timeStr,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(width: 12),
                    if (widget.item.unlocked && widget.isExpandable) Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: Colors.black87,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded && widget.item.unlocked && widget.isExpandable)
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: _buildDiscoveryImage(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveryImage() {
    final imagePath = widget.item.imagePath;
    if (imagePath == null) {
      return _placeholderImage();
    }

    return Image.file(
      File(imagePath),
      width: double.infinity,
      height: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _placeholderImage(),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: double.infinity,
      height: 200,
      color: Colors.black12,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, color: Colors.black38),
    );
  }
}
