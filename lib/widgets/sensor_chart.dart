/// Widgets de visualisation des données de capteurs
library;

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/differential_decoder.dart';
import '../models/sensor_data.dart';
import '../theme/app_theme.dart';

/// Graphique linéaire pour le gyroscope
class GyroChart extends StatelessWidget {
  final List<GyroData> data;
  final int maxPoints;
  final double height;
  final String title;
  final Color xColor;
  final Color yColor;
  final Color zColor;

  const GyroChart({
    super.key,
    required this.data,
    this.maxPoints = 50,
    this.height = 150,
    this.title = 'Gyroscope',
    this.xColor = AppColors.chartRed,
    this.yColor = AppColors.chartGreen,
    this.zColor = AppColors.chartBlue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayData = data.length > maxPoints
        ? data.sublist(data.length - maxPoints)
        : data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const Spacer(),
            _buildLegend('X', xColor),
            const SizedBox(width: AppSpacing.sm),
            _buildLegend('Y', yColor),
            const SizedBox(width: AppSpacing.sm),
            _buildLegend('Z', zColor),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: displayData.isEmpty
              ? Center(
                  child: Text(
                    'En attente de données...',
                    style: theme.textTheme.bodySmall,
                  ),
                )
              : LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: theme.dividerColor,
                        strokeWidth: 0.5,
                      ),
                    ),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      _buildLine(
                        displayData
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value.x))
                            .toList(),
                        xColor,
                      ),
                      _buildLine(
                        displayData
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value.y))
                            .toList(),
                        yColor,
                      ),
                      _buildLine(
                        displayData
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value.z))
                            .toList(),
                        zColor,
                      ),
                    ],
                    lineTouchData: const LineTouchData(enabled: false),
                  ),
                  duration: Duration.zero,
                ),
        ),
      ],
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );
  }
}

class AccelChart extends StatelessWidget {
  final List<AccelData> data;
  final int maxPoints;
  final double height;
  final String title;
  final Color xColor;
  final Color yColor;
  final Color zColor;

  const AccelChart({
    super.key,
    required this.data,
    this.maxPoints = 50,
    this.height = 150,
    this.title = 'Accéléromètre',
    this.xColor = AppColors.chartYellow,
    this.yColor = AppColors.chartPurple,
    this.zColor = AppColors.chartCyan,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayData = data.length > maxPoints
        ? data.sublist(data.length - maxPoints)
        : data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const Spacer(),
            _buildLegend('X', xColor),
            const SizedBox(width: AppSpacing.sm),
            _buildLegend('Y', yColor),
            const SizedBox(width: AppSpacing.sm),
            _buildLegend('Z', zColor),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: displayData.isEmpty
              ? Center(
            child: Text(
              'En attente de données...',
              style: theme.textTheme.bodySmall,
            ),
          )
              : LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 1,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.dividerColor,
                  strokeWidth: 0.5,
                ),
              ),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                _buildLine(
                  displayData
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.x))
                      .toList(),
                  xColor,
                ),
                _buildLine(
                  displayData
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.y))
                      .toList(),
                  yColor,
                ),
                _buildLine(
                  displayData
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.z))
                      .toList(),
                  zColor,
                ),
              ],
              lineTouchData: const LineTouchData(enabled: false),
            ),
            duration: Duration.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );
  }
}
/// Barres pour les capteurs flex
class FlexSensorBars extends StatelessWidget {
  final List<int> values;
  final double height;
  final String title;
  final Color color;
  final int maxValue;
  final List<String> fingerLabels;

  const FlexSensorBars({
    super.key,
    required this.values,
    this.height = 100,
    this.title = 'Capteurs Flex',
    this.color = AppColors.primary,
    this.maxValue = 1023,
    this.fingerLabels = const ['Pouce', 'Index', 'Majeur', 'Annul.', 'Auric.'],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayValues = values.isEmpty ? List.filled(5, 0) : values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
              displayValues.length.clamp(0, 5),
              (index) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        displayValues[index].toString(),
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: _FlexBar(
                          value: displayValues[index] / maxValue,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fingerLabels[index],
                        style: theme.textTheme.labelSmall?.copyWith(fontSize: 8),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FlexBar extends StatelessWidget {
  final double value;
  final Color color;

  const _FlexBar({
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final barHeight = constraints.maxHeight * value.clamp(0.0, 1.0);
        return Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: double.infinity,
            height: barHeight,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  color,
                  color.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Card pour afficher les données d'une main
class HandDataCard extends StatelessWidget {
  final HandData data;
  final String handName;
  final Color color;
  final List<GyroData> gyroHistory;

  const HandDataCard({
    super.key,
    required this.data,
    required this.handName,
    required this.color,
    this.gyroHistory = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  handName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (gyroHistory.isNotEmpty)
              GyroChart(
                data: gyroHistory,
                title: 'Gyroscope',
                height: 120,
              )
            else
              _buildGyroValues(context),
            const SizedBox(height: AppSpacing.lg),
            FlexSensorBars(
              values: data.flexSensors,
              title: 'Capteurs Flex',
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGyroValues(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gyroscope', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildAxisValue('X', data.gyro.x, AppColors.chartRed),
            _buildAxisValue('Y', data.gyro.y, AppColors.chartGreen),
            _buildAxisValue('Z', data.gyro.z, AppColors.chartBlue),
          ],
        ),
      ],
    );
  }

  Widget _buildAxisValue(String axis, double value, Color color) {
    return Column(
      children: [
        Text(
          axis,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}


/// Barres pour les angles d'Euler (style identique aux capteurs flex)
/// Barres pour les angles d'Euler (style identique aux capteurs flex)
/// Barres pour les angles d'Euler (style identique aux capteurs flex)
class EulerChart extends StatelessWidget {
  final List<EulerData> data;
  final double height;
  final String title;
  final Color color;
  final List<String> angleLabels;

  const EulerChart({
    super.key,
    required this.data,
    this.height = 100,
    this.title = 'Angles d\'Euler',
    this.color = AppColors.primary,
    this.angleLabels = const ['Yaw', 'Pitch', 'Roll'],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Prendre la dernière valeur ou des zéros
    final currentData = data.isNotEmpty ? data.last : EulerData(yaw: 0, pitch: 0, roll: 0);
    final values = [currentData.yaw, currentData.pitch, currentData.roll];
    final colors = [AppColors.chartYellow, AppColors.chartPurple, AppColors.chartCyan];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
              3,
                  (index) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${values[index].toStringAsFixed(1)}°',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: _EulerBar(
                          value: values[index],
                          color: colors[index],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        angleLabels[index],
                        style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Barre pour un angle d'Euler individuel (-180° à +180°)
class _EulerBar extends StatelessWidget {
  final double value;
  final Color color;

  const _EulerBar({
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Normaliser l'angle de -180/+180 vers 0/1
        // 0° = milieu, -180° = bas, +180° = haut
        final normalizedValue = (value + 180) / 360;
        final clampedValue = normalizedValue.clamp(0.0, 1.0);
        final barHeight = constraints.maxHeight * clampedValue;

        // Ligne de référence au milieu (0°)
        final zeroLinePosition = constraints.maxHeight * 0.5;

        return Stack(
          children: [
            // Ligne de référence à 0°
            Positioned(
              bottom: zeroLinePosition - 1,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            // Barre d'angle
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: double.infinity,
                height: barHeight,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.8),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      color.withOpacity(0.6),
                      color,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}