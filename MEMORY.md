# AI Working Memory — RentEasy Admin App (`nestora-app-c14d8`)

> **Read this file at the start of any phase or after context compaction to prevent hallucinations or schema drift.**

## 1. Hard Guardrails (NEVER VIOLATE)
- **Shared DB**: `nestora-app-c14d8` is shared with **Tenant App** and **PG Owner App**.
- **NO `firebase_storage`**: Spark (Free) plan only. Never add `firebase_storage`.
- **NO `.set(...)` overwrites** on `users`, `properties`, `visits`, `rental_requests`, `support_tickets`. ALWAYS use `.update({...})`.
- **NO field renames/deletes** on existing Firestore documents.
- **NO auto-deletes** of sample properties, owners, or tenants unless admin explicitly clicks delete on a specific record.
- **NO touching `lib/school_ierp/`**: Unrelated folder inside `lib/`.
- **Architecture**: Coding with T — GetX + Repository Pattern:
  - Controllers in `lib/controllers/` with `static X get instance => Get.find();`, `.obs`
  - Repositories in `lib/data/repositories/` (all Firestore/Auth calls live here)
  - Models in `lib/data/models/` (or `lib/models/`)
  - UI in `StatelessWidget` + `Obx()` (replace `StatefulWidget` + `setState`)

## 2. Exact Firestore Schema Reference
- **`properties`**:
  - Fields: `propertyId`, `ownerId`, `ownerName`, `ownerPhone`, `title`, `description`, `propertyType`, `roomType`, `genderPreference`, `price`, `maintenance`, `securityDeposit`, `location`, `latitude`, `longitude`, `bedrooms`, `bathrooms`, `areaSqFt`, `isFurnished`, `hasParking`, `floor`, `amenities`, `heroImage`, `galleryImages`, `rating`, `availability`, `isFeatured`, `approvalStatus`, `createdAt`
  - Allowed updates: `{"approvalStatus": "approved"}`, `{"approvalStatus": "rejected"}`, `{"isFeatured": true/false}`
- **`users`**:
  - Fields: `uid`, `fullName`, `email`, `phoneNumber`, `city`, `gender`, `dob`, `profilePicture`, `role`, `wishlist`, `assignedPropertyId`, `createdAt`
  - Roles: `"tenant"`, `"owner"` (and `"admin"` if applicable)
  - Never overwrite: `wishlist`, `assignedPropertyId`, `profilePicture`
- **`support_tickets`**:
  - Fields: `ticketId`, `userId`, `fullName`, `email`, `subject`, `message`, `status`, `createdAt`
  - Statuses: `"open"`, `"pending"`, `"resolved"`
  - Allowed update: `{"status": "resolved"}`
- **`coupons`**:
  - Doc ID = uppercase code (e.g. `RENT10`, `SAVE20`)
  - Fields: `code` (String), `discountPercent` (String, e.g. `"10%"`), `isActive` (bool)
- **`visits`** & **`rental_requests`**:
  - Read-only monitoring/analytics: counts & statuses (`pending`, `approved`, `rejected`, `cancelled`).

## 3. Existing Files Inventory
- `pubspec.yaml` (currently only `firebase_core`, `cupertino_icons`)
- `lib/main.dart`
- `lib/firebase_options.dart` (already configured for `nestora-app-c14d8`)
- `lib/admin/admin_login.dart` (`AdminLoginPage`)
- `lib/admin/admin_dashboard.dart` (`AdminDashboard`)
- `lib/admin/admin_property_approvals.dart` (`PropertyApprovals`)
- `lib/admin/admin_user_management.dart` (`AdminUserManagement`)
- `lib/admin/admin_system_reports.dart` (`AdminSystemReports`)
- `lib/admin/admin_profile.dart` (`AdminProfile`)

## 4. Phase Progress Tracker
- [x] **Phase 0**: Codebase scan, `ADMIN_INTEGRATION_PLAN.md`, and `MEMORY.md` created.
- [x] **Phase 1**: Admin Auth & Dashboard Live Counts (`AuthRepository`, `DashboardRepository`, `AuthController`, `DashboardController`, `ProfileController`, `AdminLoginPage`, `AdminDashboard`, `AdminProfile`, `main.dart`)
- [x] **Phase 2**: Property Approval Queue (`PropertyModel`, `PropertyRepository`, `PropertyController`, `PropertyApprovals` with `.update(...)` for `approvalStatus` & `isFeatured`)
- [x] **Phase 3**: Users & Owners Management (`UserModel`, `UserRepository`, `UserController`, `AdminUserManagement` read-only inspection & role filter)
- [x] **Phase 4**: Support Tickets Resolution (`SupportTicketModel`, `SupportTicketRepository`, `SupportTicketController`, `AdminSupportTickets` with `.update({'status': 'resolved'})`)
- [x] **Phase 5**: Coupons (`CouponModel`, `CouponRepository`, `CouponController`, `AdminCoupons`) & Bookings/Requests Overview (`ReportsRepository`, `ReportsController`, `AdminSystemReports` streaming `visits` & `rental_requests`)
- [x] **Phase 6**: Final `flutter analyze` & Cleanup (0 analyzer issues, all guardrails verified)
