import Vision
import AppKit
// Text recognition for track.py. Build: swiftc -O ocr.swift -o ocr
// usage: ocr <image>...  -> one JSON line per image: {"f": path, "l": [[text, x, yTop, w, h], ...]}
// Coordinates are fractions of the image, y measured from the top.
for path in CommandLine.arguments.dropFirst() {
  guard let img = NSImage(contentsOfFile: path), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
  let req = VNRecognizeTextRequest()
  req.recognitionLevel = .accurate
  req.recognitionLanguages = ["fr-FR"]
  try? VNImageRequestHandler(cgImage: cg).perform([req])
  var lines: [[Any]] = []
  for o in (req.results ?? []) {
    guard let s = o.topCandidates(1).first?.string else { continue }
    let b = o.boundingBox
    lines.append([s, Double(b.minX), Double(1 - b.maxY), Double(b.width), Double(b.height)])
  }
  let obj: [String: Any] = ["f": path, "l": lines]
  if let d = try? JSONSerialization.data(withJSONObject: obj), let s = String(data: d, encoding: .utf8) { print(s); fflush(stdout) }
}
