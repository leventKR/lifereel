/// QA builds only (`--dart-define=QA_PLUS=true`, set by `lifereel-qa`'s
/// `python qa.py build --plus`): every user counts as a Plus subscriber so AI
/// personas can test Plus features (longer clips, own music, extra channels,
/// annual and 30 s films, no watermark) on an emulator without Play Store.
/// Release builds never set the flag.
const qaPlusEnabled = bool.fromEnvironment('QA_PLUS');
