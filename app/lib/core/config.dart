/// The backend's address. Change it with
/// localhost with your own IP, to let
/// emulator reaches a backend on the same computer.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:3000',
);

/// The driver the app acts as. In the product the Grab Driver app supplies
/// it. Change it with `--dart-define=DRIVER_ID=<id>` to test another driver;
/// the default is the driver the backend's seed script adds.
const driverId = String.fromEnvironment(
  'DRIVER_ID',
  defaultValue: '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60',
);
