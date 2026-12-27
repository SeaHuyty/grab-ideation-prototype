import '../models/driver_story.dart';
import '../models/test_drive_event.dart';

abstract interface class TestDriveRepository {
  Future<List<TestDriveEvent>> getEvents();
  Future<List<DriverStory>> getStories();
}
