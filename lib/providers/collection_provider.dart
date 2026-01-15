/// Provider pour la gestion de la collecte d'échantillons
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../models/differential_decoder.dart';
import '../services/services.dart';

/// États de la collecte
enum CollectionState {
  idle,      // En attente
  recording, // Enregistrement en cours
  paused,    // Pause (peut reprendre)
  stopped,   // Arrêt définitif (attend sauvegarde)
}

/// Provider gérant la collecte de données gestuelles
class CollectionProvider extends ChangeNotifier {
  final WebSocketService _wsService;

  static const Duration _dataNotifyInterval = Duration(milliseconds: 100);

  // Configuration
  int _targetSampleCount = 5;

  // État de collecte
  CollectionState _state = CollectionState.idle;
  int _currentSampleIndex = 0;

  // Échantillons collectés
  final List<GestureSample> _samples = [];

  // Données du sample en cours
  final List<DataPoint> _currentDataPoints = [];
  DateTime? _recordingStartTime;
  StreamSubscription<WebSocketEvent>? _dataSubscription;
  StreamSubscription<DecodedPacket>? _binarySubscription;
  Timer? _dataNotifyTimer;
  DateTime _lastDataNotify = DateTime.fromMillisecondsSinceEpoch(0);

  // Label actuel
  String _currentLabel = '';
  bool _continueWithSameLabel = false;

  // Getters
  int get targetSampleCount => _targetSampleCount;
  CollectionState get state => _state;
  int get currentSampleIndex => _currentSampleIndex;
  int get collectedSampleCount => _samples.length;
  List<GestureSample> get samples => List.unmodifiable(_samples);
  String get currentLabel => _currentLabel;
  bool get continueWithSameLabel => _continueWithSameLabel;

  bool get isRecording => _state == CollectionState.recording;

  bool get canStartRecording =>
      _state == CollectionState.idle || _state == CollectionState.paused; bool get canSave => _samples.isNotEmpty;
  bool get isStopped => _state == CollectionState.stopped;
  bool get canSaveNow => _samples.isNotEmpty || _currentDataPoints.isNotEmpty;
  /// Progression (0.0 - 1.0)
  double get progress {
    if (_targetSampleCount == 0) return 0;
    return _samples.length / _targetSampleCount;
  }

  /// Durée d'enregistrement actuelle en ms
  int get currentRecordingDurationMs {
    if (_recordingStartTime == null) return 0;
    return DateTime.now().difference(_recordingStartTime!).inMilliseconds;
  }

  /// Nombre de points capturés dans l'échantillon en cours
  int get currentPointCount => _currentDataPoints.length;

  CollectionProvider(this._wsService);

  /// Définit le nombre d'échantillons cible
  void setTargetSampleCount(int count) {
    if (count > 0 && count <= 50) {
      _targetSampleCount = count;
      notifyListeners();
    }
  }

  /// Définit le label actuel
  void setCurrentLabel(String label) {
    _currentLabel = label;
    notifyListeners();
  }

  /// Définit l'option de continuation
  void setContinueWithSameLabel(bool value) {
    _continueWithSameLabel = value;
    notifyListeners();
  }

  /// Démarre l'enregistrement d'un échantillon (Play)
  void startRecording() {
    if (!canStartRecording) return;

    _state = CollectionState.recording;

    // IMPORTANT : Toujours clear et recommencer à zéro pour chaque nouvel échantillon
    _currentDataPoints.clear();
    _recordingStartTime = DateTime.now();

    // S'abonner aux données WebSocket
    _dataSubscription = _wsService.dataStream.listen(_onDataReceived);
    _binarySubscription = _wsService.binaryDataStream.listen(_onBinaryDataReceived);

    notifyListeners();
  }


  /// Arrête l'enregistrement et sauvegarde l'échantillon actuel (usage legacy)
  void stopRecording() {
    if (!isRecording) return;

    _dataSubscription?.cancel();
    _dataSubscription = null;
    _binarySubscription?.cancel();
    _binarySubscription = null;

    // Calculer la durée
    final durationMs = currentRecordingDurationMs;

    // Créer l'échantillon si des données ont été capturées
    if (_currentDataPoints.isNotEmpty) {
      final sample = GestureSample(
        sampleId: _samples.length + 1,
        durationMs: durationMs,
        dataPoints: List.from(_currentDataPoints),
      );
      _samples.add(sample);
      _currentSampleIndex++;
      _currentDataPoints.clear();
    }

    _recordingStartTime = null;
    _state = CollectionState.paused;

    notifyListeners();
  } /// Met en pause SANS sauvegarder (peut reprendre)
  /// Met en pause ET sauvegarde l'échantillon actuel
  void pauseRecording() {
    if (!isRecording) return;

    _dataSubscription?.cancel();
    _dataSubscription = null;
    _binarySubscription?.cancel();
    _binarySubscription = null;

    // Calculer la durée
    final durationMs = currentRecordingDurationMs;

    // Sauvegarder l'échantillon actuel
    if (_currentDataPoints.isNotEmpty) {
      final sample = GestureSample(
        sampleId: _samples.length + 1,
        durationMs: durationMs,
        dataPoints: List.from(_currentDataPoints),
      );
      _samples.add(sample);
      _currentSampleIndex++;
    }

    // Clear pour le prochain échantillon
    _currentDataPoints.clear();
    _recordingStartTime = null;
    _state = CollectionState.paused;

    notifyListeners();
  }

  void setState(CollectionState newState) {
    _state = newState;
    notifyListeners();
  }

  /// Arrête définitivement et sauvegarde l'échantillon en cours
  void stopAndPrepare() {
    if (_state == CollectionState.idle || _state == CollectionState.stopped) return;

    _dataSubscription?.cancel();
    _dataSubscription = null;
    _binarySubscription?.cancel();
    _binarySubscription = null;

    // Sauvegarder l'échantillon en cours (peu importe l'état)
    if (_currentDataPoints.isNotEmpty) {
      final durationMs = _recordingStartTime != null
          ? DateTime.now().difference(_recordingStartTime!).inMilliseconds
          : 0;

      final sample = GestureSample(
        sampleId: _samples.length + 1,
        durationMs: durationMs,
        dataPoints: List.from(_currentDataPoints),
      );
      _samples.add(sample);
      _currentSampleIndex++;
      _currentDataPoints.clear();
    }

    _recordingStartTime = null;
    _state = CollectionState.stopped;

    notifyListeners();
  }

  /// Toggle recording (Play/Pause)
  void toggleRecording() {
    if (isRecording) {
      stopRecording();
    } else {
      startRecording();
    }
  }

  /// Gestion des données WebSocket reçues pendant l'enregistrement
  void _onDataReceived(WebSocketEvent event) {
    if (!isRecording) return;
    if (event.data['_binary'] == true) return;

    // Calculer le timestamp relatif
    final timestampMs = currentRecordingDurationMs;

    // Créer un DataPoint depuis les données brutes
    // Le format dépend du serveur ESP32
    final dataPoint = _parseDataPoint(event.data, timestampMs);
    if (dataPoint != null) {
      _currentDataPoints.add(dataPoint);
      _scheduleDataNotify();
    }
  }

  void _onBinaryDataReceived(DecodedPacket packet) {
    if (!isRecording) return;

    final timestampMs = currentRecordingDurationMs;
    final dataPoint = DataPoint(
      timestampMs: timestampMs,
      leftHand: HandData.fromESPState(packet.esp1),
      rightHand: HandData.fromESPState(packet.esp2),
    );
    _currentDataPoints.add(dataPoint);
    _scheduleDataNotify();
  }

  void _scheduleDataNotify() {
    if (!hasListeners) return;
    final now = DateTime.now();
    final elapsed = now.difference(_lastDataNotify);
    if (elapsed >= _dataNotifyInterval) {
      _lastDataNotify = now;
      notifyListeners();
      return;
    }
    if (_dataNotifyTimer != null) return;
    _dataNotifyTimer = Timer(_dataNotifyInterval - elapsed, () {
      _dataNotifyTimer = null;
      if (!hasListeners) return;
      _lastDataNotify = DateTime.now();
      notifyListeners();
    });
  }

  /// Parse les données brutes en DataPoint
  DataPoint? _parseDataPoint(Map<String, dynamic> data, int timestampMs) {
    try {
      // Ajouter le timestamp
      final dataWithTimestamp = Map<String, dynamic>.from(data);
      dataWithTimestamp['timestamp_ms'] = timestampMs;
      return DataPoint.fromJson(dataWithTimestamp);
    } catch (e) {
      // Tenter un format alternatif si nécessaire
      try {
        return DataPoint(
          timestampMs: timestampMs,
          leftHand: _parseHandData(data, 'left') ?? HandData.empty(),
          rightHand: _parseHandData(data, 'right') ?? HandData.empty(),
        );
      } catch (_) {
        return null;
      }
    }
  }

  /// Parse les données d'une main
  HandData? _parseHandData(Map<String, dynamic> data, String prefix) {
    try {
      final handData = data['${prefix}_hand'] as Map<String, dynamic>?;
      if (handData != null) {
        return HandData.fromJson(handData);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Crée un GestureLabel à partir des échantillons collectés
  GestureLabel createGestureLabel(String label) {
    return GestureLabel(
      label: label,
      timestamp: DateTime.now(),
      sampleCount: _samples.length,
      samples: List.from(_samples),
      metadata: {
        'target_sample_count': _targetSampleCount,
        'avg_duration_ms': _samples.isEmpty
            ? 0
            : _samples.map((s) => s.durationMs).reduce((a, b) => a + b) /
                _samples.length,
        'total_data_points':
            _samples.fold<int>(0, (sum, s) => sum + s.dataPoints.length),
      },
    );
  }

  /// Réinitialise la collecte
  void reset() {
    _dataSubscription?.cancel();
    _dataSubscription = null;
    _binarySubscription?.cancel();
    _binarySubscription = null;

    _state = CollectionState.idle;
    _currentSampleIndex = 0;
    _samples.clear();
    _currentDataPoints.clear();
    _recordingStartTime = null;

    if (!_continueWithSameLabel) {
      _currentLabel = '';
    }

    notifyListeners();
  }

  /// Supprime le dernier échantillon
  void removeLastSample() {
    if (_samples.isNotEmpty) {
      _samples.removeLast();
      _currentSampleIndex = _samples.length;

      if (_state == CollectionState.stopped) {
        _state = CollectionState.paused;
      }

      notifyListeners();
    }
  }

  /// Annule l'enregistrement en cours sans sauvegarder
  void cancelCurrentRecording() {
    if (isRecording) {
      _dataSubscription?.cancel();
      _dataSubscription = null;
      _binarySubscription?.cancel();
      _binarySubscription = null;
      _currentDataPoints.clear();
      _recordingStartTime = null;
      _state = _samples.isEmpty ? CollectionState.idle : CollectionState.paused;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _dataSubscription?.cancel();
    _binarySubscription?.cancel();
    _dataNotifyTimer?.cancel();
    super.dispose();
  }
}
