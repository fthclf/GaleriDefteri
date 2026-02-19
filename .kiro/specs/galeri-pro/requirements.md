# Requirements Document

## Introduction

Galeri Pro, Türkiye'de faaliyet gösteren küçük ve orta ölçekli oto galeriler için geliştirilecek mobil bir stok ve müşteri yönetim uygulamasıdır. Uygulama, 5-50 araçlık galeriler için araç stoklarını, müşteri görüşmelerini, kar/zarar hesaplarını ve stokta bekleme süresini basit, hızlı ve mobil odaklı şekilde yönetmeyi sağlar.

## Glossary

- **Galeri_System**: Galeri Pro mobil uygulaması
- **Galeri_Owner**: Uygulamayı kullanan galeri sahibi veya çalışanı
- **Vehicle_Record**: Sistemde kayıtlı araç bilgisi
- **Customer_Record**: Sistemde kayıtlı müşteri bilgisi
- **Meeting_Record**: Müşteri görüşme kaydı
- **Stock_Age**: Aracın stokta bekleme süresi (gün cinsinden)
- **Profit_Calculator**: Kar/zarar hesaplama modülü
- **Authentication_System**: Telefon numarası tabanlı kimlik doğrulama sistemi
- **Multi_Tenant_System**: Her galerinin kendi verilerine erişebildiği izole sistem

## Requirements

### Requirement 1: Kimlik Doğrulama ve Güvenlik

**User Story:** As a galeri owner, I want to securely access my gallery's data using my phone number, so that my business information remains private and secure.

#### Acceptance Criteria

1. WHEN a galeri owner enters their phone number, THE Authentication_System SHALL send an OTP code via SMS
2. WHEN a valid OTP is entered, THE Authentication_System SHALL grant access to the galeri's isolated data space
3. WHEN an invalid OTP is entered three times, THE Authentication_System SHALL temporarily block login attempts for 15 minutes
4. THE Multi_Tenant_System SHALL ensure each galeri can only access their own vehicle and customer data
5. WHEN a session expires, THE Authentication_System SHALL require re-authentication before accessing sensitive data

### Requirement 2: Araç Stok Yönetimi

**User Story:** As a galeri owner, I want to manage my vehicle inventory with essential details, so that I can track my stock efficiently and make informed business decisions.

#### Acceptance Criteria

1. WHEN adding a new vehicle, THE Galeri_System SHALL require plaka, marka, model, model yılı, and alış fiyatı as mandatory fields
2. WHEN creating a Vehicle_Record, THE Galeri_System SHALL allow optional fields: satış fiyatı, masraflar, araç notları, and fotoğraflar
3. WHEN a Vehicle_Record is created, THE Galeri_System SHALL automatically set the status to "Stokta" and record the alış tarihi
4. WHEN updating vehicle status, THE Galeri_System SHALL allow transitions between "Stokta", "Rezerve", and "Satıldı"
5. WHEN a vehicle is marked as "Satıldı", THE Galeri_System SHALL require a satış fiyatı to be entered
6. THE Galeri_System SHALL support adding multiple expense entries (masraflar) to each Vehicle_Record
7. WHEN viewing vehicle list, THE Galeri_System SHALL display vehicles sorted by alış tarihi (newest first)

### Requirement 3: Müşteri ve Görüşme Takibi

**User Story:** As a galeri owner, I want to track customer interactions and negotiations, so that I can follow up effectively and close more sales.

#### Acceptance Criteria

1. WHEN creating a Customer_Record, THE Galeri_System SHALL require ad and telefon as mandatory fields
2. WHEN creating a Meeting_Record, THE Galeri_System SHALL link it to both a Customer_Record and a Vehicle_Record
3. WHEN recording a meeting, THE Galeri_System SHALL automatically timestamp the görüşme tarihi
4. THE Galeri_System SHALL allow adding görüşme notları and pazarlık bilgisi to each Meeting_Record
5. WHEN viewing customer details, THE Galeri_System SHALL display all related meetings chronologically
6. WHEN viewing vehicle details, THE Galeri_System SHALL show all customer meetings for that vehicle

### Requirement 4: Kar/Zarar Hesaplama

**User Story:** As a galeri owner, I want automatic profit calculations for each vehicle, so that I can understand my margins and pricing strategy.

#### Acceptance Criteria

1. WHEN a Vehicle_Record has alış fiyatı and masraflar, THE Profit_Calculator SHALL compute total cost as alış fiyatı + sum of all masraflar
2. WHEN a Vehicle_Record has both total cost and satış fiyatı, THE Profit_Calculator SHALL calculate net kar as satış fiyatı - total cost
3. WHEN viewing vehicle details, THE Galeri_System SHALL display current total cost and potential profit if satış fiyatı is set
4. WHEN a vehicle is sold, THE Galeri_System SHALL display final net kar prominently
5. THE Profit_Calculator SHALL handle negative values (losses) and display them clearly as losses

### Requirement 5: Stok Yaşı Takibi

**User Story:** As a galeri owner, I want to monitor how long vehicles have been in stock, so that I can identify slow-moving inventory and adjust pricing accordingly.

#### Acceptance Criteria

1. THE Galeri_System SHALL calculate Stock_Age as the difference between current date and alış tarihi for vehicles with status "Stokta"
2. WHEN viewing vehicle list, THE Galeri_System SHALL display Stock_Age in days for each vehicle
3. THE Galeri_System SHALL provide filter options for vehicles older than 30, 60, and 90 days
4. WHEN Stock_Age exceeds 60 days, THE Galeri_System SHALL highlight the vehicle with a warning indicator
5. WHEN Stock_Age exceeds 90 days, THE Galeri_System SHALL highlight the vehicle with a critical indicator

### Requirement 6: Basit Raporlama

**User Story:** As a galeri owner, I want simple business reports, so that I can understand my gallery's performance at a glance.

#### Acceptance Criteria

1. THE Galeri_System SHALL calculate and display toplam stok değeri as the sum of (alış fiyatı + masraflar) for all vehicles with status "Stokta"
2. THE Galeri_System SHALL count and display satılan araç sayısı for the current month
3. THE Galeri_System SHALL calculate and display toplam kar as the sum of net kar for all vehicles sold in the current month
4. WHEN viewing monthly summary, THE Galeri_System SHALL show comparison with the previous month
5. THE Galeri_System SHALL provide a simple dashboard with key metrics visible on the main screen

### Requirement 7: Mobil UX Optimizasyonu

**User Story:** As a galeri owner with limited technical skills, I want an intuitive mobile interface, so that I can use the app efficiently while managing my business.

#### Acceptance Criteria

1. THE Galeri_System SHALL use large, touch-friendly buttons (minimum 44px height) for all interactive elements
2. WHEN adding a new vehicle, THE Galeri_System SHALL complete the process in maximum 3 steps
3. THE Galeri_System SHALL support single-handed operation with thumb-reachable navigation
4. WHEN displaying text, THE Galeri_System SHALL use informal, galeri-friendly Turkish language
5. THE Galeri_System SHALL provide immediate visual feedback for all user actions
6. WHEN loading data, THE Galeri_System SHALL show progress indicators and complete operations within 3 seconds

### Requirement 8: Veri Senkronizasyonu ve Çevrimdışı Destek

**User Story:** As a galeri owner, I want my data to be synchronized across devices and available offline, so that I can work without internet connectivity concerns.

#### Acceptance Criteria

1. WHEN internet connection is available, THE Galeri_System SHALL automatically sync all local changes to the cloud
2. WHEN internet connection is lost, THE Galeri_System SHALL allow viewing and editing of previously loaded data
3. WHEN connection is restored, THE Galeri_System SHALL sync offline changes without data loss
4. THE Galeri_System SHALL resolve conflicts by prioritizing the most recent timestamp
5. WHEN sync is in progress, THE Galeri_System SHALL show sync status to the user

### Requirement 9: Veri Güvenliği ve Yedekleme

**User Story:** As a galeri owner, I want my business data to be secure and backed up, so that I don't lose critical information.

#### Acceptance Criteria

1. THE Galeri_System SHALL encrypt all data transmission using HTTPS/TLS
2. THE Galeri_System SHALL automatically backup all data to Firebase Cloud Firestore
3. WHEN a galeri owner requests data export, THE Galeri_System SHALL provide data in Excel-compatible format
4. THE Multi_Tenant_System SHALL enforce strict data isolation using Firestore security rules
5. THE Galeri_System SHALL maintain data integrity through transaction-based operations

### Requirement 10: Performans ve Ölçeklenebilirlik

**User Story:** As a galeri owner with up to 50 vehicles, I want the app to perform smoothly, so that I can manage my inventory without delays.

#### Acceptance Criteria

1. THE Galeri_System SHALL load the main dashboard within 2 seconds on 4G connection
2. WHEN searching vehicles, THE Galeri_System SHALL return results within 1 second for up to 100 vehicles
3. THE Galeri_System SHALL support concurrent usage by up to 5 users per galeri
4. WHEN uploading photos, THE Galeri_System SHALL compress images to maximum 1MB while maintaining quality
5. THE Galeri_System SHALL cache frequently accessed data for offline availability