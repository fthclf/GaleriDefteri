import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vehicle_providers.dart';
import '../../domain/entities/vehicle.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../shared/widgets/loading_widget.dart';

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plakaController = TextEditingController();
  final _markaController = TextEditingController();
  final _modelController = TextEditingController();
  final _modelYiliController = TextEditingController();
  final _alisFiyatiController = TextEditingController();
  final _satisFiyatiController = TextEditingController();
  final _notlarController = TextEditingController();
  
  bool _isLoading = false;
  VehicleStatus _selectedStatus = VehicleStatus.stokta;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _plakaController.dispose();
    _markaController.dispose();
    _modelController.dispose();
    _modelYiliController.dispose();
    _alisFiyatiController.dispose();
    _satisFiyatiController.dispose();
    _notlarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'Araç Ekle',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Required fields section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Zorunlu Bilgiler',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Plaka
                      TextFormField(
                        controller: _plakaController,
                        decoration: const InputDecoration(
                          labelText: 'Plaka *',
                          hintText: '34 ABC 123',
                          prefixIcon: Icon(Icons.confirmation_number),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Plaka gerekli';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Marka
                      TextFormField(
                        controller: _markaController,
                        decoration: const InputDecoration(
                          labelText: 'Marka *',
                          hintText: 'BMW, Mercedes, Audi...',
                          prefixIcon: Icon(Icons.branding_watermark),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Marka gerekli';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Model
                      TextFormField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'Model *',
                          hintText: '3 Serisi, C-Class, A4...',
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Model gerekli';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Model Yılı
                      TextFormField(
                        controller: _modelYiliController,
                        decoration: const InputDecoration(
                          labelText: 'Model Yılı *',
                          hintText: '2020',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Model yılı gerekli';
                          }
                          final year = int.tryParse(value);
                          if (year == null || year < 1900 || year > DateTime.now().year + 1) {
                            return 'Geçerli bir model yılı giriniz';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Alış Fiyatı
                      TextFormField(
                        controller: _alisFiyatiController,
                        decoration: const InputDecoration(
                          labelText: 'Alış Fiyatı (₺) *',
                          hintText: '250000',
                          prefixIcon: Icon(Icons.shopping_cart),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Alış fiyatı gerekli';
                          }
                          final price = double.tryParse(value);
                          if (price == null || price <= 0) {
                            return 'Geçerli bir fiyat giriniz';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Optional fields section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'İsteğe Bağlı Bilgiler',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Satış Fiyatı
                      TextFormField(
                        controller: _satisFiyatiController,
                        decoration: const InputDecoration(
                          labelText: 'Satış Fiyatı (₺)',
                          hintText: '280000',
                          prefixIcon: Icon(Icons.sell),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            final price = double.tryParse(value);
                            if (price == null || price <= 0) {
                              return 'Geçerli bir fiyat giriniz';
                            }
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Durum
                      DropdownButtonFormField<VehicleStatus>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Durum',
                          prefixIcon: Icon(Icons.info),
                        ),
                        items: VehicleStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(_getStatusText(status)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value!;
                          });
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Alış Tarihi
                      InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Alış Tarihi',
                            prefixIcon: Icon(Icons.event),
                          ),
                          child: Text(
                            '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Notlar
                      TextFormField(
                        controller: _notlarController,
                        decoration: const InputDecoration(
                          labelText: 'Notlar',
                          hintText: 'Araç hakkında notlar...',
                          prefixIcon: Icon(Icons.note),
                        ),
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Save button
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveVehicle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Aracı Kaydet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Info text
              Text(
                '* ile işaretli alanlar zorunludur',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Create vehicle object
      final vehicle = Vehicle(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        plaka: _plakaController.text.trim().toUpperCase(),
        marka: _markaController.text.trim(),
        model: _modelController.text.trim(),
        modelYili: int.parse(_modelYiliController.text.trim()),
        alisFiyati: double.parse(_alisFiyatiController.text.trim()),
        satisFiyati: _satisFiyatiController.text.trim().isNotEmpty
            ? double.parse(_satisFiyatiController.text.trim())
            : null,
        masraflar: [],
        alisTarihi: _selectedDate,
        durum: _selectedStatus,
        notlar: _notlarController.text.trim().isNotEmpty
            ? _notlarController.text.trim()
            : null,
        fotograflar: [],
        galleryId: 'temp-gallery-id', // TODO: Get from auth
      );

      // Validate business rules
      Vehicle.validateRequired(
        plaka: vehicle.plaka,
        marka: vehicle.marka,
        model: vehicle.model,
        modelYili: vehicle.modelYili,
        alisFiyati: vehicle.alisFiyati,
      );

      if (vehicle.durum == VehicleStatus.satildi) {
        vehicle.validateSoldStatus(vehicle.satisFiyati);
      }

      // Save vehicle
      await ref.read(vehicleNotifierProvider.notifier).addVehicle(vehicle);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${vehicle.plaka} başarıyla eklendi'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate back
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getStatusText(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.stokta:
        return 'Stokta';
      case VehicleStatus.rezerve:
        return 'Rezerve';
      case VehicleStatus.satildi:
        return 'Satıldı';
    }
  }
}