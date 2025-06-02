import 'package:flutter/material.dart';

class UsageChart extends StatelessWidget {
  final List<Duration> weeklyUsage;

  const UsageChart({
    super.key,
    required this.weeklyUsage,
  });

  @override
  Widget build(BuildContext context) {
    final maxUsage = weeklyUsage.isNotEmpty 
        ? weeklyUsage.reduce((a, b) => a.inMinutes > b.inMinutes ? a : b)
        : const Duration(hours: 1);
    
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final barWidth = (availableWidth - 48) / 7; // 48 for spacing
        
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: availableWidth < 300 ? 300 : availableWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final usage = index < weeklyUsage.length ? weeklyUsage[index] : Duration.zero;
                final height = maxUsage.inMinutes > 0 
                    ? (usage.inMinutes / maxUsage.inMinutes * 120).clamp(8.0, 120.0)
                    : 8.0;
                
                return Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        constraints: const BoxConstraints(minHeight: 20),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _formatDuration(usage),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: barWidth.clamp(20.0, 35.0),
                        height: height,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getBarColor(usage).withOpacity(0.7),
                              _getBarColor(usage),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: _getBarColor(usage).withOpacity(0.3),
                              spreadRadius: 1,
                              blurRadius: 3,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        days[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Color _getBarColor(Duration usage) {
    if (usage.inHours >= 3) return Colors.red;
    if (usage.inHours >= 2) return Colors.orange;
    return Colors.green;
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h';
    }
    return '${minutes}m';
  }
}
