1. Me
2. Dastan
3. Nobody
4. Fingers
5. Fake me
6. Drawn Dastan


# Lab 10: Teachable Machine Classifier (`tm_classifier`) — Notes

## Checkpoint Questions & Answers

### 1. Why does `tflite_flutter` fail when running on Chrome (Web)?
- `tflite_flutter` relies on `dart:ffi` (`external ffi.Pointer<...>` structs and native C/C++ TensorFlow Lite libraries).
- Flutter Web compiles to JavaScript/WebAssembly rather than native machine code with `dart:ffi`, causing compilation errors (`Error: Only JS interop members may be 'external'.`).
- `tflite_flutter` is meant for native platforms (Android, iOS, Windows, macOS, Linux), not browser execution.

### 2. Why did `flutter run -d android` report no supported Android devices?
- Neither an Android emulator nor a physical Android device with USB debugging enabled was connected/running.
- `flutter doctor` also showed `[X] Android toolchain - Unable to locate Android SDK`, meaning the Android SDK/Android Studio environment still needs to be set up.

### 3. What issues prevented `flutter run -d windows` from succeeding on the first two tries?
1. **Symlink support:** Windows required **Developer Mode** enabled (`start ms-settings:developers`) so Flutter could create symlinks for plugins.
2. **Visual Studio toolchain:** `flutter doctor` reported `[X] Visual Studio` is not installed; building Windows desktop apps requires Visual Studio with the **"Desktop development with C++"** workload and default components.

### 4. How do you verify and target the right device in Flutter?
- Run `flutter doctor` to check SDK and toolchain status.
- Run `flutter devices` to list available device IDs.
- Launch on a valid native target with `flutter run -d <device_id>` (e.g., `windows` once VS C++ tools are installed, or an Android emulator/device once the Android SDK is configured).