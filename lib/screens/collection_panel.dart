/// Panel de collecte et annotation des échantillons
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../widgets/record_button.dart';
import '../theme/app_theme.dart';

import '../widgets/recorder_controls.dart';
import '../widgets/save_label_modal.dart';

/// Panel de contrôle pour la collecte d'échantillons
class CollectionPanel extends StatefulWidget {
  const CollectionPanel({super.key});

  @override
  State<CollectionPanel> createState() => _CollectionPanelState();
}

class _CollectionPanelState extends State<CollectionPanel> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<CollectionProvider, ConnectionProvider>(
      builder: (context, collection, connection, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: AppSpacing.lg),
                _buildRecordingSection(context, collection, connection),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.gesture, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Collecte de données',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ],
    );
  }



  Widget _buildRecordingSection(
      BuildContext context,
      CollectionProvider collection,
      ConnectionProvider connection,
      ) {
    final isRecordingMode = collection.isRecording || collection.state == CollectionState.paused;

    return Column(
      children: [
        // REMPLACER SampleProgressIndicator par SampleCounter
        SampleCounter(
          count: collection.collectedSampleCount,
        ),
        const SizedBox(height: AppSpacing.xl),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RecordPlayPauseButton(
              isPlaying: collection.isRecording,
              enabled: connection.isConnected && !collection.isStopped,
              onPressed: () {
                if (collection.isRecording) {
                  collection.pauseRecording();
                } else {
                  collection.startRecording();
                }
              },
            ),
            const SizedBox(width: AppSpacing.xxl),

            HistoryStopButton(
              isRecordingMode: isRecordingMode,
              enabled: isRecordingMode || collection.canSaveNow,
              onPressed: () {
                if (isRecordingMode) {
                  collection.stopAndPrepare();
                  _showSaveModal(context, collection);
                } else {
                  DefaultTabController.of(context)!.animateTo(2);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        Text(
          _getStateLabel(collection.state),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _getStateColor(collection.state),
            fontWeight: FontWeight.w500,
          ),
        ),


        if (collection.isRecording) ...[
          const SizedBox(height: AppSpacing.md),
          _buildRecordingInfo(context, collection),
        ],

// NOUVEAU : Bouton Reset (visible quand pas en recording et qu'il y a des échantillons OU données en cours)
    if (!collection.isRecording &&
    (collection.collectedSampleCount > 0 || collection.currentPointCount > 0) &&
    collection.state != CollectionState.stopped) ...[
    const SizedBox(height: AppSpacing.lg),
    OutlinedButton.icon(
    onPressed: () => _showResetDialog(context, collection),
    icon: const Icon(Icons.refresh),
    label: Text(
    collection.collectedSampleCount > 0
    ? 'Réinitialiser'
        : 'Annuler l\'enregistrement en cours'
    ),
    style: OutlinedButton.styleFrom(
    foregroundColor: Colors.blueAccent,
    side: const BorderSide(color: Colors.blueAccent),
    ),
    ),
    ],
        ],
    );
  }


  Future<void> _showResetDialog(
      BuildContext context,
      CollectionProvider collection,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réinitialiser la collecte?'),
        content: Text(
          'Vous avez ${collection.collectedSampleCount} échantillon(s) non sauvegardé(s). '
              'Cette action supprimera tous les échantillons en cours.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      collection.reset();
    }
  }
  Widget _buildRecordingInfo(BuildContext context, CollectionProvider collection) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Text(
                'Points capturés',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                '${collection.currentPointCount}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                'Durée',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              StreamBuilder(
                stream: Stream.periodic(const Duration(milliseconds: 100)),
                builder: (context, snapshot) {
                  final durationMs = collection.currentRecordingDurationMs;
                  return Text(
                    '${(durationMs / 1000).toStringAsFixed(1)}s',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showSaveModal(
      BuildContext context,
      CollectionProvider collection,
      ) async {
    final label = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SaveLabelModal(
        sampleCount: collection.collectedSampleCount,
        pointCount: collection.currentPointCount,
      ),
    );

    if (label != null && mounted) {
      final gestureLabel = collection.createGestureLabel(label);
      final db = context.read<DatabaseProvider>();

      final success = await db.saveGestureLabel(gestureLabel);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Label "$label" enregistré avec ${gestureLabel.sampleCount} échantillon(s)'),
              backgroundColor: AppColors.success,
            ),
          );
          collection.reset();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(db.lastError ?? 'Erreur lors de l\'enregistrement'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } else if (mounted) {
      collection.setState(CollectionState.paused);
    }
  }

  String _getStateLabel(CollectionState state) {
    switch (state) {
      case CollectionState.idle:
        return 'Prêt à enregistrer';
      case CollectionState.recording:
        return 'Enregistrement en cours...';
      case CollectionState.paused:
        return 'En pause';
      case CollectionState.stopped:
        return 'Arrêté - Sauvegarder les données';
    }
  }

  Color _getStateColor(CollectionState state) {
    switch (state) {
      case CollectionState.idle:
        return Colors.grey;
      case CollectionState.recording:
        return AppColors.error;
      case CollectionState.paused:
        return AppColors.warning;
      case CollectionState.stopped:
        return AppColors.primary;
    }
  }
}

Future<void> _showResetDialog(
    BuildContext context,
    CollectionProvider collection,
    ) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Réinitialiser ?'),
      content: Text(
        collection.collectedSampleCount > 0
            ? 'Supprimer les ${collection.collectedSampleCount} échantillon(s) non sauvegardé(s) ?'
            : 'Annuler l\'enregistrement en cours (${collection.currentPointCount} points capturés) ?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Réinitialiser'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    collection.reset();
  }
}