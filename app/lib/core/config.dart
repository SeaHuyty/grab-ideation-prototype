/// The backend's address. Change it with
/// localhost with your own IP, to let
/// emulator reaches a backend on the same computer.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:3000',
);
