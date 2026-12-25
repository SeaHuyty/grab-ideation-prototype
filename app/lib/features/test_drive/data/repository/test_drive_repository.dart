import '../models/driver_story.dart';
import '../models/test_drive_event.dart';

/// Where the test drive screens get their data.
/// The mock is used now. An API version can replace it where
/// TestDriveEventsScreen is created.
abstract interface class TestDriveRepository {
  Future<List<TestDriveEvent>> getEvents();
  Future<List<DriverStory>> getStories();
}
