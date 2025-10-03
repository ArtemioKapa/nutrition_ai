import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/meal_plan.dart';
import '../utils/constants.dart';

class NutritionProgressCard extends StatelessWidget {
  final NutritionInfo current;
  final NutritionTargets targets;

  const NutritionProgressCard({
    Key? key,
    required this.current,
    required this.targets,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: Color(AppConstants.primaryColor),
                  size: 24,
                ),
                SizedBox(width: 8),
                Text(
                  'Прогресс по КБЖУ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            
            // Калории
            _buildNutrientProgress(
              label: 'Калории',
              current: current.calories,
              target: targets.calories,
              unit: 'ккал',
              color: Colors.red,
              icon: Icons.local_fire_department,
            ),
            SizedBox(height: 16),
            
            // Белки, жиры, углеводы в ряд
            Row(
              children: [
                Expanded(
                  child: _buildMacroProgress(
                    label: 'Белки',
                    current: current.protein,
                    target: targets.protein,
                    unit: 'г',
                    color: Colors.blue,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildMacroProgress(
                    label: 'Жиры',
                    current: current.fats,
                    target: targets.fats,
                    unit: 'г',
                    color: Colors.orange,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildMacroProgress(
                    label: 'Углеводы',
                    current: current.carbs,
                    target: targets.carbs,
                    unit: 'г',
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Общий прогресс дня
            _buildDayProgress(),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientProgress({
    required String label,
    required double current,
    required double target,
    required String unit,
    required Color color,
    required IconData icon,
  }) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).round();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Spacer(),
            Text(
              '${current.round()} / ${target.round()} $unit',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        Text(
          '$percentage%',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroProgress({
    required String label,
    required double current,
    required double target,
    required String unit,
    required Color color,
  }) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).round();
    
    return Column(
      children: [
        // Исправленный круговой прогресс с правильным центрированием
        SizedBox(
          width: 70,
          height: 70,
          child: Stack(
            alignment: Alignment.center, // Добавляем выравнивание по центру
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 6,
                  valueColor: AlwaysStoppedAnimation(color.withOpacity(0.2)),
                  backgroundColor: Colors.transparent,
                ),
              ),
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  valueColor: AlwaysStoppedAnimation(color),
                  backgroundColor: Colors.transparent,
                ),
              ),
              // Центрированный текст
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        SizedBox(height: 2),
        Text(
          '${current.round()}/${target.round()}$unit',
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDayProgress() {
    // Средний прогресс по всем макронутриентам
    final avgProgress = (
      (current.calories / targets.calories) +
      (current.protein / targets.protein) +
      (current.fats / targets.fats) +
      (current.carbs / targets.carbs)
    ) / 4;
    
    final clampedProgress = avgProgress.clamp(0.0, 1.0);
    final percentage = (clampedProgress * 100).round();
    
    Color progressColor;
    String statusText;
    IconData statusIcon;
    
    if (percentage < 50) {
      progressColor = Colors.red;
      statusText = 'Нужно больше калорий';
      statusIcon = Icons.trending_down;
    } else if (percentage < 80) {
      progressColor = Colors.orange;
      statusText = 'Хороший прогресс';
      statusIcon = Icons.trending_up;
    } else if (percentage <= 100) {
      progressColor = Colors.green;
      statusText = 'Отличный результат!';
      statusIcon = Icons.check_circle;
    } else {
      progressColor = Colors.red;
      statusText = 'Превышение нормы';
      statusIcon = Icons.warning;
    }
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: progressColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: progressColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: progressColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              statusIcon,
              color: progressColor,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Прогресс дня: $percentage%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13,
                    color: progressColor,
                  ),
                ),
              ],
            ),
          ),
          // Мини круговой индикатор общего прогресса
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation(progressColor.withOpacity(0.3)),
                    backgroundColor: Colors.transparent,
                  ),
                ),
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    value: clampedProgress,
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation(progressColor),
                    backgroundColor: Colors.transparent,
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  child: Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: progressColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}