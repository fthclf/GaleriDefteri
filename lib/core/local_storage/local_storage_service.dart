import 'package:hive_flutter/hive_flutter.dart';
import 'hive_models.dart';

class LocalStorageService {
  static const String _vehiclesBoxName = 'vehicles';
  static const String _customersBoxName = 'customers';
  static const String _meetingsBoxName = 'meetings';
  static const String _syncQueueBoxName = 'sync_queue';

  static Box<LocalVehicle>? _vehiclesBox;
  static Box<LocalCustomer>? _customersBox;
  static Box<LocalMeeting>? _meetingsBox;
  static Box<Map>? _syncQueueBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(LocalVehicleAdapter());
    Hive.registerAdapter(LocalExpenseAdapter());
    Hive.registerAdapter(LocalCustomerAdapter());
    Hive.registerAdapter(LocalMeetingAdapter());

    // Open boxes
    _vehiclesBox = await Hive.openBox<LocalVehicle>(_vehiclesBoxName);
    _customersBox = await Hive.openBox<LocalCustomer>(_customersBoxName);
    _meetingsBox = await Hive.openBox<LocalMeeting>(_meetingsBoxName);
    _syncQueueBox = await Hive.openBox<Map>(_syncQueueBoxName);
  }

  static Box<LocalVehicle> get vehiclesBox {
    if (_vehiclesBox == null || !_vehiclesBox!.isOpen) {
      throw Exception('Vehicles box is not initialized');
    }
    return _vehiclesBox!;
  }

  static Box<LocalCustomer> get customersBox {
    if (_customersBox == null || !_customersBox!.isOpen) {
      throw Exception('Customers box is not initialized');
    }
    return _customersBox!;
  }

  static Box<LocalMeeting> get meetingsBox {
    if (_meetingsBox == null || !_meetingsBox!.isOpen) {
      throw Exception('Meetings box is not initialized');
    }
    return _meetingsBox!;
  }

  static Box<Map> get syncQueueBox {
    if (_syncQueueBox == null || !_syncQueueBox!.isOpen) {
      throw Exception('Sync queue box is not initialized');
    }
    return _syncQueueBox!;
  }

  static Future<void> clearAll() async {
    await _vehiclesBox?.clear();
    await _customersBox?.clear();
    await _meetingsBox?.clear();
    await _syncQueueBox?.clear();
  }

  static Future<void> close() async {
    await _vehiclesBox?.close();
    await _customersBox?.close();
    await _meetingsBox?.close();
    await _syncQueueBox?.close();
  }

  // Sync queue operations
  static Future<void> addToSyncQueue(String operation, String entityType, String entityId, Map<String, dynamic> data) async {
    final syncItem = {
      'operation': operation, // 'create', 'update', 'delete'
      'entityType': entityType, // 'vehicle', 'customer', 'meeting'
      'entityId': entityId,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    await syncQueueBox.add(syncItem);
  }

  static List<Map> getSyncQueue() {
    return syncQueueBox.values.toList();
  }

  static Future<void> removeSyncQueueItem(int index) async {
    await syncQueueBox.deleteAt(index);
  }

  static Future<void> clearSyncQueue() async {
    await syncQueueBox.clear();
  }
}