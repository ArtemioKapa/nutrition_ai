import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../utils/constants.dart';

class MealCard extends StatefulWidget {
  final Meal meal;
  final VoidCallback? onTap;
  final bool showNutrition;

  const MealCard({
    Key? key,
    required this.meal,
    this.onTap,
    this.showNutrition = true,
  }) : super(key: key);

  @override
  _MealCardState createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final nutrition = widget.meal.totalNutrition;
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок приема пищи
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getMealTypeColor().withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.meal.type.emoji,
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.meal.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.meal.type.displayName,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.meal.plannedTime != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _formatTime(widget.meal.plannedTime!),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  IconButton(
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Краткая информация о питательности
              if (widget.showNutrition)
                Row(
                  children: [
                    _buildNutritionChip(
                      '${nutrition.calories.round()} ккал',
                      Colors.red,
                      Icons.local_fire_department,
                    ),
                    SizedBox(width: 8),
                    _buildNutritionChip(
                      'Б: ${nutrition.protein.round()}г',
                      Colors.blue,
                      Icons.fitness_center,
                    ),
                    SizedBox(width: 8),
                    _buildNutritionChip(
                      'Ж: ${nutrition.fats.round()}г',
                      Colors.orange,
                      Icons.opacity,
                    ),
                    SizedBox(width: 8),
                    _buildNutritionChip(
                      'У: ${nutrition.carbs.round()}г',
                      Colors.green,
                      Icons.grass,
                    ),
                  ],
                ),
              
              // Развернутая информация
              if (_isExpanded) ...[
                SizedBox(height: 16),
                Divider(),
                SizedBox(height: 8),
                
                // Список продуктов
                Text(
                  'Состав:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                
                ...widget.meal.items.map((item) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Color(AppConstants.primaryColor),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item.product.name} - ${item.amount.round()}г',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${item.nutrition.calories.round()} ккал',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )),
                
                // Инструкции по приготовлению
                if (widget.meal.instructions != null) ...[
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.restaurant, color: Colors.blue, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Рекомендации по приготовлению:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Text(
                          widget.meal.instructions!,
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Кнопки действий
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Редактировать прием пищи
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Функция в разработке')),
                          );
                        },
                        icon: Icon(Icons.edit, size: 16),
                        label: Text('Изменить'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Отметить как съеденное
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Отмечено как съеденное!')),
                          );
                        },
                        icon: Icon(Icons.check, size: 16),
                        label: Text('Съедено'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNutritionChip(String text, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getMealTypeColor() {
    switch (widget.meal.type) {
      case MealType.breakfast:
        return Colors.orange;
      case MealType.lunch:
        return Colors.blue;
      case MealType.dinner:
        return Colors.purple;
      case MealType.snack:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}