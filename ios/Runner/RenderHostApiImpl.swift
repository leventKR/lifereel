import Flutter
import UIKit

/// Keeps the app alive for a short while if the user backgrounds it mid-render.
/// iOS grants ~30 s; long year renders may still be suspended and resume on return.
private final class BackgroundTask {
  private var id: UIBackgroundTaskIdentifier = .invalid

  static func begin(_ name: String) -> BackgroundTask {
    let task = BackgroundTask()
    let start = {
      task.id = UIApplication.shared.beginBackgroundTask(withName: name) { task.end() }
    }
    if Thread.isMainThread { start() } else { DispatchQueue.main.sync(execute: start) }
    return task
  }

  func end() {
    DispatchQueue.main.async {
      guard self.id != .invalid else { return }
      UIApplication.shared.endBackgroundTask(self.id)
      self.id = .invalid
    }
  }
}

/// Keeps the screen from auto-locking while a film renders. Auto-lock sends the
/// app to the background, where iOS stops GPU work (watermark, re-encode) and
/// the render fails. Counted, so overlapping jobs don't re-enable it early.
private enum ScreenAwake {
  private static var holds = 0

  static func acquire() {
    DispatchQueue.main.async {
      holds += 1
      UIApplication.shared.isIdleTimerDisabled = true
    }
  }

  static func release() {
    DispatchQueue.main.async {
      holds = max(holds - 1, 0)
      if holds == 0 { UIApplication.shared.isIdleTimerDisabled = false }
    }
  }
}

/// iOS counterpart of android/.../platform/RenderHostApiImpl.kt.
/// Month/span renders run on a serial queue instead of WorkManager; status is kept in memory.
final class RenderHostApiImpl: RenderHostApi {
  private let workQueue = DispatchQueue(label: "lifereel-render", qos: .userInitiated)
  private let jobQueue = DispatchQueue(label: "lifereel-render-jobs", qos: .userInitiated)
  private let lock = NSLock()
  private var statuses: [String: MonthRenderStatus] = [:]
  private var generations: [String: Int] = [:]

  func ping() throws -> String { "pong" }

  func preparePocInputs(completion: @escaping (Result<PreparePocInputsResult, Error>) -> Void) {
    run("preparePocInputs", completion) { try PocInputFactory.prepare() }
  }

  func normalize(request: NormalizeRequest, completion: @escaping (Result<NormalizeResult, Error>) -> Void) {
    run("normalize", completion) { try NormalizePipeline.normalize(request) }
  }

  func remuxMonth(request: RemuxRequest, completion: @escaping (Result<RemuxResult, Error>) -> Void) {
    run("remuxMonth", completion) { try MonthRemuxer.remux(request) }
  }

  func extractThumbnail(request: ThumbnailRequest, completion: @escaping (Result<ThumbnailResult, Error>) -> Void) {
    run("extractThumbnail", completion) { try ThumbnailExtractor.extract(request) }
  }

  func enqueueMonthRender(request: MonthRenderRequest, completion: @escaping (Result<MonthRenderStatus, Error>) -> Void) {
    let status = enqueue(
      name: "month-\(request.channelId)-\(request.yearMonth)",
      job: FilmJob(
        title: request.title, clips: request.clipPaths, output: request.outputPath,
        music: request.musicPath, musicStartMs: request.musicStartMs,
        variableDuration: false, watermark: request.watermark,
        slotsMs: request.clipDurationsMs
      )
    )
    completion(.success(status))
  }

  func getMonthRenderStatus(channelId: Int64, yearMonth: String, completion: @escaping (Result<MonthRenderStatus, Error>) -> Void) {
    completion(.success(status(for: "month-\(channelId)-\(yearMonth)")))
  }

  func enqueueSpanRender(request: SpanRenderRequest, completion: @escaping (Result<MonthRenderStatus, Error>) -> Void) {
    let status = enqueue(
      name: "span-\(request.channelId)-\(request.spanId)",
      job: FilmJob(
        title: request.title, clips: request.clipPaths, output: request.outputPath,
        music: request.musicPath, musicStartMs: request.musicStartMs,
        variableDuration: request.variableDuration, watermark: request.watermark,
        slotsMs: nil
      )
    )
    completion(.success(status))
  }

  func getSpanRenderStatus(channelId: Int64, spanId: String, completion: @escaping (Result<MonthRenderStatus, Error>) -> Void) {
    completion(.success(status(for: "span-\(channelId)-\(spanId)")))
  }

  // MARK: - Plumbing

  private func run<T>(
    _ name: String,
    _ completion: @escaping (Result<T, Error>) -> Void,
    _ body: @escaping () throws -> T
  ) {
    workQueue.async {
      let bg = BackgroundTask.begin("lifereel.\(name)")
      defer { bg.end() }
      let result: Result<T, Error>
      do {
        result = .success(try body())
      } catch {
        NSLog("[LifeReel] \(name) failed: \(error.localizedDescription)")
        result = .failure(
          PigeonError(code: "RenderError", message: error.localizedDescription, details: nil)
        )
      }
      DispatchQueue.main.async { completion(result) }
    }
  }

  private func status(for name: String) -> MonthRenderStatus {
    lock.lock()
    defer { lock.unlock() }
    return statuses[name] ?? FilmJob.idle
  }

  /// REPLACE semantics like WorkManager: a newer enqueue supersedes a queued one.
  private func enqueue(name: String, job: FilmJob) -> MonthRenderStatus {
    lock.lock()
    let generation = (generations[name] ?? 0) + 1
    generations[name] = generation
    statuses[name] = FilmJob.running
    lock.unlock()

    ScreenAwake.acquire()
    jobQueue.async { [weak self] in
      defer { ScreenAwake.release() }
      guard let self else { return }
      guard self.isCurrent(name, generation) else { return }
      let bg = BackgroundTask.begin("lifereel.\(name)")
      defer { bg.end() }
      let result = job.run()
      self.lock.lock()
      if self.generations[name] == generation {
        self.statuses[name] = result
      }
      self.lock.unlock()
    }
    return FilmJob.running
  }

  private func isCurrent(_ name: String, _ generation: Int) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return generations[name] == generation
  }
}

/// Port of MonthRenderWorker.doWork(): remux → optional music → optional watermark.
struct FilmJob {
  let title: String
  let clips: [String]
  let output: String
  let music: String?
  let musicStartMs: Int64
  let variableDuration: Bool
  let watermark: Bool
  let slotsMs: [Int64]?

  static let idle = MonthRenderStatus(
    state: "idle", outputPath: "", elapsedMs: 0, usedFallback: false,
    outputDurationUs: 0, message: "", playbackPath: ""
  )

  static let running = MonthRenderStatus(
    state: "running", outputPath: "", elapsedMs: 0, usedFallback: false,
    outputDurationUs: 0, message: "Birleştiriliyor", playbackPath: ""
  )

  static func failed(_ message: String) -> MonthRenderStatus {
    MonthRenderStatus(
      state: "failed", outputPath: "", elapsedMs: 0, usedFallback: false,
      outputDurationUs: 0, message: message, playbackPath: ""
    )
  }

  static func musicOutput(for dry: String) -> String {
    let url = URL(fileURLWithPath: dry)
    let base = url.deletingPathExtension().lastPathComponent
    return url.deletingLastPathComponent().appendingPathComponent("\(base)_music.mp4").path
  }

  static func watermarkOutput(for path: String) -> String {
    let url = URL(fileURLWithPath: path)
    var base = url.deletingPathExtension().lastPathComponent
    if base.hasSuffix("_music") { base = String(base.dropLast("_music".count)) }
    return url.deletingLastPathComponent().appendingPathComponent("\(base)_wm.mp4").path
  }

  func run() -> MonthRenderStatus {
    guard !clips.isEmpty else { return FilmJob.failed("Klip yok") }
    let musicKey = music.flatMap { $0.trimmingCharacters(in: .whitespaces).isEmpty ? nil : $0 }
    do {
      let remux = try MonthRemuxer.remux(
        RemuxRequest(clipPaths: clips, outputPath: output, forceFallback: false),
        variableDuration: variableDuration,
        slotsMs: slotsMs
      )
      let musicOut = FilmJob.musicOutput(for: remux.outputPath)
      var playback: String
      var elapsed = remux.elapsedMs
      var durationUs: Int64
      var message: String
      if let musicKey {
        let musicFile = try MusicBeds.resolve(musicKey)
        let mix = try MusicMixer.mix(
          filmPath: remux.outputPath, musicPath: musicFile, outputPath: musicOut,
          musicStartMs: max(musicStartMs, 0)
        )
        playback = mix.outputPath
        elapsed += mix.elapsedMs
        durationUs = mix.outputDurationUs
        message = "Müzikle hazır"
      } else {
        removeIfExists(musicOut)
        playback = remux.outputPath
        durationUs = remux.outputDurationUs
        message = "Hazır"
      }
      if watermark {
        let marked = FilmJob.watermarkOutput(for: playback)
        try WatermarkBurner.apply(input: playback, output: marked)
        // Keep the dry remux clean for year composition; only playback is marked.
        if playback != remux.outputPath { removeIfExists(playback) }
        playback = marked
        durationUs = Probe.durationUs(marked)
        message = musicKey == nil ? "Filigranlı hazır" : "Müzik + filigran"
      } else {
        removeIfExists(FilmJob.watermarkOutput(for: playback))
      }
      return MonthRenderStatus(
        state: "succeeded", outputPath: remux.outputPath, elapsedMs: elapsed,
        usedFallback: remux.usedFallback, outputDurationUs: durationUs,
        message: message, playbackPath: playback
      )
    } catch {
      NSLog("[LifeReel] film render failed: \(error.localizedDescription)")
      return FilmJob.failed(error.localizedDescription)
    }
  }
}
