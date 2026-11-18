import AVFoundation
import CoreImage
import CryptoKit
import Flutter
import ImageIO
import UIKit

// iOS port of the Android Media3 render engine (android/.../render/*.kt).
// Same contract: 1080×1920, 30 fps, 1 s H.264 + AAC 48 kHz stereo lego clips,
// passthrough month/year remux, music bed mix and free-tier watermark.

// MARK: - Contract

enum ClipContract {
  static let width = 1080
  static let height = 1920
  static let frameRate: Int32 = 30
  static let durationMs: Int64 = 1_000
  static let videoBitrate = 12_000_000
  static let audioBitrate = 128_000
  static let audioSampleRate = 48_000
  static let audioChannels = 2
  /// 25 ms edge fade masks AAC frame-edge clicks at clip boundaries.
  static let fadeFrames = 48_000 * 25 / 1_000

  static var clipDuration: CMTime { CMTime(value: durationMs, timescale: 1_000) }

  /// Snaps a requested clip length to whole frames: 1200 ms → 36 frames.
  static func frameCount(forDurationMs requested: Int64) -> Int {
    let clamped = min(max(requested, 500), 5_000)
    return Int((clamped * Int64(frameRate) + 500) / 1_000)
  }

  /// 48 kHz / 30 fps = 1600 audio frames per video frame, so A/V lengths match exactly.
  static var audioFramesPerVideoFrame: Int { audioSampleRate / Int(frameRate) }

  static func videoSettings(width: Int = width, height: Int = height) -> [String: Any] {
    [
      AVVideoCodecKey: AVVideoCodecType.h264,
      AVVideoWidthKey: width,
      AVVideoHeightKey: height,
      AVVideoColorPropertiesKey: [
        AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
        AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
        AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
      ],
      AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: videoBitrate,
        AVVideoExpectedSourceFrameRateKey: Int(frameRate),
        AVVideoMaxKeyFrameIntervalKey: Int(frameRate),
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
        // No B-frames: keeps clip edges clean for passthrough concatenation.
        AVVideoAllowFrameReorderingKey: false,
      ],
    ]
  }

  static var aacSettings: [String: Any] {
    [
      AVFormatIDKey: kAudioFormatMPEG4AAC,
      AVSampleRateKey: audioSampleRate,
      AVNumberOfChannelsKey: audioChannels,
      AVEncoderBitRateKey: audioBitrate,
    ]
  }

  static var pcmReadSettings: [String: Any] {
    [
      AVFormatIDKey: kAudioFormatLinearPCM,
      AVSampleRateKey: audioSampleRate,
      AVNumberOfChannelsKey: audioChannels,
      AVLinearPCMBitDepthKey: 16,
      AVLinearPCMIsFloatKey: false,
      AVLinearPCMIsBigEndianKey: false,
      AVLinearPCMIsNonInterleaved: false,
    ]
  }
}

enum RenderContext {
  static let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
  static let ci = CIContext(options: [
    .workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
    .cacheIntermediates: false,
  ])
}

struct RenderError: LocalizedError {
  let message: String
  init(_ message: String) { self.message = message }
  var errorDescription: String? { message }
}

func elapsedMs(since start: Date) -> Int64 {
  Int64(Date().timeIntervalSince(start) * 1_000)
}

func prepareOutput(_ url: URL) throws {
  let fm = FileManager.default
  try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
  if fm.fileExists(atPath: url.path) {
    try fm.removeItem(at: url)
  }
}

func removeIfExists(_ path: String) {
  if FileManager.default.fileExists(atPath: path) {
    try? FileManager.default.removeItem(atPath: path)
  }
}

func openAsset(_ path: String) -> AVURLAsset {
  AVURLAsset(
    url: URL(fileURLWithPath: path),
    options: [AVURLAssetPreferPreciseDurationAndTimingKey: true]
  )
}

// MARK: - Effects

enum MotionEffect: Int, CaseIterable {
  case zoomIn = 0
  case zoomOut = 1
  case panLeft = 2
  case panRight = 3
  case tiltZoom = 4
}

struct EffectChoice {
  let motion: MotionEffect
  let fadeFromBlack: Bool
}

private struct SplitMix64 {
  var state: UInt64
  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
  }
}

enum EffectSelector {
  /// Java `String.hashCode()` so the seed is stable per day.
  static func javaHash(_ s: String) -> Int32 {
    var h: Int32 = 0
    for unit in s.utf16 {
      h = h &* 31 &+ Int32(unit)
    }
    return h
  }

  static func select(dayId: String, previousEffectId: Int?) -> EffectChoice {
    let seed = UInt64(bitPattern: Int64(javaHash(dayId)))
    let all = MotionEffect.allCases
    var rng = SplitMix64(state: seed)
    var idx = Int(rng.next() % UInt64(all.count))
    if let previous = previousEffectId, all[idx].rawValue == previous {
      idx = (idx + 1) % all.count
    }
    var fadeRng = SplitMix64(state: seed ^ 0xA5A5_A5A5)
    let fade = fadeRng.next() % 5 == 0
    return EffectChoice(motion: all[idx], fadeFromBlack: fade)
  }
}

enum FrameComposer {
  static var canvas: CGRect {
    CGRect(x: 0, y: 0, width: ClipContract.width, height: ClipContract.height)
  }

  /// Aspect-fill crop to 1080×1920, then Ken Burns motion, fade and date label.
  static func compose(
    source: CIImage,
    progress t: Double,
    frameIndex: Int,
    choice: EffectChoice,
    overlay: CIImage?
  ) -> CIImage {
    let w = canvas.width
    let h = canvas.height
    let e = source.extent
    let fill = max(w / e.width, h / e.height)
    var img = source
      .transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
      .transformed(by: CGAffineTransform(scaleX: fill, y: fill))
    img = img.transformed(
      by: CGAffineTransform(translationX: (w - e.width * fill) / 2, y: (h - e.height * fill) / 2)
    )

    let p = CGFloat(min(max(t, 0), 1))
    var scale: CGFloat = 1
    var panX: CGFloat = 0
    var degrees: CGFloat = 0
    switch choice.motion {
    case .zoomIn: scale = 1.00 + 0.08 * p
    case .zoomOut: scale = 1.08 - 0.08 * p
    case .panLeft:
      scale = 1.08
      panX = 0.06 - 0.12 * p
    case .panRight:
      scale = 1.08
      panX = -0.06 + 0.12 * p
    case .tiltZoom:
      scale = 1.10
      degrees = -2 + 4 * p
    }
    let cx = w / 2
    let cy = h / 2
    let motion = CGAffineTransform(translationX: -cx, y: -cy)
      .concatenating(CGAffineTransform(translationX: panX * w / 2, y: 0))
      .concatenating(CGAffineTransform(rotationAngle: degrees * .pi / 180))
      .concatenating(CGAffineTransform(scaleX: scale, y: scale))
      .concatenating(CGAffineTransform(translationX: cx, y: cy))
    img = img.transformed(by: motion)
    img = img.composited(over: CIImage(color: CIColor.black).cropped(to: canvas)).cropped(to: canvas)

    if choice.fadeFromBlack && frameIndex < 3 {
      let b = CGFloat(max(frameIndex, 0)) / 3
      img = img.applyingFilter(
        "CIColorMatrix",
        parameters: [
          "inputRVector": CIVector(x: b, y: 0, z: 0, w: 0),
          "inputGVector": CIVector(x: 0, y: b, z: 0, w: 0),
          "inputBVector": CIVector(x: 0, y: 0, z: b, w: 0),
          "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
        ]
      )
    }
    if let overlay {
      img = overlay.composited(over: img)
    }
    return img.cropped(to: canvas)
  }

  static func textImage(
    _ text: String,
    fontSize: CGFloat,
    alpha: CGFloat,
    padding: CGFloat
  ) -> CIImage? {
    guard !text.isEmpty else { return nil }
    let shadow = NSShadow()
    shadow.shadowColor = UIColor.black.withAlphaComponent(0.8)
    shadow.shadowOffset = CGSize(width: 2, height: 2)
    shadow.shadowBlurRadius = 6
    let attrs: [NSAttributedString.Key: Any] = [
      .font: UIFont.boldSystemFont(ofSize: fontSize),
      .foregroundColor: UIColor.white.withAlphaComponent(alpha),
      .shadow: shadow,
    ]
    let str = NSAttributedString(string: text, attributes: attrs)
    let size = str.size()
    let canvasSize = CGSize(
      width: ceil(size.width + padding * 2),
      height: ceil(size.height + padding * 2)
    )
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    let image = UIGraphicsImageRenderer(size: canvasSize, format: format).image { _ in
      str.draw(at: CGPoint(x: padding, y: padding))
    }
    guard let cg = image.cgImage else { return nil }
    return CIImage(cgImage: cg)
  }

  /// Date label anchored top-left (matches Android NDC anchor -0.92, 0.88).
  static func dateOverlay(_ label: String) -> CIImage? {
    guard let img = textImage(label, fontSize: 40, alpha: 1, padding: 12) else { return nil }
    let x = canvas.width * 0.04
    let top = canvas.height * 0.94
    return img.transformed(by: CGAffineTransform(translationX: x, y: top - img.extent.height))
  }
}

// MARK: - Media helpers

enum MediaIO {
  /// Upright, downsampled photo (EXIF orientation applied).
  static func loadPhoto(_ path: String, maxPixel: Int = 2400) throws -> CIImage {
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else {
      throw RenderError("Fotoğraf açılamadı: \((path as NSString).lastPathComponent)")
    }
    let opts: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixel,
      kCGImageSourceShouldCacheImmediately: true,
    ]
    guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else {
      throw RenderError("Fotoğraf çözülemedi: \((path as NSString).lastPathComponent)")
    }
    return CIImage(cgImage: cg)
  }

  static func orientation(for t: CGAffineTransform) -> CGImagePropertyOrientation {
    switch (t.a.rounded(), t.b.rounded(), t.c.rounded(), t.d.rounded()) {
    case (0, 1, -1, 0): return .right
    case (0, -1, 1, 0): return .left
    case (-1, 0, 0, -1): return .down
    case (-1, 0, 0, 1): return .upMirrored
    case (1, 0, 0, -1): return .downMirrored
    default: return .up
    }
  }

  /// Decodes interleaved s16 stereo 48 kHz PCM for [range]; zero-padded to [frames].
  static func readPCM(asset: AVAsset, range: CMTimeRange?, frames: Int) -> [Int16] {
    var out = [Int16](repeating: 0, count: frames * ClipContract.audioChannels)
    guard let track = asset.tracks(withMediaType: .audio).first,
          let reader = try? AVAssetReader(asset: asset)
    else { return out }
    let output = AVAssetReaderAudioMixOutput(
      audioTracks: [track],
      audioSettings: ClipContract.pcmReadSettings
    )
    guard reader.canAdd(output) else { return out }
    reader.add(output)
    if let range { reader.timeRange = range }
    guard reader.startReading() else { return out }
    var idx = 0
    while idx < out.count, let sb = output.copyNextSampleBuffer() {
      guard let block = CMSampleBufferGetDataBuffer(sb) else { continue }
      let length = CMBlockBufferGetDataLength(block)
      let count = length / 2
      if count == 0 { continue }
      var chunk = [Int16](repeating: 0, count: count)
      chunk.withUnsafeMutableBytes { raw in
        _ = CMBlockBufferCopyDataBytes(
          block, atOffset: 0, dataLength: length, destination: raw.baseAddress!
        )
      }
      let n = min(count, out.count - idx)
      out.replaceSubrange(idx..<(idx + n), with: chunk[0..<n])
      idx += n
    }
    reader.cancelReading()
    return out
  }

  static func applyEdgeFade(_ pcm: inout [Int16]) {
    let ch = ClipContract.audioChannels
    let frames = pcm.count / ch
    let fade = min(ClipContract.fadeFrames, frames / 2)
    guard fade > 0 else { return }
    for f in 0..<fade {
      let gain = Float(f) / Float(fade)
      for c in 0..<ch {
        let head = f * ch + c
        let tail = (frames - 1 - f) * ch + c
        pcm[head] = Int16(Float(pcm[head]) * gain)
        pcm[tail] = Int16(Float(pcm[tail]) * gain)
      }
    }
  }

  static func makePCMSampleBuffer(
    _ pcm: UnsafeBufferPointer<Int16>,
    startFrame: Int,
    frameCount: Int
  ) throws -> CMSampleBuffer {
    let ch = ClipContract.audioChannels
    var asbd = AudioStreamBasicDescription(
      mSampleRate: Float64(ClipContract.audioSampleRate),
      mFormatID: kAudioFormatLinearPCM,
      mFormatFlags: kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked,
      mBytesPerPacket: UInt32(2 * ch),
      mFramesPerPacket: 1,
      mBytesPerFrame: UInt32(2 * ch),
      mChannelsPerFrame: UInt32(ch),
      mBitsPerChannel: 16,
      mReserved: 0
    )
    var format: CMAudioFormatDescription?
    var status = CMAudioFormatDescriptionCreate(
      allocator: kCFAllocatorDefault, asbd: &asbd, layoutSize: 0, layout: nil,
      magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &format
    )
    guard status == noErr, let format else { throw RenderError("PCM format oluşturulamadı") }

    let byteCount = frameCount * 2 * ch
    var block: CMBlockBuffer?
    status = CMBlockBufferCreateWithMemoryBlock(
      allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: byteCount,
      blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0,
      dataLength: byteCount, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block
    )
    guard status == noErr, let block else { throw RenderError("PCM tamponu oluşturulamadı") }
    let base = pcm.baseAddress!.advanced(by: startFrame * ch)
    status = CMBlockBufferReplaceDataBytes(
      with: UnsafeRawPointer(base), blockBuffer: block, offsetIntoDestination: 0,
      dataLength: byteCount
    )
    guard status == noErr else { throw RenderError("PCM kopyalanamadı") }

    var sample: CMSampleBuffer?
    status = CMAudioSampleBufferCreateReadyWithPacketDescriptions(
      allocator: kCFAllocatorDefault, dataBuffer: block, formatDescription: format,
      sampleCount: frameCount,
      presentationTimeStamp: CMTime(
        value: CMTimeValue(startFrame), timescale: CMTimeScale(ClipContract.audioSampleRate)
      ),
      packetDescriptions: nil, sampleBufferOut: &sample
    )
    guard status == noErr, let sample else { throw RenderError("PCM örneği oluşturulamadı") }
    return sample
  }

  static func export(
    _ asset: AVAsset,
    preset: String,
    to url: URL,
    fileType: AVFileType,
    timeRange: CMTimeRange? = nil,
    audioMix: AVAudioMix? = nil,
    videoComposition: AVVideoComposition? = nil
  ) throws {
    try prepareOutput(url)
    guard let session = AVAssetExportSession(asset: asset, presetName: preset) else {
      throw RenderError("Dışa aktarma oturumu açılamadı (\(preset))")
    }
    session.outputURL = url
    session.outputFileType = fileType
    session.shouldOptimizeForNetworkUse = true
    if let timeRange { session.timeRange = timeRange }
    if let audioMix { session.audioMix = audioMix }
    if let videoComposition { session.videoComposition = videoComposition }
    let done = DispatchSemaphore(value: 0)
    session.exportAsynchronously { done.signal() }
    done.wait()
    guard session.status == .completed else {
      try? FileManager.default.removeItem(at: url)
      throw RenderError(session.error?.localizedDescription ?? "Dışa aktarma başarısız")
    }
  }
}

// MARK: - Probe / fingerprint

struct Fingerprint {
  let videoMime: String
  let width: Int
  let height: Int
  let audioMime: String
  let sampleRate: Int
  let channelCount: Int
  let csd0Hash: String
  let profileLevel: String?

  func compatible(with other: Fingerprint) -> Bool {
    videoMime == other.videoMime && width == other.width && height == other.height
      && audioMime == other.audioMime && sampleRate == other.sampleRate
      && channelCount == other.channelCount && csd0Hash == other.csd0Hash
  }

  var dto: CodecFingerprintDto {
    CodecFingerprintDto(
      videoMime: videoMime, width: Int64(width), height: Int64(height),
      audioMime: audioMime, sampleRate: Int64(sampleRate), channelCount: Int64(channelCount),
      csd0Hash: csd0Hash, profileLevel: profileLevel
    )
  }
}

enum Probe {
  static func fourCC(_ code: FourCharCode) -> String {
    let bytes = [24, 16, 8, 0].map { UInt8((code >> UInt32($0)) & 0xFF) }
    return String(bytes: bytes, encoding: .ascii)?.trimmingCharacters(in: .whitespaces) ?? "\(code)"
  }

  static func hasVideoAndAudio(_ path: String) -> (Bool, Bool) {
    let asset = openAsset(path)
    return (
      !asset.tracks(withMediaType: .video).isEmpty,
      !asset.tracks(withMediaType: .audio).isEmpty
    )
  }

  static func durationUs(_ path: String) -> Int64 {
    let asset = openAsset(path)
    var maxEnd = asset.duration
    for track in asset.tracks where track.timeRange.end > maxEnd {
      maxEnd = track.timeRange.end
    }
    let seconds = CMTimeGetSeconds(maxEnd)
    return seconds.isFinite ? Int64(seconds * 1_000_000) : 0
  }

  static func fingerprint(_ path: String) throws -> Fingerprint {
    let asset = openAsset(path)
    let name = (path as NSString).lastPathComponent
    guard let vt = asset.tracks(withMediaType: .video).first, !vt.formatDescriptions.isEmpty else {
      throw RenderError("Missing video track in \(name)")
    }
    guard let at = asset.tracks(withMediaType: .audio).first, !at.formatDescriptions.isEmpty else {
      throw RenderError("Missing audio track in \(name)")
    }
    let vfd = vt.formatDescriptions[0] as! CMFormatDescription
    let afd = at.formatDescriptions[0] as! CMFormatDescription

    let vCode = fourCC(CMFormatDescriptionGetMediaSubType(vfd))
    let videoMime: String
    switch vCode {
    case "avc1", "avc3": videoMime = "video/avc"
    case "hvc1", "hev1": videoMime = "video/hevc"
    default: videoMime = "video/\(vCode)"
    }
    let aCode = fourCC(CMFormatDescriptionGetMediaSubType(afd))
    let audioMime = aCode == "aac" ? "audio/mp4a-latm" : "audio/\(aCode)"
    let dims = CMVideoFormatDescriptionGetDimensions(vfd)
    let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(afd)?.pointee

    var hash = "none"
    var profileLevel: String?
    if let atoms = CMFormatDescriptionGetExtension(
      vfd, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms
    ) as? NSDictionary {
      let config = (atoms["avcC"] as? Data) ?? (atoms["hvcC"] as? Data)
      if let config {
        hash = SHA256.hash(data: config).map { String(format: "%02x", $0) }.joined()
        hash = String(hash.prefix(16))
        if atoms["avcC"] != nil, config.count > 3 {
          profileLevel = "\(config[config.startIndex + 1])/\(config[config.startIndex + 3])"
        }
      }
    }
    return Fingerprint(
      videoMime: videoMime, width: Int(dims.width), height: Int(dims.height),
      audioMime: audioMime, sampleRate: Int(asbd?.mSampleRate ?? 0),
      channelCount: Int(asbd?.mChannelsPerFrame ?? 0), csd0Hash: hash, profileLevel: profileLevel
    )
  }
}

// MARK: - Clip writer

enum ClipWriter {
  /// Encodes [frameCount] CoreImage frames plus interleaved s16 stereo PCM into an MP4.
  static func write(
    to url: URL,
    frameCount: Int,
    pcm: [Int16],
    frame: @escaping (Int) throws -> CIImage
  ) throws {
    try prepareOutput(url)
    let w = ClipContract.width
    let h = ClipContract.height
    let fps = ClipContract.frameRate
    let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
    let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: ClipContract.videoSettings())
    videoInput.expectsMediaDataInRealTime = false
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: videoInput,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: w,
        kCVPixelBufferHeightKey as String: h,
        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
      ]
    )
    let audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: ClipContract.aacSettings)
    audioInput.expectsMediaDataInRealTime = false
    guard writer.canAdd(videoInput), writer.canAdd(audioInput) else {
      throw RenderError("Yazıcı girişleri eklenemedi")
    }
    writer.add(videoInput)
    writer.add(audioInput)
    guard writer.startWriting() else {
      throw writer.error ?? RenderError("Yazıcı başlatılamadı")
    }
    writer.startSession(atSourceTime: .zero)

    let lock = NSLock()
    var firstError: Error?
    func record(_ error: Error) {
      lock.lock()
      if firstError == nil { firstError = error }
      lock.unlock()
    }
    func failed() -> Bool {
      lock.lock()
      defer { lock.unlock() }
      return firstError != nil
    }

    let group = DispatchGroup()

    // Video
    group.enter()
    var frameIndex = 0
    var videoDone = false
    let videoQueue = DispatchQueue(label: "lifereel.writer.video")
    videoInput.requestMediaDataWhenReady(on: videoQueue) {
      if videoDone { return }
      while videoInput.isReadyForMoreMediaData {
        if frameIndex >= frameCount || failed() {
          videoDone = true
          videoInput.markAsFinished()
          group.leave()
          return
        }
        do {
          let image = try autoreleasepool { try frame(frameIndex) }
          guard let pool = adaptor.pixelBufferPool else {
            throw writer.error ?? RenderError("Piksel havuzu yok")
          }
          var buffer: CVPixelBuffer?
          CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer)
          guard let buffer else { throw RenderError("Piksel tamponu ayrılamadı") }
          RenderContext.ci.render(
            image, to: buffer,
            bounds: CGRect(x: 0, y: 0, width: w, height: h),
            colorSpace: RenderContext.sRGB
          )
          let pts = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
          guard adaptor.append(buffer, withPresentationTime: pts) else {
            throw writer.error ?? RenderError("Video karesi yazılamadı")
          }
          frameIndex += 1
        } catch {
          record(error)
          videoDone = true
          videoInput.markAsFinished()
          group.leave()
          return
        }
      }
    }

    // Audio
    group.enter()
    let ch = ClipContract.audioChannels
    let totalFrames = pcm.count / ch
    var audioFrame = 0
    var audioDone = false
    let audioQueue = DispatchQueue(label: "lifereel.writer.audio")
    audioInput.requestMediaDataWhenReady(on: audioQueue) {
      if audioDone { return }
      while audioInput.isReadyForMoreMediaData {
        if audioFrame >= totalFrames || failed() {
          audioDone = true
          audioInput.markAsFinished()
          group.leave()
          return
        }
        let n = min(1_024, totalFrames - audioFrame)
        do {
          let sample = try pcm.withUnsafeBufferPointer { ptr in
            try MediaIO.makePCMSampleBuffer(ptr, startFrame: audioFrame, frameCount: n)
          }
          guard audioInput.append(sample) else {
            throw writer.error ?? RenderError("Ses örneği yazılamadı")
          }
          audioFrame += n
        } catch {
          record(error)
          audioDone = true
          audioInput.markAsFinished()
          group.leave()
          return
        }
      }
    }

    group.wait()
    if let error = firstError {
      writer.cancelWriting()
      try? FileManager.default.removeItem(at: url)
      throw error
    }
    writer.endSession(atSourceTime: CMTime(value: CMTimeValue(frameCount), timescale: fps))
    let finished = DispatchSemaphore(value: 0)
    writer.finishWriting { finished.signal() }
    finished.wait()
    guard writer.status == .completed else {
      try? FileManager.default.removeItem(at: url)
      throw writer.error ?? RenderError("Klip yazılamadı")
    }
  }
}

// MARK: - Normalize

/// Sequential frame reader that returns the latest frame at or before `t`.
private final class VideoFrameSource {
  private let reader: AVAssetReader
  private let output: AVAssetReaderTrackOutput
  private let orientation: CGImagePropertyOrientation
  private let startSeconds: Double
  private var current: CIImage?
  private var pending: (Double, CIImage)?
  private var exhausted = false

  init(asset: AVAsset, track: AVAssetTrack, range: CMTimeRange) throws {
    reader = try AVAssetReader(asset: asset)
    output = AVAssetReaderTrackOutput(
      track: track,
      outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
    )
    output.alwaysCopiesSampleData = false
    guard reader.canAdd(output) else { throw RenderError("Video okunamıyor") }
    reader.add(output)
    reader.timeRange = range
    orientation = MediaIO.orientation(for: track.preferredTransform)
    startSeconds = CMTimeGetSeconds(range.start)
    guard reader.startReading() else {
      throw reader.error ?? RenderError("Video okuma başlatılamadı")
    }
  }

  deinit {
    reader.cancelReading()
  }

  private func readNext() -> (Double, CIImage)? {
    while let sb = output.copyNextSampleBuffer() {
      guard let pb = CMSampleBufferGetImageBuffer(sb) else { continue }
      let pts = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sb)) - startSeconds
      var img = CIImage(cvPixelBuffer: pb).oriented(orientation)
      img = img.transformed(by: CGAffineTransform(translationX: -img.extent.minX, y: -img.extent.minY))
      return (pts, img)
    }
    return nil
  }

  func image(at t: Double) -> CIImage? {
    while !exhausted {
      if pending == nil {
        pending = readNext()
        if pending == nil {
          exhausted = true
          break
        }
      }
      if let next = pending, current == nil || next.0 <= t + 0.001 {
        current = next.1
        pending = nil
      } else {
        break
      }
    }
    return current
  }
}

enum NormalizePipeline {
  static func normalize(_ request: NormalizeRequest) throws -> NormalizeResult {
    let started = Date()
    let output = URL(fileURLWithPath: request.outputPath)
    let choice = EffectSelector.select(
      dayId: request.dayId,
      previousEffectId: request.previousEffectId.map { Int($0) }
    )
    let overlay = FrameComposer.dateOverlay(request.dateLabel)
    let fps = Int(ClipContract.frameRate)
    let frameCount = ClipContract.frameCount(forDurationMs: request.durationMs)
    let audioFrames = frameCount * ClipContract.audioFramesPerVideoFrame
    let clipSeconds = Double(frameCount) / Double(fps)

    if request.isPhoto {
      let paths = Array(([request.inputPath] + (request.extraPhotoPaths ?? [])).prefix(5))
      let images = try paths.map { try MediaIO.loadPhoto($0) }
      let silent = [Int16](repeating: 0, count: audioFrames * ClipContract.audioChannels)
      try ClipWriter.write(to: output, frameCount: frameCount, pcm: silent) { i in
        let t = Double(i) / Double(frameCount)
        let slot = min(images.count - 1, Int(t * Double(images.count)))
        return FrameComposer.compose(
          source: images[slot], progress: t, frameIndex: i, choice: choice, overlay: overlay
        )
      }
    } else {
      let asset = openAsset(request.inputPath)
      guard let track = asset.tracks(withMediaType: .video).first else {
        throw RenderError("Videoda görüntü izi yok")
      }
      let total = asset.duration
      let maxStart = max(CMTimeGetSeconds(total) - clipSeconds, 0)
      let startSec = min(max(Double(request.startMs) / 1_000, 0), maxStart)
      let range = CMTimeRange(
        start: CMTime(seconds: startSec, preferredTimescale: 600),
        duration: CMTime(value: CMTimeValue(frameCount), timescale: ClipContract.frameRate)
      )
      var pcm = MediaIO.readPCM(asset: asset, range: range, frames: audioFrames)
      MediaIO.applyEdgeFade(&pcm)
      let source = try VideoFrameSource(asset: asset, track: track, range: range)
      try ClipWriter.write(to: output, frameCount: frameCount, pcm: pcm) { i in
        let seconds = Double(i) / Double(fps)
        guard let img = source.image(at: seconds) else {
          throw RenderError("Videodan kare okunamadı")
        }
        return FrameComposer.compose(
          source: img, progress: Double(i) / Double(frameCount), frameIndex: i,
          choice: choice, overlay: overlay
        )
      }
    }

    let (hasVideo, hasAudio) = Probe.hasVideoAndAudio(output.path)
    guard hasVideo else { throw RenderError("Normalized clip missing video track") }
    guard hasAudio else { throw RenderError("Normalized clip missing audio track") }
    let fingerprint = try Probe.fingerprint(output.path)
    return NormalizeResult(
      outputPath: output.path,
      elapsedMs: elapsedMs(since: started),
      effectId: Int64(choice.motion.rawValue),
      hasVideoTrack: hasVideo,
      hasAudioTrack: hasAudio,
      fingerprint: fingerprint.dto,
      durationUs: Probe.durationUs(output.path)
    )
  }
}

// MARK: - Remux

enum MonthRemuxer {
  /// [slotsMs] (one per clip) places clips back to back with those exact lengths.
  /// Without it: 1s grid, or real file durations when [variableDuration].
  static func remux(
    _ request: RemuxRequest,
    variableDuration: Bool = false,
    slotsMs: [Int64]? = nil
  ) throws -> RemuxResult {
    let started = Date()
    let clips = request.clipPaths
    guard !clips.isEmpty else { throw RenderError("No clips to remux") }
    for clip in clips where !FileManager.default.fileExists(atPath: clip) {
      throw RenderError("Missing clip: \(clip)")
    }
    let output = URL(fileURLWithPath: request.outputPath)
    let prints = try clips.map { try Probe.fingerprint($0) }
    let compatible = prints.allSatisfy { $0.compatible(with: prints[0]) }
    var usedFallback = request.forceFallback || !compatible
    let slots: [CMTime]? = slotsMs.flatMap { ms in
      ms.count == clips.count
        ? ms.map {
          CMTime(
            value: CMTimeValue(ClipContract.frameCount(forDurationMs: $0)),
            timescale: ClipContract.frameRate
          )
        }
        : nil
    }
    let composition = try buildComposition(clips, variableDuration: variableDuration, slots: slots)

    if usedFallback {
      NSLog("[LifeReel] remux fallback (force=\(request.forceFallback), compatible=\(compatible))")
      try MediaIO.export(composition, preset: AVAssetExportPresetHighestQuality, to: output, fileType: .mp4)
    } else {
      do {
        try MediaIO.export(composition, preset: AVAssetExportPresetPassthrough, to: output, fileType: .mp4)
      } catch {
        NSLog("[LifeReel] passthrough remux failed: \(error.localizedDescription); re-encoding")
        try MediaIO.export(composition, preset: AVAssetExportPresetHighestQuality, to: output, fileType: .mp4)
        usedFallback = true
      }
    }
    return RemuxResult(
      outputPath: output.path,
      elapsedMs: elapsedMs(since: started),
      usedFallback: usedFallback,
      outputDurationUs: Probe.durationUs(output.path)
    )
  }

  private static func buildComposition(
    _ clips: [String],
    variableDuration: Bool,
    slots: [CMTime]?
  ) throws -> AVMutableComposition {
    let composition = AVMutableComposition()
    guard let video = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
          let audio = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
    else { throw RenderError("Kompozisyon izi eklenemedi") }

    var cursor = CMTime.zero
    for (index, path) in clips.enumerated() {
      let asset = openAsset(path)
      guard let vt = asset.tracks(withMediaType: .video).first else {
        throw RenderError("Clip missing tracks: \((path as NSString).lastPathComponent)")
      }
      let slot: CMTime
      if let slots {
        slot = slots[index]
      } else if variableDuration {
        slot = CMTimeMaximum(asset.duration, CMTime(value: 1, timescale: 1_000))
      } else {
        slot = ClipContract.clipDuration
      }
      let vDur = CMTimeMinimum(slot, vt.timeRange.duration)
      try video.insertTimeRange(CMTimeRange(start: vt.timeRange.start, duration: vDur), of: vt, at: cursor)
      if index == 0 { video.preferredTransform = vt.preferredTransform }
      if vDur < slot {
        video.insertEmptyTimeRange(CMTimeRange(start: cursor + vDur, duration: slot - vDur))
      }
      if let at = asset.tracks(withMediaType: .audio).first {
        let aDur = CMTimeMinimum(slot, at.timeRange.duration)
        try audio.insertTimeRange(CMTimeRange(start: at.timeRange.start, duration: aDur), of: at, at: cursor)
        if aDur < slot {
          audio.insertEmptyTimeRange(CMTimeRange(start: cursor + aDur, duration: slot - aDur))
        }
      } else {
        audio.insertEmptyTimeRange(CMTimeRange(start: cursor, duration: slot))
      }
      cursor = cursor + slot
    }
    return composition
  }
}

// MARK: - Music

enum MusicBeds {
  private static let known: Set<String> = ["memories", "golden_hour", "uplift"]

  static func resolve(_ key: String) throws -> String {
    guard key.hasPrefix("bed:") else {
      guard FileManager.default.fileExists(atPath: key) else {
        throw RenderError("Müzik dosyası yok: \(key)")
      }
      return key
    }
    let id = String(key.dropFirst(4))
    guard known.contains(id) else { throw RenderError("Bilinmeyen parça: \(id)") }
    let assetKey = FlutterDartProject.lookupKey(forAsset: "assets/audio/\(id).mp3")
    guard let path = Bundle.main.path(forResource: assetKey, ofType: nil) else {
      throw RenderError("Müzik varlığı bulunamadı: \(id)")
    }
    return path
  }
}

/// Keeps the film video track (passthrough) and replaces audio with
/// film audio ducked to 20% + music bed (looped / trimmed from musicStartMs, faded).
enum MusicMixer {
  static let duck: Float = 0.2

  struct MixResult {
    let outputPath: String
    let elapsedMs: Int64
    let outputDurationUs: Int64
  }

  static func mix(filmPath: String, musicPath: String, outputPath: String, musicStartMs: Int64) throws -> MixResult {
    let started = Date()
    let film = openAsset(filmPath)
    let music = openAsset(musicPath)
    guard let filmVideo = film.tracks(withMediaType: .video).first else { throw RenderError("Film yok") }
    guard let musicTrack = music.tracks(withMediaType: .audio).first else {
      throw RenderError("Müzik dosyası okunamadı")
    }
    let filmDur = filmVideo.timeRange.duration
    let musicDur = musicTrack.timeRange.duration
    guard filmDur > .zero, musicDur > CMTime(value: 1, timescale: 10) else {
      throw RenderError("Müzik çok kısa")
    }

    // 1) Audio-only composition → M4A with ducking + fades.
    let audioComp = AVMutableComposition()
    var params: [AVMutableAudioMixInputParameters] = []
    if let filmAudio = film.tracks(withMediaType: .audio).first,
       let track = audioComp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) {
      let dur = CMTimeMinimum(filmDur, filmAudio.timeRange.duration)
      try track.insertTimeRange(CMTimeRange(start: filmAudio.timeRange.start, duration: dur), of: filmAudio, at: .zero)
      let p = AVMutableAudioMixInputParameters(track: track)
      p.setVolume(duck, at: .zero)
      params.append(p)
    }
    guard let musicComp = audioComp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
      throw RenderError("Müzik izi eklenemedi")
    }
    var offset = CMTime(value: max(musicStartMs, 0), timescale: 1_000)
    if offset >= musicDur { offset = .zero }
    var cursor = CMTime.zero
    while cursor < filmDur {
      let segStart = musicTrack.timeRange.start + offset
      let len = CMTimeMinimum(musicDur - offset, filmDur - cursor)
      guard len > .zero else { break }
      try musicComp.insertTimeRange(CMTimeRange(start: segStart, duration: len), of: musicTrack, at: cursor)
      cursor = cursor + len
      offset = .zero
    }
    let mp = AVMutableAudioMixInputParameters(track: musicComp)
    let filmSec = CMTimeGetSeconds(filmDur)
    let fadeIn = CMTime(seconds: min(0.4, filmSec), preferredTimescale: 600)
    let fadeOut = CMTime(seconds: max(min(2.5, filmSec * 0.25), 0.05), preferredTimescale: 600)
    mp.setVolumeRamp(fromStartVolume: 0, toEndVolume: 1, timeRange: CMTimeRange(start: .zero, duration: fadeIn))
    mp.setVolumeRamp(fromStartVolume: 1, toEndVolume: 0, timeRange: CMTimeRange(start: filmDur - fadeOut, duration: fadeOut))
    params.append(mp)
    let audioMix = AVMutableAudioMix()
    audioMix.inputParameters = params

    let output = URL(fileURLWithPath: outputPath)
    let mixedAudio = output.deletingLastPathComponent()
      .appendingPathComponent(output.deletingPathExtension().lastPathComponent + "_mixtmp.m4a")
    defer { try? FileManager.default.removeItem(at: mixedAudio) }
    try MediaIO.export(
      audioComp, preset: AVAssetExportPresetAppleM4A, to: mixedAudio, fileType: .m4a,
      timeRange: CMTimeRange(start: .zero, duration: filmDur), audioMix: audioMix
    )

    // 2) Film video (passthrough) + mixed audio.
    let muxed = AVMutableComposition()
    guard let v = muxed.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
          let a = muxed.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
    else { throw RenderError("Kompozisyon izi eklenemedi") }
    try v.insertTimeRange(filmVideo.timeRange, of: filmVideo, at: .zero)
    v.preferredTransform = filmVideo.preferredTransform
    let mixedAsset = openAsset(mixedAudio.path)
    guard let mixedTrack = mixedAsset.tracks(withMediaType: .audio).first else {
      throw RenderError("Karışık ses okunamadı")
    }
    let aDur = CMTimeMinimum(filmDur, mixedTrack.timeRange.duration)
    try a.insertTimeRange(CMTimeRange(start: mixedTrack.timeRange.start, duration: aDur), of: mixedTrack, at: .zero)
    try MediaIO.export(muxed, preset: AVAssetExportPresetPassthrough, to: output, fileType: .mp4)

    return MixResult(
      outputPath: output.path,
      elapsedMs: elapsedMs(since: started),
      outputDurationUs: Probe.durationUs(output.path)
    )
  }
}

// MARK: - Watermark

/// Burns a quiet "LifeReel" mark (bottom-right) into the free-tier playback file.
enum WatermarkBurner {
  static func apply(input: String, output: String) throws {
    guard FileManager.default.fileExists(atPath: input) else { throw RenderError("Filigran girdisi yok") }
    let asset = openAsset(input)
    guard let vt = asset.tracks(withMediaType: .video).first else { throw RenderError("Filigran girdisi yok") }
    let natural = vt.naturalSize.applying(vt.preferredTransform)
    let width = abs(natural.width)
    let height = abs(natural.height)
    guard let base = FrameComposer.textImage(
      "LifeReel", fontSize: max(width * 0.044, 18), alpha: 0.63, padding: 16
    ) else { throw RenderError("Filigran oluşturulamadı") }
    let mark = base.transformed(
      by: CGAffineTransform(translationX: width * 0.91 - base.extent.width, y: height * 0.06)
    )
    let composition = AVMutableVideoComposition(asset: asset) { request in
      let src = request.sourceImage
      let out = mark.composited(over: src).cropped(to: src.extent)
      request.finish(with: out, context: RenderContext.ci)
    }
    do {
      try MediaIO.export(
        asset, preset: AVAssetExportPresetHighestQuality, to: URL(fileURLWithPath: output),
        fileType: .mp4, videoComposition: composition
      )
      NSLog("[LifeReel] watermark -> \((output as NSString).lastPathComponent)")
    } catch {
      removeIfExists(output)
      throw error
    }
  }
}

// MARK: - Thumbnail

enum ThumbnailExtractor {
  static func extract(_ request: ThumbnailRequest) throws -> ThumbnailResult {
    guard FileManager.default.fileExists(atPath: request.clipPath) else {
      throw RenderError("Clip missing: \(request.clipPath)")
    }
    let output = URL(fileURLWithPath: request.outputPath)
    try prepareOutput(output)
    let generator = AVAssetImageGenerator(asset: openAsset(request.clipPath))
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: Int(request.maxWidth), height: Int(request.maxHeight))
    let at = CMTime(value: request.atMs ?? 0, timescale: 1000)
    let cg = try generator.copyCGImage(at: at, actualTime: nil)
    let quality = CGFloat(min(max(request.quality, 40), 95)) / 100
    guard let data = UIImage(cgImage: cg).jpegData(compressionQuality: quality) else {
      throw RenderError("JPEG compress failed")
    }
    try data.write(to: output, options: .atomic)
    return ThumbnailResult(outputPath: output.path, width: Int64(cg.width), height: Int64(cg.height))
  }
}

// MARK: - PoC inputs

enum PocInputFactory {
  static func prepare() throws -> PreparePocInputsResult {
    let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    let workDir = caches.appendingPathComponent("lifereel_poc")
    try? FileManager.default.removeItem(at: workDir)
    let inputs = workDir.appendingPathComponent("inputs")
    try FileManager.default.createDirectory(at: inputs, withIntermediateDirectories: true)

    let colors: [UIColor] = [
      UIColor(red: 0xE7 / 255, green: 0x4C / 255, blue: 0x3C / 255, alpha: 1),
      UIColor(red: 0x34 / 255, green: 0x98 / 255, blue: 0xDB / 255, alpha: 1),
      UIColor(red: 0x2E / 255, green: 0xCC / 255, blue: 0x71 / 255, alpha: 1),
      UIColor(red: 0xF1 / 255, green: 0xC4 / 255, blue: 0x0F / 255, alpha: 1),
      UIColor(red: 0x9B / 255, green: 0x59 / 255, blue: 0xB6 / 255, alpha: 1),
    ]
    var photos: [String] = []
    for (i, color) in colors.enumerated() {
      let url = inputs.appendingPathComponent("photo_\(i).jpg")
      try writeSolidJpeg(url, color: color, label: "P\(i)")
      photos.append(url.path)
    }
    let seed = inputs.appendingPathComponent("video_seed.jpg")
    try writeSolidJpeg(
      seed, color: UIColor(red: 0x1A / 255, green: 0xBC / 255, blue: 0x9C / 255, alpha: 1), label: "VID"
    )
    let video = inputs.appendingPathComponent("source_5s.mp4")
    let image = try MediaIO.loadPhoto(seed.path)
    let seconds = 5
    let silent = [Int16](
      repeating: 0, count: ClipContract.audioSampleRate * seconds * ClipContract.audioChannels
    )
    try ClipWriter.write(
      to: video, frameCount: seconds * Int(ClipContract.frameRate), pcm: silent
    ) { _ in image }
    return PreparePocInputsResult(photoPaths: photos, videoPath: video.path, workDir: workDir.path)
  }

  private static func writeSolidJpeg(_ url: URL, color: UIColor, label: String) throws {
    let size = CGSize(width: ClipContract.width, height: ClipContract.height)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let img = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
      color.setFill()
      ctx.fill(CGRect(origin: .zero, size: size))
      let attrs: [NSAttributedString.Key: Any] = [
        .font: UIFont.systemFont(ofSize: 120),
        .foregroundColor: UIColor.white,
      ]
      let text = NSAttributedString(string: label, attributes: attrs)
      let ts = text.size()
      text.draw(at: CGPoint(x: (size.width - ts.width) / 2, y: (size.height - ts.height) / 2))
    }
    guard let data = img.jpegData(compressionQuality: 0.92) else {
      throw RenderError("JPEG yazılamadı")
    }
    try data.write(to: url, options: .atomic)
  }
}
