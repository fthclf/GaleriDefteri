# Design Document: Galeri Pro

## Overview

Galeri Pro is a Flutter-based mobile application designed for small to medium-sized car dealerships in Turkey. The application follows Clean Architecture principles with feature-based organization, uses Firebase as the backend infrastructure, and implements a multi-tenant SaaS model.

The system prioritizes simplicity, mobile-first UX, and real-world business needs of Turkish car dealers who currently rely on Excel sheets, notebooks, and WhatsApp for business management.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph "Mobile App (Flutter)"
        UI[Presentation Layer]
        BL[Business Logic Layer]
        DL[Data Layer]
    end
    
    subgraph "Firebase Backend"
        AUTH[Firebase Auth]
        FS[Cloud Firestore]
        CF[Cloud Functions]
        FCM[Cloud Messaging]
    end
    
    subgraph "External Services"
        SMS[SMS Provider]
    end
    
    UI --> BL
    BL --> DL
    DL --> AUTH
    DL --> FS
    DL --> CF
    AUTH --> SMS
    CF --> FCM
```

### Clean Architecture Implementation

The application follows Clean Architecture with three main layers:

1. **Presentation Layer**: Flutter widgets, state management (Riverpod), and UI logic
2. **Domain Layer**: Business logic, entities, use cases, and repository interfaces
3. **Data Layer**: Repository implementations, data sources, and external service integrations

### Feature-Based Organization

```
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   └── utils/
├── features/
│   ├── authentication/
│   ├── vehicle_management/
│   ├── customer_management/
│   ├── profit_calculation/
│   ├── stock_tracking/
│   └── reporting/
└── shared/
    ├── widgets/
    ├── models/
    └── services/
```

## Components and Interfaces

### Core Components

#### 1. Authentication System
- **Phone Authentication Service**: Handles OTP-based login
- **Session Manager**: Manages user sessions and token refresh
- **Multi-Tenant Controller**: Ensures data isolation per gallery

#### 2. Vehicle Management Module
- **Vehicle Repository**: CRUD operations for vehicle data
- **Vehicle Entity**: Core business model with validation
- **Stock Status Manager**: Handles status transitions
- **Photo Upload Service**: Image compression and storage

#### 3. Customer & Meeting Module
- **Customer Repository**: Customer data management
- **Meeting Tracker**: Links customers to vehicles and tracks interactions
- **Note Manager**: Handles meeting notes and negotiation details

#### 4. Profit Calculation Engine
- **Cost Calculator**: Computes total vehicle costs
- **Profit Analyzer**: Calculates margins and profits
- **Expense Tracker**: Manages additional vehicle expenses

#### 5. Reporting Dashboard
- **Analytics Engine**: Generates business insights
- **Report Generator**: Creates monthly summaries
- **KPI Calculator**: Computes key performance indicators

### Key Interfaces

```dart
// Repository Pattern Interfaces
abstract class VehicleRepository {
  Future<List<Vehicle>> getVehicles();
  Future<Vehicle> addVehicle(Vehicle vehicle);
  Future<Vehicle> updateVehicle(Vehicle vehicle);
  Future<void> deleteVehicle(String vehicleId);
  Stream<List<Vehicle>> watchVehicles();
}

abstract class CustomerRepository {
  Future<List<Customer>> getCustomers();
  Future<Customer> addCustomer(Customer customer);
  Future<List<Meeting>> getCustomerMeetings(String customerId);
}

abstract class AuthenticationService {
  Future<void> sendOTP(String phoneNumber);
  Future<UserCredential> verifyOTP(String phoneNumber, String otp);
  Future<void> signOut();
  Stream<User?> get authStateChanges;
}
```

## Data Models

### Core Entities

#### Vehicle Entity
```dart
class Vehicle {
  final String id;
  final String plaka;
  final String marka;
  final String model;
  final int modelYili;
  final double alisFiyati;
  final double? satisFiyati;
  final List<Expense> masraflar;
  final DateTime alisTarihi;
  final VehicleStatus durum;
  final String? notlar;
  final List<String> fotograflar;
  final String galleryId;
  
  // Business logic methods
  double get toplamMaliyet => alisFiyati + masraflar.fold(0, (sum, expense) => sum + expense.amount);
  double? get netKar => satisFiyati != null ? satisFiyati! - toplamMaliyet : null;
  int get stokYasi => durum == VehicleStatus.stokta ? DateTime.now().difference(alisTarihi).inDays : 0;
}

enum VehicleStatus { stokta, rezerve, satildi }
```

#### Customer Entity
```dart
class Customer {
  final String id;
  final String ad;
  final String telefon;
  final String galleryId;
  final DateTime olusturmaTarihi;
  final List<String> ilgilenilenAraclar;
}
```

#### Meeting Entity
```dart
class Meeting {
  final String id;
  final String customerId;
  final String vehicleId;
  final DateTime gorusmeTarihi;
  final String notlar;
  final String? pazarlikBilgisi;
  final String galleryId;
}
```

#### Expense Entity
```dart
class Expense {
  final String id;
  final String vehicleId;
  final String aciklama;
  final double amount;
  final DateTime tarih;
  final ExpenseType tur;
}

enum ExpenseType { ekspertiz, bakim, vergi, sigorta, diger }
```

### Firebase Data Structure

```
galleries/{galleryId}/
├── vehicles/{vehicleId}
├── customers/{customerId}
├── meetings/{meetingId}
├── expenses/{expenseId}
└── settings/
    └── gallery_info
```

### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Gallery isolation rule
    match /galleries/{galleryId}/{document=**} {
      allow read, write: if request.auth != null && 
        request.auth.token.phone_number in resource.data.authorizedUsers;
    }
  }
}
```

## State Management with Riverpod

### Provider Architecture
```dart
// Vehicle Providers
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return FirebaseVehicleRepository();
});

final vehiclesProvider = StreamProvider<List<Vehicle>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return repository.watchVehicles();
});

final vehicleNotifierProvider = StateNotifierProvider<VehicleNotifier, AsyncValue<List<Vehicle>>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return VehicleNotifier(repository);
});

// Profit Calculation Providers
final profitCalculatorProvider = Provider<ProfitCalculator>((ref) {
  return ProfitCalculator();
});

final vehicleProfitProvider = Provider.family<double?, String>((ref, vehicleId) {
  final vehicles = ref.watch(vehiclesProvider);
  return vehicles.when(
    data: (vehicleList) {
      final vehicle = vehicleList.firstWhere((v) => v.id == vehicleId);
      return vehicle.netKar;
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
```

## Mobile UX Design Principles

### Design System
- **Color Palette**: Professional blue (#1976D2) with Turkish red accents (#E53935)
- **Typography**: Roboto for readability, large font sizes (16sp minimum)
- **Spacing**: 8dp grid system with generous touch targets (48dp minimum)
- **Icons**: Material Design icons with custom automotive icons

### Navigation Structure
```
Bottom Navigation:
├── Ana Sayfa (Dashboard)
├── Araçlar (Vehicle List)
├── Müşteriler (Customer List)
└── Raporlar (Reports)

Floating Action Button: Quick Add Vehicle
```

### Key UI Components
- **Large Touch Buttons**: Minimum 48dp height for easy thumb access
- **Swipe Actions**: Left swipe for quick actions (edit, delete)
- **Pull-to-Refresh**: Standard gesture for data refresh
- **Search & Filter Bar**: Quick vehicle/customer search
- **Status Indicators**: Color-coded vehicle status and stock age warnings

### Responsive Design
- **Phone-First**: Optimized for 5.5" to 6.7" screens
- **Single-Hand Operation**: Critical actions within thumb reach
- **Landscape Support**: Horizontal scrolling for data tables
- **Accessibility**: Screen reader support, high contrast mode

## Offline-First Architecture

### Local Storage Strategy
```dart
// Hive-based local storage
@HiveType(typeId: 0)
class LocalVehicle extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String plaka;
  
  @HiveField(2)
  bool needsSync;
  
  @HiveField(3)
  DateTime lastModified;
}
```

### Sync Strategy
1. **Optimistic Updates**: UI updates immediately, sync in background
2. **Conflict Resolution**: Last-write-wins with timestamp comparison
3. **Retry Logic**: Exponential backoff for failed sync attempts
4. **Batch Operations**: Group multiple changes for efficient sync

## Performance Optimizations

### Image Handling
- **Compression**: Automatic image compression to 1MB max
- **Caching**: Local image cache with LRU eviction
- **Lazy Loading**: Images loaded on-demand in lists
- **Thumbnail Generation**: Server-side thumbnail creation

### Data Loading
- **Pagination**: Load vehicles in batches of 20
- **Infinite Scroll**: Seamless loading of additional data
- **Preloading**: Cache next page while user scrolls
- **Search Optimization**: Debounced search with local filtering

### Memory Management
- **Widget Recycling**: Efficient list view recycling
- **Image Disposal**: Proper image memory cleanup
- **State Cleanup**: Dispose providers when not needed
- **Background Processing**: Move heavy operations to isolates

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Authentication OTP Generation
*For any* valid Turkish phone number, when requesting OTP, the system should generate and send a 6-digit numeric code via SMS
**Validates: Requirements 1.1**

### Property 2: Authentication Success with Valid OTP
*For any* valid phone number and correct OTP pair, authentication should succeed and grant access to the gallery's data space
**Validates: Requirements 1.2**

### Property 3: Authentication Rate Limiting
*For any* phone number, after 3 consecutive invalid OTP attempts, the system should block further attempts for exactly 15 minutes
**Validates: Requirements 1.3**

### Property 4: Multi-Tenant Data Isolation
*For any* authenticated gallery user, all data queries should return only data belonging to that specific gallery, never data from other galleries
**Validates: Requirements 1.4, 9.4**

### Property 5: Session Expiration Security
*For any* expired session, attempts to access sensitive operations should fail and require re-authentication
**Validates: Requirements 1.5**

### Property 6: Vehicle Creation Validation
*For any* vehicle creation attempt, the system should reject vehicles missing any of: plaka, marka, model, model yılı, or alış fiyatı
**Validates: Requirements 2.1**

### Property 7: Vehicle Default Values
*For any* newly created vehicle, the system should automatically set status to "Stokta" and alış tarihi to current timestamp
**Validates: Requirements 2.3**

### Property 8: Vehicle Status Transitions
*For any* vehicle, status transitions should only be allowed between valid states: Stokta ↔ Rezerve ↔ Satıldı
**Validates: Requirements 2.4**

### Property 9: Sold Vehicle Validation
*For any* vehicle being marked as "Satıldı", the system should require a valid satış fiyatı to be provided
**Validates: Requirements 2.5**

### Property 10: Vehicle Expense Management
*For any* vehicle, the system should allow adding multiple expense entries and correctly sum them for total cost calculation
**Validates: Requirements 2.6**

### Property 11: Vehicle List Sorting
*For any* vehicle list query, results should be sorted by alış tarihi in descending order (newest first)
**Validates: Requirements 2.7**

### Property 12: Customer Creation Validation
*For any* customer creation attempt, the system should reject customers missing either ad or telefon fields
**Validates: Requirements 3.1**

### Property 13: Meeting Relationship Integrity
*For any* meeting record, it should be properly linked to both an existing customer and an existing vehicle
**Validates: Requirements 3.2**

### Property 14: Meeting Timestamp Automation
*For any* meeting creation, the system should automatically set görüşme tarihi to the current timestamp
**Validates: Requirements 3.3**

### Property 15: Total Cost Calculation
*For any* vehicle with alış fiyatı and masraflar, total cost should equal alış fiyatı plus the sum of all expense amounts
**Validates: Requirements 4.1**

### Property 16: Profit Calculation
*For any* vehicle with both total cost and satış fiyatı, net kar should equal satış fiyatı minus total cost
**Validates: Requirements 4.2**

### Property 17: Loss Handling
*For any* vehicle where total cost exceeds satış fiyatı, the system should correctly calculate and display negative profit as a loss
**Validates: Requirements 4.5**

### Property 18: Stock Age Calculation
*For any* vehicle with status "Stokta", stock age should equal the number of days between alış tarihi and current date
**Validates: Requirements 5.1**

### Property 19: Stock Age Filtering
*For any* stock age filter (30, 60, or 90 days), the system should return only vehicles whose stock age meets the filter criteria
**Validates: Requirements 5.3**

### Property 20: Stock Age Indicators
*For any* vehicle with stock age over 60 days, the system should display a warning indicator; for over 90 days, a critical indicator
**Validates: Requirements 5.4, 5.5**

### Property 21: Total Stock Value Calculation
*For any* gallery, total stock value should equal the sum of (alış fiyatı + total masraflar) for all vehicles with status "Stokta"
**Validates: Requirements 6.1**

### Property 22: Monthly Sales Count
*For any* month, the system should correctly count vehicles with status "Satıldı" and sale date within that month
**Validates: Requirements 6.2**

### Property 23: Monthly Profit Calculation
*For any* month, total profit should equal the sum of net kar for all vehicles sold within that month
**Validates: Requirements 6.3**

### Property 24: Data Synchronization
*For any* local data changes, when internet connection is available, the system should automatically sync changes to cloud storage without data loss
**Validates: Requirements 8.1, 8.3**

### Property 25: Offline Data Access
*For any* previously loaded data, the system should allow viewing and editing when internet connection is unavailable
**Validates: Requirements 8.2**

### Property 26: Conflict Resolution
*For any* conflicting data changes, the system should resolve conflicts by prioritizing the change with the most recent timestamp
**Validates: Requirements 8.4**

### Property 27: Data Persistence
*For any* data operation, changes should be automatically backed up to Firebase Cloud Firestore
**Validates: Requirements 9.2**

### Property 28: Data Export Format
*For any* data export request, the system should generate output in Excel-compatible format containing all gallery data
**Validates: Requirements 9.3**

### Property 29: Transaction Integrity
*For any* database operation, the system should maintain data consistency through atomic transactions
**Validates: Requirements 9.5**

### Property 30: Performance Requirements
*For any* system operation, dashboard loading should complete within 2 seconds and search operations within 1 second on 4G connection
**Validates: Requirements 10.1, 10.2**

### Property 31: Image Compression
*For any* uploaded photo, the system should compress it to maximum 1MB while maintaining acceptable quality
**Validates: Requirements 10.4**

### Property 32: Data Caching
*For any* frequently accessed data, the system should cache it locally for offline availability
**Validates: Requirements 10.5**

## Error Handling

### Authentication Errors
- **Invalid Phone Number**: Display user-friendly error message in Turkish
- **SMS Delivery Failure**: Provide retry mechanism with exponential backoff
- **Network Timeout**: Cache authentication state and retry when connection restored
- **Rate Limiting**: Show countdown timer for blocked accounts

### Data Validation Errors
- **Missing Required Fields**: Highlight missing fields with clear error messages
- **Invalid Data Types**: Prevent invalid input with input formatters
- **Duplicate Records**: Check for duplicate plaka numbers and warn user
- **Constraint Violations**: Validate business rules before saving

### Sync and Network Errors
- **Connection Loss**: Queue operations for later sync
- **Sync Conflicts**: Present conflict resolution options to user
- **Server Errors**: Implement retry logic with user notification
- **Data Corruption**: Validate data integrity and recover from backups

### Business Logic Errors
- **Invalid Status Transitions**: Prevent illegal vehicle status changes
- **Negative Calculations**: Handle edge cases in profit calculations
- **Date Inconsistencies**: Validate date ranges and chronological order
- **Permission Errors**: Ensure proper multi-tenant access control

## Testing Strategy

### Dual Testing Approach

The testing strategy employs both unit tests and property-based tests as complementary approaches:

- **Unit Tests**: Focus on specific examples, edge cases, and integration points
- **Property Tests**: Verify universal properties across all possible inputs
- **Together**: Provide comprehensive coverage where unit tests catch concrete bugs and property tests verify general correctness

### Property-Based Testing Configuration

**Framework**: Use `flutter_test` with `test` package for property-based testing
**Iterations**: Minimum 100 iterations per property test to ensure thorough coverage
**Test Tagging**: Each property test must reference its design document property

Tag format: `**Feature: galeri-pro, Property {number}: {property_text}**`

### Unit Testing Focus Areas

Unit tests should concentrate on:
- **Specific Examples**: Concrete scenarios that demonstrate correct behavior
- **Edge Cases**: Boundary conditions and error scenarios
- **Integration Points**: Component interactions and data flow
- **UI Interactions**: Widget testing for critical user flows

Avoid writing excessive unit tests for scenarios already covered by property tests.

### Property Test Implementation

Each correctness property must be implemented as a single property-based test:

```dart
// Example property test structure
testWidgets('Feature: galeri-pro, Property 15: Total Cost Calculation', (tester) async {
  // Generate random vehicle data
  final vehicle = generateRandomVehicle();
  final expenses = generateRandomExpenses();
  
  // Calculate expected total cost
  final expectedTotal = vehicle.alisFiyati + expenses.fold(0.0, (sum, e) => sum + e.amount);
  
  // Verify property holds
  expect(vehicle.toplamMaliyet, equals(expectedTotal));
});
```

### Test Data Generation

Property tests require robust data generators:
- **Vehicle Generator**: Random plaka, marka, model, prices within realistic ranges
- **Customer Generator**: Random Turkish names and phone numbers
- **Date Generator**: Realistic date ranges for business scenarios
- **Edge Case Generator**: Boundary values, empty strings, null values

### Integration Testing

Focus on critical user journeys:
1. **Authentication Flow**: Phone → OTP → Dashboard
2. **Vehicle Management**: Add → Edit → Sell → Report
3. **Customer Interaction**: Add Customer → Record Meeting → Track Progress
4. **Offline Sync**: Work Offline → Reconnect → Verify Sync

### Performance Testing

Verify performance requirements:
- **Load Time Testing**: Measure dashboard and search response times
- **Memory Usage**: Monitor memory consumption with large datasets
- **Battery Impact**: Test background sync efficiency
- **Network Usage**: Optimize data transfer and caching