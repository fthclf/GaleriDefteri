import 'package:flutter/material.dart';

class QuickActionsCard extends StatelessWidget {
  const QuickActionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hızlı İşlemler',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _QuickActionButton(
                  icon: Icons.add_circle_outline,
                  title: 'Araç Ekle',
                  color: theme.colorScheme.primary,
                  onTap: () {
                    Navigator.of(context).pushNamed('/add-vehicle');
                  },
                ),
                _QuickActionButton(
                  icon: Icons.person_add_outlined,
                  title: 'Müşteri Ekle',
                  color: theme.colorScheme.secondary,
                  onTap: () {
                    Navigator.of(context).pushNamed('/add-customer');
                  },
                ),
                _QuickActionButton(
                  icon: Icons.search,
                  title: 'Araç Ara',
                  color: theme.colorScheme.tertiary,
                  onTap: () {
                    Navigator.of(context).pushNamed('/vehicles');
                  },
                ),
                _QuickActionButton(
                  icon: Icons.analytics_outlined,
                  title: 'Raporlar',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.of(context).pushNamed('/reports');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}