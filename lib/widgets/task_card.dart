import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  TaskCard({
    required this.task,
    required this.onDelete,
    required this.onToggle,
    required this.onEdit,
  });

  Color getPrioritateColor() {
    switch (task.prioritate) {
      case 'ridicat': return Color(0xFFFF3B30);
      case 'mediu': return Color(0xFFFF9500);
      case 'scazut': return Color(0xFF34C759);
      default: return Color(0xFF8E8E93);
    }
  }

  String getPrioritateLabel() {
    switch (task.prioritate) {
      case 'ridicat': return 'Ridicat';
      case 'mediu': return 'Mediu';
      case 'scazut': return 'Scăzut';
      default: return '';
    }
  }

  String? getDeadlineText() {
    if (task.deadline == null) return null;
    final now = DateTime.now();
    final diff = task.deadline!.difference(now);
    final String data =
        '${task.deadline!.day.toString().padLeft(2, '0')}/${task.deadline!.month.toString().padLeft(2, '0')} ${task.deadline!.hour.toString().padLeft(2, '0')}:${task.deadline!.minute.toString().padLeft(2, '0')}';
    if (diff.isNegative) return 'Expirat · $data';
    if (diff.inHours < 24) return 'Azi · $data';
    return data;
  }

  @override
  Widget build(BuildContext context) {
    final deadlineText = getDeadlineText();
    final isExpired = task.deadline != null && task.deadline!.isBefore(DateTime.now());

    return Dismissible(
      key: Key(task.titlu + task.dataCreare.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        decoration: BoxDecoration(
          color: Color(0xFFFF3B30),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(CupertinoIcons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onToggle,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.esteCompletat ? Color(0xFF34C759) : Colors.transparent,
                      border: Border.all(
                        color: task.esteCompletat ? Color(0xFF34C759) : Color(0xFFD1D1D6),
                        width: 2,
                      ),
                    ),
                    child: task.esteCompletat
                        ? Icon(CupertinoIcons.checkmark, color: Colors.white, size: 14)
                        : null,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.titlu,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          decoration: task.esteCompletat ? TextDecoration.lineThrough : null,
                          color: task.esteCompletat ? Color(0xFF8E8E93) : Colors.black,
                          letterSpacing: -0.3,
                        ),
                      ),
                      if (task.descriere.isNotEmpty) ...[
                        SizedBox(height: 2),
                        Text(
                          task.descriere,
                          style: TextStyle(fontSize: 13, color: Color(0xFF8E8E93)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: getPrioritateColor().withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              getPrioritateLabel(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: getPrioritateColor(),
                              ),
                            ),
                          ),
                          if (deadlineText != null) ...[
                            SizedBox(width: 8),
                            Icon(
                              CupertinoIcons.clock,
                              size: 11,
                              color: isExpired ? Color(0xFFFF3B30) : Color(0xFF8E8E93),
                            ),
                            SizedBox(width: 3),
                            Text(
                              deadlineText,
                              style: TextStyle(
                                fontSize: 11,
                                color: isExpired ? Color(0xFFFF3B30) : Color(0xFF8E8E93),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(CupertinoIcons.chevron_right, size: 14, color: Color(0xFFD1D1D6)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}