// hubflick <x> <yFrom> <yTo> <seconds> [flickMs=60] [everyMs=170]
// The fast robot. Xcode's Device Hub shows a physical iPhone in a window of the Mac and turns a mouse press there into
// a finger touch on the phone. This posts mouse drags in that window: press at (x, yFrom), move to (x, yTo) in flickMs,
// release while still moving, one every everyMs, for <seconds>. Coordinates are screen points on the Mac.
// It needs the terminal to be allowed under System Settings > Privacy & Security > Accessibility, and it stops by
// itself if Device Hub is no longer the front app. Build: swiftc -O hubflick.swift -o hubflick
import AppKit
import CoreGraphics
import Foundation

let a = CommandLine.arguments
guard a.count >= 5, let x = Double(a[1]), let y0 = Double(a[2]), let y1 = Double(a[3]), let secs = Double(a[4]) else {
  print("usage: hubflick x yFrom yTo seconds [flickMs] [everyMs]"); exit(2)
}
let flick = (a.count > 5 ? Double(a[5]) ?? 60 : 60) / 1000, every = (a.count > 6 ? Double(a[6]) ?? 170 : 170) / 1000
guard CGPreflightPostEventAccess() else { print("this terminal is not allowed to post mouse events"); exit(1) }
let src = CGEventSource(stateID: .hidSystemState)
func post(_ type: CGEventType, _ y: Double) {
  CGEvent(mouseEventSource: src, mouseType: type, mouseCursorPosition: CGPoint(x: x, y: y), mouseButton: .left)?.post(tap: .cghidEventTap)
}
func front() -> Bool { NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.dt.Devices" }
let steps = max(4, Int(flick / 0.008))
let t0 = Date()
var k = 0
while Date().timeIntervalSince(t0) < secs {
  guard front() else { print("Device Hub is not the front app: stopped"); break }
  let start = t0.addingTimeInterval(Double(k) * every)
  let w = start.timeIntervalSinceNow
  if w > 0 { Thread.sleep(forTimeInterval: w) }
  post(.leftMouseDown, y0)
  for s in 1...steps {
    let d = start.addingTimeInterval(flick * Double(s) / Double(steps)).timeIntervalSinceNow
    if d > 0 { Thread.sleep(forTimeInterval: d) }
    post(.leftMouseDragged, y0 + (y1 - y0) * Double(s) / Double(steps))
  }
  post(.leftMouseUp, y1)
  k += 1
}
print(String(format: "BENCH hub flicks=%d seconds=%.1f flick=%.0fms every=%.0fms", k, Date().timeIntervalSince(t0), flick * 1000, every * 1000))
