# AcadLink — College Management System (Full Project Context)

> **Purpose of this document:** Provide a comprehensive overview of the AcadLink project to an AI assistant (e.g., ChatGPT) so it can generate a detailed academic/technical report.

---

## 1. Project Overview

| Field | Detail |
|---|---|
| **App Name** | AcadLink |
| **Tagline** | Smart College Management |
| **Type** | Cross-platform ERP / College Management System |
| **Framework** | Flutter (Dart) |
| **Version** | 1.0.0+1 |
| **Min SDK** | Dart ^3.10.3 |
| **Platforms** | Android, iOS, Windows, macOS, Linux, Web |
| **Package Name** | `com.example.acadlink` |

AcadLink is a full-featured College Management System designed to digitize and streamline the management of student records, academic structures (courses → semesters → subjects), marks entry, performance analytics, and PDF marksheet generation. It supports **two user roles**: Admin and Student. Data is stored locally using SQLite, and the app runs entirely offline with no server dependency.

---

## 2. Technical Stack & Dependencies

### 2.1 Core Framework
- **Flutter** — UI toolkit for building natively compiled applications from a single Dart codebase.
- **Dart** — Programming language.

### 2.2 Dependencies (from `pubspec.yaml`)

| Package | Version | Purpose |
|---|---|---|
| `sqflite` | ^2.3.0 | SQLite database for mobile |
| `sqflite_common_ffi` | ^2.3.0 | SQLite FFI for desktop (Windows/macOS/Linux) |
| `path` | ^1.8.3 | File path manipulation |
| `path_provider` | ^2.1.3 | Platform-specific file paths |
| `pdf` | ^3.10.7 | Programmatic PDF document creation |
| `printing` | ^5.12.0 | PDF preview, share, and print |
| `crypto` | ^3.0.7 | SHA-256 password hashing |
| `device_info_plus` | ^10.1.0 | Device identification for device lock |
| `percent_indicator` | ^4.2.5 | Circular percent indicators (student dashboard) |
| `intl` | ^0.19.0 | Date formatting in PDF marksheets |
| `shared_preferences` | ^2.3.2 | Persistent login session storage |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

### 2.3 Dev Dependencies
| Package | Version | Purpose |
|---|---|---|
| `flutter_test` | SDK | Unit/widget testing |
| `flutter_lints` | ^6.0.0 | Linting rules |

---

## 3. Architecture & Project Structure

```
lib/
├── main.dart                          # App entry point, theme, device lock
├── database/
│   └── database_helper.dart           # SQLite database (v9), all CRUD operations
├── screens/
│   ├── splash_screen.dart             # Animated splash with session routing
│   ├── login_page.dart                # Dual-role login (Student / Admin)
│   ├── signup_page.dart               # Placeholder signup page
│   ├── student_dashboard.dart         # 3-tab student portal
│   ├── edit_profile_page.dart         # Student profile editing
│   ├── admin/
│   │   ├── admin_home.dart            # Admin shell with sidebar/drawer navigation
│   │   ├── admin_dashboard_home.dart  # Dashboard with stats, top students, quick actions
│   │   ├── add_course_page.dart       # Dynamic course+semester+subject creation
│   │   ├── add_student_page.dart      # Student registration with duplicate detection
│   │   ├── admin_marks_entry.dart     # Basic marks entry (legacy)
│   │   ├── generate_marksheet_page.dart # Marks entry + marksheet generation
│   │   ├── marksheet_view.dart        # On-screen marksheet preview
│   │   └── admin_analytics_page.dart  # Analytics with interactive CRUD dialogs
├── services/
│   ├── auth_service.dart              # Login authentication logic
│   └── session_service.dart           # Persistent session via SharedPreferences
├── security/
│   ├── device_lock.dart               # Hardware device ID retrieval
│   └── device_storage.dart            # Device lock file I/O
├── utils/
│   ├── hash_helper.dart               # SHA-256 password hashing
│   └── grade_helper.dart              # Grading scale & color mapping
├── widgets/
│   ├── change_password_dialog.dart    # Reusable password change dialog
│   └── dashboard_card.dart            # Reusable dashboard card widget
└── pdf/
    └── marksheet_pdf.dart             # PDF marksheet generation & sharing
```

### 3.1 Architectural Pattern
- **No formal state management** — uses `setState` throughout (suitable for the project's scale).
- **Service layer** (`AuthService`, `SessionService`) for business logic separation.
- **Static methods** on `DatabaseHelper` for all data access.
- **Singleton database** — lazy-initialized, cached in `_database`.

---

## 4. Database Schema (SQLite v9)

### 4.1 Entity-Relationship Summary

```
courses (1) ──── (N) semesters
courses (1) ──── (N) subjects (via course + semester_number)
courses (1) ──── (N) students
students (1) ──── (N) marks (via student_id + semester_number)
```

### 4.2 Table Definitions

#### `students`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `roll_no` | TEXT | UNIQUE | Alphanumeric roll number (e.g., "101", "U2351037") |
| `name` | TEXT | — | Full name |
| `course` | TEXT | — | Enrolled course (e.g., "BCA") |
| `semester` | INTEGER | — | Current semester number |
| `password` | TEXT | — | SHA-256 hashed password |
| `father_name` | TEXT | DEFAULT '' | Father's name |
| `mother_name` | TEXT | DEFAULT '' | Mother's name |
| `mobile_number` | TEXT | DEFAULT '' | 10-digit mobile number |

#### `admin`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `username` | TEXT | — | Admin username |
| `password` | TEXT | — | Plain-text password |

#### `courses`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `course_name` | TEXT | UNIQUE | Course name (e.g., "BCA", "BTECH") |

#### `semesters`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `course_name` | TEXT | — | Parent course |
| `semester_number` | INTEGER | — | Semester number within the course |
| — | — | UNIQUE(course_name, semester_number) | Composite uniqueness |

#### `subjects`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `course` | TEXT | — | Parent course |
| `semester_number` | INTEGER | — | Semester this subject belongs to |
| `subject_name` | TEXT | — | Subject name |

#### `marks`
| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Internal ID |
| `student_id` | INTEGER | — | FK to students.id |
| `semester_number` | INTEGER | — | Semester the marks belong to |
| `subject` | TEXT | — | Subject name |
| `marks` | INTEGER | — | Marks obtained (0-100) |
| — | — | UNIQUE(student_id, semester_number, subject) | One mark per student per subject per semester |

### 4.3 Default Seed Data
- **Admin**: username=`admin`, password=`1234`
- **Courses**: BCA, BBA, BTECH
- **Semesters**: BCA (1,2), BTECH (1,2), BBA (1)
- **Sample Student**: Rahul Kumar, Roll 101, BCA Sem 2, password=`1234` (hashed)
- **Sample Subjects**: Programming, Maths, DBMS, Data Structures, DSA, OS, CN, Management, Finance
- **Sample Marks**: Rahul: DBMS=82, Data Structures=78

### 4.4 Migration History
| Version | Changes |
|---|---|
| v7 | Added `semesters` table; added `semester_number` column to `subjects` |
| v8 | Added `father_name`, `mother_name`, `mobile_number` to `students` |
| v9 | Added `semester_number` to `marks`; migrated `roll_no` from INTEGER to TEXT (table rebuild) |

---

## 5. User Roles & Authentication

### 5.1 Admin
- **Login**: Username + plain-text password matched against `admin` table.
- **Session**: Stored as `session_type = 'admin'` in SharedPreferences.
- **Capabilities**: Full CRUD on courses, semesters, subjects, students, marks. Access to analytics dashboard.

### 5.2 Student
- **Login**: Roll number (alphanumeric) + password. Password is SHA-256 hashed before comparison.
- **Session**: Stored as `session_type = 'student'` + `session_roll_no` in SharedPreferences.
- **Capabilities**: View profile, view marks by semester, change password, edit personal details, generate/view own marksheet.

### 5.3 Session Management (`SessionService`)
- Uses `SharedPreferences` for persistent login.
- On app start, the splash screen checks session type and routes to Admin Home, Student Dashboard, or Login Page.
- Supports backward compatibility for old integer roll number storage.

### 5.4 Password Security (`HashHelper`)
- All student passwords are hashed using **SHA-256** (`crypto` package) before storage.
- Admin passwords are stored in plain text (as per current implementation).
- Hash function: `sha256.convert(utf8.encode(password)).toString()`

---

## 6. Security Features

### 6.1 Device Lock (Desktop Only)
- On Windows/macOS, the app retrieves a unique hardware device ID using `device_info_plus`.
- On first launch, the device ID is saved to a lock file (`device.lock` in system temp).
- On subsequent launches, the current device ID is compared against the saved one.
- If mismatched, the app displays a "Device Not Authorized" screen and blocks access.
- This prevents unauthorized copying of the application to other machines.

---

## 7. Application Flow & Screens

### 7.1 App Startup Flow
```
main() → Device Lock Check (desktop only)
  ├── Blocked? → BlockedApp (lock screen)
  └── Allowed? → MyApp → SplashScreen
                            ├── Session = admin → AdminHome
                            ├── Session = student → StudentDashboard
                            └── No session → LoginPage
```

### 7.2 Splash Screen
- Animated logo with pulsing glow rings (3 concentric circles).
- Gradient text "AcadLink" with shader mask.
- Animated loading dots.
- Background decorative dots (20 random positioned circles).
- Auto-routes after ~2.6 seconds based on saved session.
- Uses `TickerProviderStateMixin` with 3 `AnimationController`s.

### 7.3 Login Page
- **Glassmorphism design**: Blurred backdrop with semi-transparent card.
- **Dual-mode tab switcher**: Student / Admin toggle with animated transition.
- **Student form**: Roll number (alphanumeric) + password with visibility toggle.
- **Admin form**: Username + password with visibility toggle.
- Responsive layout with `ConstrainedBox(maxWidth: 420)`.
- Animated card entry with fade + slide transition.

### 7.4 Admin Panel (`AdminHome`)
- **Responsive layout**: 
  - Mobile (<700px): Drawer navigation + AppBar.
  - Desktop (≥700px): Persistent sidebar (230px) with vertical divider.
- **5 navigation items**: Dashboard, Add Course, Add Student, Marks & Marksheet, Analytics.
- Logout with confirmation dialog.

### 7.5 Admin Dashboard Home
- Welcome banner with gradient and current date.
- **3 stat cards** (tappable): Students count, Courses count, Subjects count.
- **Result Overview**: Pass/fail bar chart with percentages.
- **Students by Course**: Course-wise enrollment breakdown.
- **Top Performers**: Top 5 students by average marks (gold/silver/bronze avatars).
- **Quick Actions**: Add Course, Add Student, Marks Entry shortcuts.
- **Interactive Students Dialog**: Filter by course → semester, with per-student actions (Promote, Generate Marksheet, Delete).
- Pull-to-refresh support.

### 7.6 Add Course Page
- **Step 1**: Course name input (auto-capitalized).
- **Step 2**: Dynamic semester builder:
  - Add/remove semesters (auto-numbered).
  - Add/remove subjects per semester.
  - Each subject has a numbered input field.
- **Actions**: Save Course (calls `addCourseWithSemesters` in a transaction), Reset Form.
- Validation: course name required, at least 1 semester, no empty subjects.

### 7.7 Add Student Page
- **Two tabs**: "Add Student" form + "All Students" list.
- **Add Student form sections**:
  - Enrollment Info: Roll number (alphanumeric filter), Name, Course dropdown, Semester dropdown.
  - Personal Details: Father's name, Mother's name, Mobile number.
  - Account Security: Password (default "1234", alphanumeric, min 4 chars).
- **Smart Duplicate Detection**: If roll number exists, shows a dialog with options: Promote, Generate Marksheet, Delete, or Cancel.
- **Student List**: Cards with name, roll, course, semester. Delete button per student.

### 7.8 Marks Entry & Marksheet Generation (`GenerateMarksheetPage`)
- **Step 1**: Enter roll number → "Get Details" button.
- **Step 2**: Displays student info card (avatar, name, roll, course, semester).
- **Step 3**: Subject-wise marks entry (0-100) with pre-filled existing marks.
- **Step 4**: Save Marks (upsert) + Generate Marksheet navigation.
- Animated fade-in of student details after loading.
- Supports prefilled roll number (from analytics/dashboard actions).

### 7.9 Marksheet View (`MarksheetView`)
- On-screen preview styled like a formal document.
- **Header**: "ACADLINK — College Management System — STATEMENT OF MARKS".
- **Student info card**: Name, Roll Number, Course, Semester.
- **Marks table**: S.No, Subject, Marks (/100), Grade — with alternating row colors.
- **Summary row**: Total marks, Percentage, Overall Grade.
- **Result banner**: Green "PASS" or Red "FAIL" gradient bar.
- **Download/Print button**: Triggers PDF generation.

### 7.10 PDF Marksheet (`MarksheetPdf`)
- Generates a professional A4 PDF using the `pdf` package.
- Contains: Header, Student Details, Marks Table, Summary, Result, Date, Authorized Signature line.
- Shared/downloaded via `Printing.sharePdf()`.
- Filename format: `marksheet_{rollNo}_sem{semester}.pdf`.

### 7.11 Analytics Page (`AdminAnalyticsPage`)
- Similar stats as dashboard but with **interactive management dialogs**:
  - **Students card**: Opens course→semester filter with student list (promote/marksheet/delete actions).
  - **Courses card**: Opens course list with inline add + delete functionality.
  - **Subjects card**: Opens course→semester filter with subject list + inline add/delete.
- Result overview with pass/fail bars and icons.
- Enrollment by course with progress bars.
- Top 10 performers list.
- Pull-to-refresh support.

### 7.12 Student Dashboard
- **3-tab layout**: Profile, Academics, Marksheet.
- **Header**: Avatar (initials), name, course/semester/roll info, logout button.

#### Profile Tab
- Large avatar with gradient.
- Academic details card: Roll number, Course, Semester.
- Personal details card: Father's name, Mother's name, Mobile.
- Action buttons: Edit Profile, Change Password, Logout.

#### Academics Tab
- Semester dropdown selector.
- **Circular percent indicator**: Overall percentage with grade.
- Stat pills: Total marks, Pass/Fail result.
- **Subject-wise breakdown**: Name, marks (/100), grade badge, linear progress bar.
- Loads marks dynamically per semester.

#### Marksheet Tab
- Generate Marksheet button leading to `MarksheetView`.

### 7.13 Edit Profile Page
- Editable fields: Full Name, Father's Name, Mother's Name, Mobile Number.
- Mobile number validation (min 10 digits).
- Returns `true` to trigger parent refresh on save.

### 7.14 Change Password Dialog
- Current password verification (hashed comparison).
- New password + confirm password fields.
- Validation: min 4 chars, passwords must match.
- All fields have show/hide password toggles.
- Error banner display for validation failures.

---

## 8. Grading System

| Marks Range | Grade | Color |
|---|---|---|
| 90–100 | O (Outstanding) | Cyan `#00E5FF` |
| 80–89 | A+ | Green `#00E676` |
| 70–79 | A | Green `#00C853` |
| 60–69 | B | Light Green `#69F0AE` |
| 50–59 | C | Yellow `#FFD740` |
| 40–49 | D | Orange `#FFAB40` |
| < 40 | F (Fail) | Red `#FF5252` |

**Pass Criteria**: Overall percentage ≥ 40% AND every individual subject ≥ 40 marks.

---

## 9. UI/UX Design System

### 9.1 Theme Configuration
- **Material 3** (`useMaterial3: true`)
- **Brightness**: Dark
- **Seed Color**: Emerald Green `#00C853`
- **Secondary**: Teal Accent `#1DE9B6`
- **Surface**: Dark Navy `#1A2332`
- **Scaffold Background**: Deep Navy `#0A1628`
- **AppBar**: Transparent, no elevation

### 9.2 Color Palette
| Usage | Color | Hex |
|---|---|---|
| Primary / Accent | Emerald Green | `#00C853` |
| Secondary | Teal Accent | `#1DE9B6` |
| Background | Deep Navy | `#0A1628` |
| Surface / Cards | Dark Navy | `#1A2332` |
| Sidebar | Darker Navy | `#0D1F35` |
| Gradient Start | Deep Navy | `#0A1628` |
| Gradient Mid | Navy Blue | `#0D2137` |
| Gradient End | Dark Forest | `#0A2818` |
| Error / Delete | Red Accent | `#FF5252` |
| Warning / Orange | Amber | `#FF6F00` |
| Info / Indigo | Indigo | `#3F51B5` |

### 9.3 Design Patterns Used
- **Glassmorphism**: Backdrop blur + semi-transparent containers (login page).
- **Gradient accents**: Logo circles, header banners, result indicators.
- **Glow effects**: BoxShadow with accent color opacity on key elements.
- **Micro-animations**: Fade transitions, slide transitions, scale animations, pulse effects.
- **Glass cards**: Semi-transparent containers with subtle borders (`Colors.white.withOpacity(0.06)`).
- **Responsive layout**: Mobile drawer ↔ Desktop sidebar at 700px breakpoint.

### 9.4 Component Styling
- **Cards**: Rounded corners (16px), subtle white border (10% opacity).
- **Buttons**: Rounded (12-14px), no elevation, accent green background.
- **Input fields**: Filled with 7% white opacity, 12px border radius, green focus border.
- **SnackBars**: Floating, rounded (10px), colored (green success / red error).
- **Dialogs**: Dark background (`#1A2332`), rounded (16-20px), custom styled.

---

## 10. Key Database Operations (DatabaseHelper API)

### Student Operations
| Method | Description |
|---|---|
| `addStudent(...)` | Insert new student with hashed password |
| `updateStudent(...)` | Update name, father/mother name, mobile |
| `changeStudentPassword(...)` | Update hashed password |
| `promoteStudent(rollNo)` | Increment semester by 1 |
| `deleteStudent(rollNo)` | Delete student and all their marks |
| `getStudent(rollNo)` | Get single student by roll number |
| `getAllStudents()` | Get all students |
| `getStudentsByCourseAndSemester(course, semester)` | Filter students |

### Course Operations
| Method | Description |
|---|---|
| `addCourse(name)` | Add a course (ignore duplicate) |
| `addCourseWithSemesters(name, semesterMap)` | Add course + semesters + subjects in transaction |
| `deleteCourse(name)` | Delete course only if no students enrolled |
| `getCourses()` | Get all courses |

### Semester & Subject Operations
| Method | Description |
|---|---|
| `getSemesters(courseName)` | Get semesters for a course (ordered) |
| `getSubjects(course)` | Get all subjects for a course |
| `getSubjectsBySemester(course, semester)` | Get subjects filtered by semester |
| `addSubject(course, semester, name)` | Add a subject |
| `deleteSubject(course, semester, name)` | Delete a subject |

### Marks Operations
| Method | Description |
|---|---|
| `saveMark(studentId, subject, marks, semesterNumber)` | Upsert marks (insert or update) |
| `getMarks(studentId)` | Get all marks for a student |
| `getMarksBySemester(studentId, semester)` | Get marks for specific semester |
| `getMarksMapBySemester(studentId, semester)` | Get marks as `{subject: marks}` map |
| `getMarksForSemester(studentId, course, semester)` | Alias for semester marks |

### Analytics Operations
| Method | Description |
|---|---|
| `getStudentCount()` | Total student count |
| `getCourseCount()` | Total course count |
| `getSubjectCount()` | Total subject count |
| `getResultStats()` | Pass/fail counts (student-level, avg ≥ 40) |
| `getStudentsByCourse()` | `{courseName: count}` map |
| `getTopStudents(limit)` | Top N students by average marks |

---

## 11. Data Flow Diagrams

### 11.1 Login Flow
```
User enters credentials
  → AuthService.loginStudent() / loginAdmin()
    → DatabaseHelper.getDatabase()
    → Query students/admin table
    → If match found:
      → SessionService.saveStudentSession() / saveAdminSession()
      → Navigate to Dashboard
    → If no match:
      → Show error SnackBar
```

### 11.2 Marks Entry Flow
```
Admin enters roll number
  → DatabaseHelper.getStudent(rollNo)
  → DatabaseHelper.getSubjectsBySemester(course, semester)
  → DatabaseHelper.getMarksMapBySemester(studentId, semester)
  → Display form with pre-filled marks
  → Admin enters/edits marks
  → saveMarks() → DatabaseHelper.saveMark() for each subject (upsert)
  → generateMarksheet() → Navigate to MarksheetView
    → Download PDF → MarksheetPdf.generate() → Printing.sharePdf()
```

### 11.3 Course Creation Flow
```
Admin enters course name
  → Adds semesters dynamically
  → Adds subjects per semester
  → saveCourse()
    → DatabaseHelper.addCourseWithSemesters()
      → Transaction:
        → INSERT courses
        → INSERT semesters (per semester)
        → INSERT subjects (per subject per semester)
```

---

## 12. Platform-Specific Configuration

| Platform | App Name | Bundle/Package ID | Notes |
|---|---|---|---|
| Android | AcadLink | `com.example.acadlink` | `build.gradle.kts`, `AndroidManifest.xml` |
| iOS | AcadLink | `com.example.acadlink` | `Info.plist` |
| macOS | AcadLink | `com.example.acadlink` | `AppInfo.xcconfig` |
| Windows | AcadLink | — | `CMakeLists.txt`, `main.cpp` |
| Linux | AcadLink | `com.example.acadlink` | `CMakeLists.txt`, `my_application.cc` |
| Web | AcadLink | — | `manifest.json`, `index.html` |

### Desktop Database Path
- Windows/macOS/Linux: `{current_directory}/acadlink.db` (file-based SQLite via FFI)
- Mobile: `{getDatabasesPath()}/acadlink.db` (standard sqflite)

---

## 13. Key Technical Decisions

1. **Offline-first**: No server/API; all data stored locally in SQLite. Suitable for single-institution deployment.
2. **Alphanumeric roll numbers**: `roll_no` stored as TEXT to support formats like "U2351037" alongside numeric "101".
3. **Semester-scoped marks**: Marks table includes `semester_number` enabling multi-semester academic history per student.
4. **Transaction-based course creation**: Courses, semesters, and subjects are inserted atomically.
5. **Upsert marks**: `saveMark()` checks for existing entry before insert/update — prevents duplicates.
6. **Device locking**: Desktop builds are tied to hardware ID to prevent unauthorized redistribution.
7. **SHA-256 hashing**: Student passwords hashed before storage; admin passwords currently plain text.
8. **Responsive design**: Single codebase adapts between mobile (drawer) and desktop (sidebar) at 700px breakpoint.

---

## 14. Feature Summary Table

| Module | Features |
|---|---|
| **Authentication** | Dual-role login (Student/Admin), SHA-256 password hashing, persistent sessions, device lock |
| **Course Management** | Add/delete courses, dynamic semester creation, subject management per semester |
| **Student Management** | Add/delete/edit students, alphanumeric roll numbers, duplicate detection, semester promotion |
| **Marks Management** | Per-subject marks entry (0-100), semester-scoped marks, upsert logic, pre-fill existing |
| **Marksheet** | On-screen preview, PDF generation, download/share/print, formal document layout |
| **Analytics** | Student/course/subject counts, pass/fail statistics, enrollment by course, top performers leaderboard |
| **Student Portal** | Profile view/edit, semester-wise academic view, circular progress indicator, password change |
| **UI/UX** | Material 3 dark theme, glassmorphism, micro-animations, responsive layout, gradient accents |

---

## 15. File Size Reference

| File | Lines | Size |
|---|---|---|
| `database_helper.dart` | 615 | 21.6 KB |
| `student_dashboard.dart` | 1036 | 37.8 KB |
| `admin_analytics_page.dart` | 894 | 37.0 KB |
| `add_student_page.dart` | 763 | 28.3 KB |
| `generate_marksheet_page.dart` | 720 | 28.5 KB |
| `add_course_page.dart` | 595 | 24.3 KB |
| `admin_dashboard_home.dart` | 624 | 24.2 KB |
| `marksheet_view.dart` | 426 | 15.7 KB |
| `login_page.dart` | 446 | 14.3 KB |
| `splash_screen.dart` | 413 | 12.2 KB |
| `marksheet_pdf.dart` | 316 | 10.4 KB |
| `edit_profile_page.dart` | 246 | 8.2 KB |
| `change_password_dialog.dart` | 255 | 8.1 KB |
| `admin_home.dart` | 286 | 9.1 KB |
| `main.dart` | 139 | 4.2 KB |
| `admin_marks_entry.dart` | 100 | 2.6 KB |
| `session_service.dart` | 51 | 2.2 KB |
| `grade_helper.dart` | 63 | 1.9 KB |
| `auth_service.dart` | 37 | 1.2 KB |
| `device_storage.dart` | 29 | 671 B |
| `device_lock.dart` | 19 | 482 B |
| `hash_helper.dart` | 10 | 220 B |

**Total**: ~22 Dart files, ~7,000+ lines of code.

---

## 16. How to Use This Document

Copy the entire content of this file and paste it into ChatGPT (or any AI) with a prompt like:

> "Based on the following project context, generate a detailed technical report/project report for a college submission on the AcadLink College Management System. Include sections on Introduction, Objectives, System Design, Database Design, Implementation, Screenshots description, Testing, and Conclusion."

This document contains everything the AI needs to understand the full scope, architecture, and implementation details of AcadLink.
