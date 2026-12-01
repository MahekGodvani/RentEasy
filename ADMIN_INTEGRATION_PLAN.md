# RentEasy (Nestora) Admin App — Shared Firebase Integration Plan

## 1. Project Context
- **App**: Admin Flutter App (`nestora` / RentEasy)
- **Shared Firebase Project**: `nestora-app-c14d8`
- **Shared Across 3 Apps**: Tenant App, PG Owner App, Admin App
- **Firebase Plan**: Spark (Free) — **Firebase Storage is NOT enabled** (do NOT add `firebase_storage`).

---

## 2. Critical Rules & Constraints
1. **Phase-Wise Execution**: Execute one phase at a time, stop after each phase, summarize exact files created/modified, and wait for user `"yes"` before proceeding.
2. **Architecture (Coding with T — GetX + Repository Pattern)**:
   - Use `GetxController` with `static X get instance => Get.find();`, `.obs`, `Obx()`, and `StatelessWidget` (replace static `StatefulWidget` + `setState`).
   - Keep Firestore queries inside `lib/data/repositories/` and UI/business logic in `lib/controllers/`.
   - Reuse existing widgets, constants, and validators — never invent class names without reading files first.
3. **Strict Shared Database Protection Rules**:
   - Do **NOT** rename, delete, or change field names/types of any existing collections or documents.
   - Do **NOT** overwrite whole documents using `.set(...)` on `users`, `properties`, `visits`, `rental_requests`, or `support_tickets` — **ALWAYS** use `.update({...})` for status changes (`approvalStatus`, `status`, `isFeatured`, etc.).
   - Do **NOT** delete existing sample properties, owners, or tenant users unless the admin explicitly clicks a delete button on a specific record.
4. **Unrelated Folder**: `lib/school_ierp/` is an unrelated directory inside `lib/` — do not modify or reference it.

---

## 3. Exact Shared Firestore Schema & Admin Actions

### A. `properties` Collection (Property Approvals & Featured Toggle)
- **Stream**: All properties (`pending`, `approved`, `rejected`).
- **Admin Actions (`.update(...)` ONLY)**:
  - Approve: `{"approvalStatus": "approved"}`
  - Reject: `{"approvalStatus": "rejected"}`
  - Toggle Featured: `{"isFeatured": true/false}`
- **Fields**:
  `propertyId`, `ownerId`, `ownerName`, `ownerPhone`, `title`, `description`, `propertyType`, `roomType`, `genderPreference`, `price`, `maintenance`, `securityDeposit`, `location`, `latitude`, `longitude`, `bedrooms`, `bathrooms`, `areaSqFt`, `isFurnished`, `hasParking`, `floor`, `amenities`, `heroImage`, `galleryImages`, `rating`, `availability`, `isFeatured`, `approvalStatus`, `createdAt`.

### B. `users` Collection (View Tenants & Owners)
- **Stream**: Users filtered by `role` (`"tenant"` vs `"owner"`).
- **Admin Actions**: Read-only viewing or role/verification inspection. Do **NOT** overwrite `wishlist`, `assignedPropertyId`, or `profilePicture`.
- **Fields**:
  `uid`, `fullName`, `email`, `phoneNumber`, `city`, `gender`, `dob`, `profilePicture`, `role`, `wishlist`, `assignedPropertyId`, `createdAt`.

### C. `support_tickets` Collection (Contact Us Resolution)
- **Stream**: All tickets (`status`: `"open"` / `"pending"` / `"resolved"`).
- **Admin Actions (`.update(...)` ONLY)**:
  - Mark Resolved: `{"status": "resolved"}`
- **Fields**:
  `ticketId`, `userId`, `fullName`, `email`, `subject`, `message`, `status`, `createdAt`.

### D. `coupons` Collection (Rent Discount Coupons)
- **Document ID**: Uppercase coupon code (e.g. `RENT10`, `SAVE20`).
- **Admin Actions**: Create and toggle `isActive`.
- **Fields**:
  ```json
  {
    "code": "RENT10",
    "discountPercent": "10%",
    "isActive": true
  }
  ```

### E. `visits` & `rental_requests` Collections (Read-Only Monitoring / Dashboard Stats)
- **Stream**: Counts and statuses (`pending`, `approved`, `rejected`, `cancelled`) for Admin Dashboard & System Reports analytics.

---

## 4. Current Codebase Audit (Phase 0)

| File | Current State | Hardcoded / Static Data |
|---|---|---|
| `pubspec.yaml` | Only `firebase_core` & `cupertino_icons` | Missing `firebase_auth`, `cloud_firestore`, `get` |
| `lib/firebase_options.dart` | Configured for `nestora-app-c14d8` (Android) | Ready |
| `lib/main.dart` | `MaterialApp` -> `AdminLoginPage` | Needs `GetMaterialApp` |
| `lib/admin/admin_login.dart` | `StatefulWidget` | Hardcoded `admin@renteasy.com` / `Admin@123`, fake forgot-password SnackBar |
| `lib/admin/admin_dashboard.dart` | `StatefulWidget` | Hardcoded stats (`12.4k`, `850`, `420`, `₹85.2k`), mock `requests`, `activities`, `complaints` |
| `lib/admin/admin_property_approvals.dart` | `StatefulWidget` | Hardcoded 3 properties, local `setState` approve/reject, missing `Rejected` tab & `isFeatured` |
| `lib/admin/admin_user_management.dart` | `StatefulWidget` | Hardcoded 5 users, hardcoded `'New': '14'`, local `setState` filters/actions |
| `lib/admin/admin_system_reports.dart` | `StatefulWidget` | Hardcoded 6 `reportData` cards and hardcoded `User Growth` bar chart |
| `lib/admin/admin_profile.dart` | `StatefulWidget` | Hardcoded `'Admin'` / `'admin@renteasy.com'`, session-only edit, no `FirebaseAuth.signOut()` |

---

## 5. Phase-by-Phase Execution Plan

- **Phase 0**: Analysis & Plan *(Completed)*
- **Phase 1**: Dependencies (`firebase_auth`, `cloud_firestore`, `get`), `GetMaterialApp`, Constants/Validators, Admin Auth (`AuthRepository`, `AuthController`, `AdminLoginPage`, `AdminProfile`), & Dashboard Live Counts (`DashboardRepository`, `DashboardController`, `AdminDashboard` live streams from `users`, `properties`, `support_tickets`, `visits`, `rental_requests`).
- **Phase 2**: Property Approval Queue (`PropertyModel`, `PropertyRepository`, `PropertyController`, `PropertyApprovals` streaming `properties` with `.update(...)` for `approvalStatus` & `isFeatured`).
- **Phase 3**: Users & Owners Management (`UserModel`, `UserRepository`, `UserController`, `AdminUserManagement` streaming `users` by `role`, search, read-only detail inspection).
- **Phase 4**: Support Tickets Resolution (`SupportTicketModel`, `SupportTicketRepository`, `SupportTicketController`, Support Tickets screen streaming `support_tickets` with `.update({"status": "resolved"})`).
- **Phase 5**: Coupons & Bookings/Requests Overview (`CouponModel`, `CouponRepository`, `CouponController`, Coupons screen for `coupons` + `AdminSystemReports` & Bookings/Requests overview streaming `visits` and `rental_requests`).
- **Phase 6**: Final `flutter analyze` & Cleanup (verify GetX + Repository pattern, zero `.set(...)` overwrites, zero `firebase_storage`, clean unused code).
