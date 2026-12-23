/// Thrown when a photo cannot be a fruit or vegetable, so no ripeness is shown.
class NotProduceException implements Exception {}

const notProduceMessage = 'Please upload a clear photo of a fruit or vegetable';

/// True for the "not_produce" class of the identification model, if it has one.
bool isNotProduceLabel(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[ -]'), '_') == 'not_produce';
