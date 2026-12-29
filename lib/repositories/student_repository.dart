import '../core/api_contracts.dart';
import '../data/mock_seed_data.dart';
import '../models/course.dart';
import '../models/student_profile.dart';

/// عقد Repository بيانات الطالب الأكاديمية (الملف الشخصي، المقررات، الدرجات، المحاضرات).
abstract class StudentRepository {
  Future<ApiResult<StudentProfile>> getProfile();
  Future<ApiResult<List<StudentCourse>>> getEnrolledCourses();
  Future<ApiResult<List<AvailableCourse>>> getAvailableCourses();
  Future<ApiResult<List<SemesterRecord>>> getSemesterHistory();
  Future<ApiResult<List<LectureCourse>>> getLectureCourses();
  Future<ApiResult<List<LectureFile>>> getLecturesForCourse(String courseCode);
}

class MockStudentRepository implements StudentRepository {
  const MockStudentRepository();

  @override
  Future<ApiResult<StudentProfile>> getProfile() async =>
      ApiResult.success(MockSeedData.studentProfile);

  @override
  Future<ApiResult<List<StudentCourse>>> getEnrolledCourses() async =>
      ApiResult.success(List.of(MockSeedData.enrolledCourses));

  @override
  Future<ApiResult<List<AvailableCourse>>> getAvailableCourses() async =>
      ApiResult.success(List.of(MockSeedData.availableCourses));

  @override
  Future<ApiResult<List<SemesterRecord>>> getSemesterHistory() async =>
      ApiResult.success(List.of(MockSeedData.semesterHistory));

  @override
  Future<ApiResult<List<LectureCourse>>> getLectureCourses() async =>
      ApiResult.success(List.of(MockSeedData.lectureCourses));

  @override
  Future<ApiResult<List<LectureFile>>> getLecturesForCourse(
          String courseCode) async =>
      ApiResult.success(
        List.of(MockSeedData.lecturesByCourse[courseCode] ?? const []),
      );
}
