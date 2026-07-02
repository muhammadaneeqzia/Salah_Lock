import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

class CameraCaptureButton extends StatelessWidget {
  const CameraCaptureButton({
    super.key,
    required this.onPressed,
    this.isRecording = false,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final bool isRecording;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isRecording ? 'Stop recording' : 'Capture photo',
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
              ),
            ],
          ),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isRecording ? 32 : 56,
              height: isRecording ? 32 : 56,
              decoration: BoxDecoration(
                color: enabled ? Colors.white : Colors.white38,
                shape: isRecording ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: isRecording ? BorderRadius.circular(8) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
