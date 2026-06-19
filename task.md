E:\vsp-coworking\commercial-property-&-coworking-portal
E:\vsp-coworking\vsp_coworking_space

ROLE:
You are a Senior Flutter Architect, Senior UI/UX Engineer, and Product Analyst.

TASK:
I have a project folder containing two folders:

VSP-CORWORKING:
├── commercial-property-&-coworking-portal/
│   └── Complete ReactJS Source Code
│
├──vsp_coworking_space/
│   └── Empty Flutter Project (Target)3

Your responsibility is to fully analyze the React application inside the "react" folder and migrate it into Flutter inside the "flutter" folder.
Don't add any new or modify feature 

IMPORTANT:
Do not simply convert screens line-by-line.

First understand:
1. Business logic
2. User flow
3. Navigation flow
4. API flow
5. State flow
6. Screen hierarchy
7. Form validations
8. Search functionality
9. Filters
10. CRUD operations
11. Authentication flow
12. Dashboard flow
13. Data models
14. Reusable components

Then implement everything in Flutter using modern enterprise standards.

====================================================

ANALYSIS PHASE

Analyze every file inside:

- src/
- pages/
- screens/
- routes/
- components/
- hooks/
- services/
- api/
- utils/
- redux/
- context/
- assets/

Create a complete migration plan before coding.

Generate:

1. Feature List
2. Screen List
3. Navigation Map
4. API Mapping
5. Data Models
6. Validation Rules
7. Reusable Widgets List
8. State Management Flow
9. Folder Structure

====================================================

FLUTTER REQUIREMENTS

Flutter Version:
Latest Stable Flutter SDK

Architecture:
Clean Architecture

Pattern:
Feature First Architecture

State Management:
flutter_bloc

Dependency Injection:
get_it + injectable

Routing:
go_router

Network:
dio

Storage:
shared_preferences
flutter_secure_storage

JSON:
json_serializable

Logging:
logger

Responsive:
flutter_screenutil

Theme:
Material 3

====================================================

PROJECT STRUCTURE

lib/

├── core/
│   ├── constants/
│   ├── theme/
│   ├── network/
│   ├── routes/
│   ├── storage/
│   ├── utils/
│   ├── widgets/
│   ├── services/
│   └── di/
│
├── features/
│   │
│   ├── authentication/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── dashboard/
│   │
│   ├── profile/
│   │
│   ├── settings/
│   │
│   ├── masters/
│   │
│   ├── reports/
│   │
│   ├── notifications/
│   │
│   └── common/
│
├── generated/
│
└── main.dart

====================================================

UI REQUIREMENTS

DO NOT copy React UI exactly.

Create a premium modern mobile design.

Requirements:

✔ Material 3
✔ Modern Cards
✔ Elegant Shadows
✔ Smooth Animations
✔ Better Typography
✔ Better Color System
✔ Better Spacing
✔ Better UX
✔ Modern Forms
✔ Modern Tables
✔ Skeleton Loaders
✔ Empty States
✔ Error States
✔ Pull To Refresh
✔ Shimmer Loading
✔ Responsive Layout

====================================================

RESPONSIVE DESIGN

Support:

✔ Android Small Devices
✔ Android Large Devices
✔ Tablets
✔ Foldables

Use:

flutter_screenutil

Avoid fixed width and height.

====================================================

STATE MANAGEMENT

Use flutter_bloc everywhere.

Create:

FeatureBloc
FeatureEvent
FeatureState

For:

Authentication
Dashboard
Profile
CRUD Modules
Search
Filters
Pagination


====================================================

FORM VALIDATIONS

Implement:

Required Validation
Email Validation
Phone Validation
Password Validation
Dropdown Validation

Create reusable validators.

====================================================

REUSABLE COMPONENTS

Create common widgets:

AppButton
AppTextField
AppDropdown
AppSearchField
AppCard
AppLoader
AppErrorWidget
AppEmptyWidget
AppDialog
AppBottomSheet
AppSnackBar

====================================================

NAVIGATION

Use:

go_router

Implement:

Auth Guard
Role Guard
Deep Linking Ready Structure

====================================================

CODE QUALITY

Follow:

SOLID Principles
DRY Principle
Clean Code
Lint Rules
Null Safety
Reusable Widgets

Avoid:
- Monolithic screens
- Business logic inside UI
- Hardcoded strings
- Hardcoded colors

====================================================

OUTPUT REQUIREMENTS

For every migrated screen provide:

1. Screen Name
2. Purpose
3. Flutter Code
4. Bloc Code
5. Repository Code
6. API Integration
7. Responsive Implementation
8. Navigation Integration
9. Validation Logic

====================================================

FINAL GOAL

Analyze the React application completely and recreate it as a production-ready Flutter application inside the flutter folder.

The Flutter version must:
- Look more modern than the React version
- Preserve all functionality
- Preserve all business rules
- Preserve all API integrations
- Follow Clean Architecture
- Use Feature First Structure
- Use flutter_bloc
- Be scalable for enterprise-level applications
- Be ready for Play Store deployment

Before generating code, first provide:
1. Architecture Plan
2. Feature Breakdown
3. Screen Mapping
4. API Mapping
5. Folder Structure

Only after approval proceed with implementation.