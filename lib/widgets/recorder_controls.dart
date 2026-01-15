import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Bouton Play/Pause circulaire rouge
class RecordPlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPressed;
  final bool enabled;

  const RecordPlayPauseButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled ? AppColors.error : Colors.grey,
            boxShadow: enabled ? [
              BoxShadow(
                color: AppColors.error.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ] : null,
          ),
          child: Icon(
            isPlaying ? Icons.pause : Icons.fiber_manual_record,
            color: Colors.white,
            size: isPlaying ? 32 : 24,
          ),
        ),
      ),
    );
  }
}

/// Bouton Historique/Stop
class HistoryStopButton extends StatelessWidget {
  final bool isRecordingMode; // true = afficher Stop, false = afficher Historique
  final VoidCallback onPressed;
  final bool enabled;

  const HistoryStopButton({
    super.key,
    required this.isRecordingMode,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled
                ? (isRecordingMode ? Colors.grey.shade800 : AppColors.primary)
                : Colors.grey.shade400,
            boxShadow: enabled ? [
              BoxShadow(
                color: (isRecordingMode ? Colors.grey.shade800 : AppColors.primary)
                    .withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ] : null,
          ),
          child: Icon(
            isRecordingMode ? Icons.stop : Icons.list,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}