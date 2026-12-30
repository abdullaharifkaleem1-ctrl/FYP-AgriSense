/// Thrown when a photo cannot be a fruit or vegetable, so no ripeness is shown.
class NotProduceException implements Exception {}

const notProduceMessage = 'Please upload a clear photo of a fruit or vegetable';

/// True for the "not_produce" class of the identification model, if it has one.
bool isNotProduceLabel(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[ -]'), '_') == 'not_produce';

/// Thrown when a photo is too blurry to judge.
class BlurryPhotoException implements Exception {}

const blurryPhotoMessage =
    'This photo is too blurry. Hold the phone steady and try again.';

/// Lowest sharpness accepted. Only clearly blurred photos fall below it.
/// Keep in step with _MIN_SHARPNESS in backend/main.py.
const minSharpness = 15.0;
