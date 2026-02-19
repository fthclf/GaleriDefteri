import 'package:flutter/material.dart';
import '../../core/constants/design_system.dart';
import '../../core/constants/app_strings.dart';
import 'mobile_button.dart';

/// Mobile-optimized stepper for multi-step workflows
class MobileStepper extends StatelessWidget {
  final int currentStep;
  final List<MobileStep> steps;
  final Function(int) onStepTapped;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onComplete;
  final String? nextButtonText;
  final String? previousButtonText;
  final String? completeButtonText;
  final bool canGoNext;
  final bool canGoPrevious;
  final bool showStepNumbers;

  const MobileStepper({
    super.key,
    required this.currentStep,
    required this.steps,
    required this.onStepTapped,
    this.onNext,
    this.onPrevious,
    this.onComplete,
    this.nextButtonText,
    this.previousButtonText,
    this.completeButtonText,
    this.canGoNext = true,
    this.canGoPrevious = true,
    this.showStepNumbers = true,
  });

  bool get isLastStep => currentStep == steps.length - 1;
  bool get isFirstStep => currentStep == 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      children: [
        // Step indicator
        if (showStepNumbers)
          Container(
            padding: const EdgeInsets.all(DesignSystem.spaceMD),
            child: Row(
              children: List.generate(steps.length, (index) {
                final isActive = index == currentStep;
                final isCompleted = index < currentStep;
                
                return Expanded(
                  child: Row(
                    children: [
                      // Step circle
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? theme.colorScheme.primary
                              : isActive
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: isCompleted
                              ? Icon(
                                  Icons.check,
                                  color: theme.colorScheme.onPrimary,
                                  size: 16,
                                )
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isActive
                                        ? theme.colorScheme.onPrimary
                                        : theme.colorScheme.onSurfaceVariant,
                                    fontSize: DesignSystem.fontSizeSM,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      
                      // Connector line
                      if (index < steps.length - 1)
                        Expanded(
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.symmetric(
                              horizontal: DesignSystem.spaceSM,
                            ),
                            color: isCompleted
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        
        // Current step content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DesignSystem.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step title
                Text(
                  steps[currentStep].title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                // Step subtitle
                if (steps[currentStep].subtitle != null) ...[
                  const SizedBox(height: DesignSystem.spaceSM),
                  Text(
                    steps[currentStep].subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                
                const SizedBox(height: DesignSystem.spaceLG),
                
                // Step content
                steps[currentStep].content,
              ],
            ),
          ),
        ),
        
        // Navigation buttons
        Container(
          padding: const EdgeInsets.all(DesignSystem.spaceMD),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outline.withOpacity(0.2),
              ),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                // Previous button
                if (!isFirstStep)
                  Expanded(
                    child: MobileButton.secondary(
                      onPressed: canGoPrevious ? onPrevious : null,
                      child: Text(previousButtonText ?? AppStrings.back),
                    ),
                  ),
                
                if (!isFirstStep) const SizedBox(width: DesignSystem.spaceMD),
                
                // Next/Complete button
                Expanded(
                  flex: isFirstStep ? 1 : 1,
                  child: MobileButton.primary(
                    onPressed: isLastStep
                        ? onComplete
                        : (canGoNext ? onNext : null),
                    child: Text(
                      isLastStep
                          ? (completeButtonText ?? AppStrings.done)
                          : (nextButtonText ?? AppStrings.next),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MobileStep {
  final String title;
  final String? subtitle;
  final Widget content;
  final bool isActive;

  const MobileStep({
    required this.title,
    this.subtitle,
    required this.content,
    this.isActive = false,
  });
}

/// Quick vehicle addition stepper (3 steps max)
class QuickVehicleAddStepper extends StatefulWidget {
  final Function(Map<String, dynamic>) onComplete;
  final VoidCallback? onCancel;

  const QuickVehicleAddStepper({
    super.key,
    required this.onComplete,
    this.onCancel,
  });

  @override
  State<QuickVehicleAddStepper> createState() => _QuickVehicleAddStepperState();
}

class _QuickVehicleAddStepperState extends State<QuickVehicleAddStepper> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _plakaController = TextEditingController();
  final _markaController = TextEditingController();
  final _modelController = TextEditingController();
  final _modelYearController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _notesController = TextEditingController();
  
  @override
  void dispose() {
    _plakaController.dispose();
    _markaController.dispose();
    _modelController.dispose();
    _modelYearController.dispose();
    _purchasePriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool _canGoNext() {
    switch (_currentStep) {
      case 0: // Basic info
        return _plakaController.text.isNotEmpty &&
               _markaController.text.isNotEmpty &&
               _modelController.text.isNotEmpty;
      case 1: // Details
        return _modelYearController.text.isNotEmpty &&
               _purchasePriceController.text.isNotEmpty;
      case 2: // Review
        return true;
      default:
        return false;
    }
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _complete() {
    if (_formKey.currentState?.validate() ?? false) {
      final vehicleData = {
        'plaka': _plakaController.text,
        'marka': _markaController.text,
        'model': _modelController.text,
        'modelYili': int.tryParse(_modelYearController.text) ?? DateTime.now().year,
        'alisFiyati': double.tryParse(_purchasePriceController.text.replaceAll(',', '')) ?? 0.0,
        'notlar': _notesController.text.isEmpty ? null : _notesController.text,
        'alisTarihi': DateTime.now(),
        'durum': 'stokta',
      };
      
      widget.onComplete(vehicleData);
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      MobileStep(
        title: 'Temel Bilgiler',
        subtitle: 'Araç plaka, marka ve model bilgileri',
        content: _buildBasicInfoStep(),
      ),
      MobileStep(
        title: 'Detaylar',
        subtitle: 'Model yılı ve alış fiyatı',
        content: _buildDetailsStep(),
      ),
      MobileStep(
        title: 'Önizleme',
        subtitle: 'Bilgileri kontrol et ve kaydet',
        content: _buildReviewStep(),
      ),
    ];

    return Form(
      key: _formKey,
      child: MobileStepper(
        currentStep: _currentStep,
        steps: steps,
        onStepTapped: (step) {
          // Allow going back to previous steps
          if (step < _currentStep) {
            setState(() {
              _currentStep = step;
            });
          }
        },
        onNext: _nextStep,
        onPrevious: _previousStep,
        onComplete: _complete,
        canGoNext: _canGoNext(),
        nextButtonText: AppStrings.next,
        previousButtonText: AppStrings.back,
        completeButtonText: AppStrings.save,
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return Column(
      children: [
        TextFormField(
          controller: _plakaController,
          decoration: const InputDecoration(
            labelText: AppStrings.plaka,
            hintText: AppStrings.plakaHint,
            prefixIcon: Icon(Icons.directions_car),
          ),
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.requiredField;
            }
            return null;
          },
        ),
        const SizedBox(height: DesignSystem.spaceMD),
        TextFormField(
          controller: _markaController,
          decoration: const InputDecoration(
            labelText: AppStrings.marka,
            hintText: AppStrings.markaHint,
            prefixIcon: Icon(Icons.branding_watermark),
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.requiredField;
            }
            return null;
          },
        ),
        const SizedBox(height: DesignSystem.spaceMD),
        TextFormField(
          controller: _modelController,
          decoration: const InputDecoration(
            labelText: AppStrings.model,
            hintText: AppStrings.modelHint,
            prefixIcon: Icon(Icons.model_training),
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.requiredField;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDetailsStep() {
    return Column(
      children: [
        TextFormField(
          controller: _modelYearController,
          decoration: const InputDecoration(
            labelText: AppStrings.modelYear,
            hintText: AppStrings.modelYearHint,
            prefixIcon: Icon(Icons.calendar_today),
          ),
          keyboardType: TextInputType.number,
          maxLength: 4,
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.requiredField;
            }
            final year = int.tryParse(value);
            if (year == null || year < 1900 || year > DateTime.now().year + 1) {
              return AppStrings.invalidFormat;
            }
            return null;
          },
        ),
        const SizedBox(height: DesignSystem.spaceMD),
        TextFormField(
          controller: _purchasePriceController,
          decoration: const InputDecoration(
            labelText: AppStrings.purchasePrice,
            hintText: AppStrings.purchasePriceHint,
            prefixIcon: Icon(Icons.attach_money),
            suffixText: '₺',
          ),
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.requiredField;
            }
            final price = double.tryParse(value.replaceAll(',', ''));
            if (price == null || price <= 0) {
              return AppStrings.invalidFormat;
            }
            return null;
          },
        ),
        const SizedBox(height: DesignSystem.spaceMD),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: AppStrings.notes,
            hintText: AppStrings.notesHint,
            prefixIcon: Icon(Icons.note),
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _buildReviewStep() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Araç bilgilerini kontrol edin:',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: DesignSystem.spaceLG),
        
        _buildReviewItem('Plaka', _plakaController.text),
        _buildReviewItem('Marka', _markaController.text),
        _buildReviewItem('Model', _modelController.text),
        _buildReviewItem('Model Yılı', _modelYearController.text),
        _buildReviewItem('Alış Fiyatı', '${_purchasePriceController.text} ₺'),
        
        if (_notesController.text.isNotEmpty)
          _buildReviewItem('Notlar', _notesController.text),
        
        const SizedBox(height: DesignSystem.spaceLG),
        
        Container(
          padding: const EdgeInsets.all(DesignSystem.spaceMD),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: DesignSystem.spaceSM),
              Expanded(
                child: Text(
                  'Araç otomatik olarak "Stokta" durumunda kaydedilecek.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewItem(String label, String value) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignSystem.spaceSM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}