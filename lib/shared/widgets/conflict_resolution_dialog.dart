import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ConflictResolutionDialog extends StatefulWidget {
  final String entityType;
  final String entityName;
  final Map<String, dynamic> localData;
  final Map<String, dynamic> remoteData;
  final Function(ConflictResolution) onResolution;

  const ConflictResolutionDialog({
    super.key,
    required this.entityType,
    required this.entityName,
    required this.localData,
    required this.remoteData,
    required this.onResolution,
  });

  @override
  State<ConflictResolutionDialog> createState() => _ConflictResolutionDialogState();
}

class _ConflictResolutionDialogState extends State<ConflictResolutionDialog> {
  ConflictResolution? _selectedResolution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.merge_type,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Veri Çakışması',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_getEntityTypeText(widget.entityType)} "${widget.entityName}" için farklı versiyonlar bulundu:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            
            // Local version
            _buildVersionCard(
              title: 'Yerel Versiyon',
              subtitle: 'Bu cihazda yapılan değişiklikler',
              data: widget.localData,
              isSelected: _selectedResolution == ConflictResolution.useLocal,
              onTap: () => setState(() => _selectedResolution = ConflictResolution.useLocal),
            ),
            
            const SizedBox(height: 12),
            
            // Remote version
            _buildVersionCard(
              title: 'Sunucu Versiyonu',
              subtitle: 'Diğer cihazlardan gelen değişiklikler',
              data: widget.remoteData,
              isSelected: _selectedResolution == ConflictResolution.useRemote,
              onTap: () => setState(() => _selectedResolution = ConflictResolution.useRemote),
            ),
            
            const SizedBox(height: 16),
            
            // Auto-resolve option
            CheckboxListTile(
              title: const Text('Gelecekte otomatik çöz'),
              subtitle: const Text('En son değişikliği her zaman kullan'),
              value: _selectedResolution == ConflictResolution.autoResolve,
              onChanged: (value) {
                if (value == true) {
                  setState(() => _selectedResolution = ConflictResolution.autoResolve);
                }
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: _selectedResolution != null
              ? () {
                  widget.onResolution(_selectedResolution!);
                  Navigator.of(context).pop();
                }
              : null,
          child: const Text('Uygula'),
        ),
      ],
    );
  }

  Widget _buildVersionCard({
    required String title,
    required String subtitle,
    required Map<String, dynamic> data,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? theme.colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Radio<bool>(
                    value: true,
                    groupValue: isSelected,
                    onChanged: (_) => onTap(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? theme.colorScheme.onPrimaryContainer : null,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected 
                                ? theme.colorScheme.onPrimaryContainer.withOpacity(0.7)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildDataPreview(data, isSelected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataPreview(Map<String, dynamic> data, bool isSelected) {
    final theme = Theme.of(context);
    final updatedAt = data['updatedAt'] as int?;
    final dateText = updatedAt != null 
        ? DateFormat('dd.MM.yyyy HH:mm').format(DateTime.fromMillisecondsSinceEpoch(updatedAt))
        : 'Bilinmiyor';
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isSelected 
            ? theme.colorScheme.surface.withOpacity(0.5)
            : theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Son güncelleme: $dateText',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          ..._buildKeyValuePairs(data, theme),
        ],
      ),
    );
  }

  List<Widget> _buildKeyValuePairs(Map<String, dynamic> data, ThemeData theme) {
    final importantKeys = _getImportantKeys(widget.entityType);
    final widgets = <Widget>[];
    
    for (final key in importantKeys) {
      if (data.containsKey(key)) {
        final value = data[key];
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: [
                Text(
                  '${_getKeyDisplayName(key)}: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: Text(
                    _formatValue(value),
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    
    return widgets;
  }

  List<String> _getImportantKeys(String entityType) {
    switch (entityType) {
      case 'vehicle':
        return ['plaka', 'marka', 'model', 'alisFiyati', 'satisFiyati', 'durum'];
      case 'customer':
        return ['ad', 'telefon'];
      case 'meeting':
        return ['gorusmeTarihi', 'notlar'];
      default:
        return [];
    }
  }

  String _getKeyDisplayName(String key) {
    switch (key) {
      case 'plaka':
        return 'Plaka';
      case 'marka':
        return 'Marka';
      case 'model':
        return 'Model';
      case 'alisFiyati':
        return 'Alış Fiyatı';
      case 'satisFiyati':
        return 'Satış Fiyatı';
      case 'durum':
        return 'Durum';
      case 'ad':
        return 'Ad';
      case 'telefon':
        return 'Telefon';
      case 'gorusmeTarihi':
        return 'Görüşme Tarihi';
      case 'notlar':
        return 'Notlar';
      default:
        return key;
    }
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'Boş';
    if (value is double) return '${value.toStringAsFixed(2)} TL';
    if (value is DateTime) return DateFormat('dd.MM.yyyy HH:mm').format(value);
    return value.toString();
  }

  String _getEntityTypeText(String entityType) {
    switch (entityType) {
      case 'vehicle':
        return 'Araç';
      case 'customer':
        return 'Müşteri';
      case 'meeting':
        return 'Görüşme';
      default:
        return entityType;
    }
  }
}

enum ConflictResolution {
  useLocal,
  useRemote,
  autoResolve,
}

/// Helper function to show conflict resolution dialog
Future<ConflictResolution?> showConflictResolutionDialog({
  required BuildContext context,
  required String entityType,
  required String entityName,
  required Map<String, dynamic> localData,
  required Map<String, dynamic> remoteData,
}) {
  return showDialog<ConflictResolution>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ConflictResolutionDialog(
      entityType: entityType,
      entityName: entityName,
      localData: localData,
      remoteData: remoteData,
      onResolution: (resolution) => Navigator.of(context).pop(resolution),
    ),
  );
}