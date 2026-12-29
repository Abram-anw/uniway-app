# UNIWAY — Backend API Contracts (Ready for Integration)

هذا المستند يوثق عقود الـ API والـ Repositories المجهّزة داخل التطبيق في `lib/core/api_contracts.dart` و`lib/repositories/`.

> **ملاحظة:** التطبيق يعمل حاليًا باستخدام `Mock*Repository` وبيانات تجريبية محلية فقط دون اتصال فعلي بأي خادم. عند تجهيز الـ Backend الحقيقي، يتم استبدال التنفيذات التجريبية بتنفيذات HTTP وتمريرها إلى `AppStateController`.

## Base URL

```text
${UNIWAY_API_BASE_URL}  (default: https://api.uniway.university.edu/v1)
```

## 1. Auth (`AuthRepository`)

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/auth/login` | `{ universityId, password }` | `{ token, studentId, role }` |
| POST | `/auth/logout` | — | `204 No Content` |
| POST | `/auth/forgot-password` | `{ universityId }` | `{ message }` |
| POST | `/auth/change-password` | `{ currentPassword, newPassword }` | `204 No Content` |

Error codes: `STAFF_WEB_ONLY (403)`, `INVALID_CREDENTIALS (401)`, `EMPTY_ID (400)`, `WEAK_PASSWORD (400)`.

## 2. Student Academic Data (`StudentRepository`)

| Method | Endpoint | Response |
|--------|----------|----------|
| GET | `/student/profile` | `StudentProfile` JSON |
| GET | `/student/courses` | `List<StudentCourse>` |
| GET | `/courses/available` | `List<AvailableCourse>` |
| POST | `/student/courses/register` | Body: `{ courseCodes: string[], semester }` |
| POST | `/student/courses/withdraw` | Body: `{ courseCode }` |
| GET | `/student/grades` | `List<SemesterRecord>` |
| GET | `/student/lectures` | `List<LectureCourse>` / `Map<courseCode, List<LectureFile>>` |

## 3. Requests — Three Separate Structures (`RequestsRepository`)

### A. Student Affairs Requests (Unified Form)
| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/requests/types` | — | `List<StudentRequestType>` |
| GET | `/requests` | — | `List<StudentRequestSubmission>` |
| GET | `/requests/:id` | — | `StudentRequestSubmission` |
| POST | `/requests` | `{ requestTypeId, requestKind: "student_affairs", formData: StudentAffairsFormData, uploadedFiles }` | `StudentRequestSubmission` |
| GET/POST | `/requests/:id/messages` | `{ text, attachmentId? }` | `ChatMsg` |
| POST | `/files/upload` | `multipart/form-data` (max 5MB: PDF/JPG/PNG) | `{ fileId, fileName, url }` |

### B. IT Support Requests (Separate Table / Permissions)
| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/it-requests` | — | `List<ITSupportRequest>` |
| GET | `/it-requests/:id` | — | `ITSupportRequest` |
| POST | `/it-requests` | `ITSupportRequest` (category, system, title, description, priority, preferredContactMethod, optional attachment) | `ITSupportRequest` |

Supported IT statuses: `newRequest (جديد)`, `underReview (قيد المراجعة)`, `inProgress (جاري العمل عليه)`, `needsInfo (يحتاج معلومات إضافية)`, `resolved (تم الحل)`, `closed (مغلق)`.

### C. Graduation Certificate Requests (Dedicated Schema)
| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/graduation-requests` | `GraduationCertificateRequest` (12 dedicated fields + mandatory `paymentReceiptFile`) | `StudentRequestSubmission` (`requestKind: "graduation"`) |
| GET | `/graduation-requests/:id` | — | `StudentRequestSubmission` |

## 4. High School Admissions (`AdmissionRepository`)

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/admissions/applications` | `{ fullName, nationalId, nominationCardFile }` | `AdmissionApplication` |
| GET | `/admissions/applications/track?nationalId=...&applicationNumber=...` | — | `AdmissionApplication` |

## 5. Notifications, Reminders & Services (`ServicesRepository`)

| Method | Endpoint | Response |
|--------|----------|----------|
| GET | `/notifications` | `List<AppNotification>` |
| PATCH | `/notifications/:id/read` | `204 No Content` |
| GET | `/reminders` | `List<ReminderItem>` |
| PUT | `/reminders/:id/subscription` | Body: `{ subscribed: bool }` |
| GET | `/procedures` | `List<Procedure>` |
| POST | `/procedures/reports` | Body: `{ procedureId, type, details }` |
| GET | `/campus/floors` | `Map<String, List<FloorRoom>>` |
| POST | `/assistant/chat` | Body: `{ message }` → `{ reply }` |
| GET | `/chats/doctors` | `List<DoctorContact>` |
| GET/POST | `/chats/doctors/:doctorId/messages` | `ChatMsg` |
| POST | `/feedback/rating` | Body: `{ stars, comment? }` |

## خطوات التبديل للـ Backend الحقيقي

1. أنشئ تنفيذات `HttpAuthRepository`, `HttpStudentRepository`, `HttpRequestsRepository`, إلخ.
2. مرر التنفيذات إلى `AppStateController(...)` في `lib/main.dart`.
3. لا تضع أي مفاتيح API داخل كود Flutter — استخدم متغيرات بيئة أو Proxy Server.
