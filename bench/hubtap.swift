// hubtap <x> <y> [holdMs=80]
// One tap on the phone through Xcode's Device Hub (see hubflick.swift): press at (x, y), release holdMs later.
// Coordinates are screen points on the Mac. Prints the host-clock time of the press and of the release, which is the
// clock screenrec stamps its frames with. Build: swiftc -O hubtap.swift -o hubtap
import AppKit
import CoreGraphics
import CoreMedia

let a = CommandLine.arguments
guard a.count >= 3, let x = Double(a[1]), let y = Double(a[2]) else { print("usage: hubtap x y [holdMs]"); exit(2) }
let hold = (a.count > 3 ? Double(a[3]) ?? 80 : 80) / 1000
guard CGPreflightPostEventAccess() else { print("this terminal is not allowed to post mouse events"); exit(1) }
guard NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.dt.Devices" else { print("Device Hub is not the front app"); exit(1) }
let src = CGEventSource(stateID: .hidSystemState)
func post(_ type: CGEventType) {
  CGEvent(mouseEventSource: src, mouseType: type, mouseCursorPosition: CGPoint(x: x, y: y), mouseButton: .left)?.post(tap: .cghidEventTap)
}
func now() -> Double { CMTimeGetSeconds(CMClockGetTime(CMClockGetHostTimeClock())) }
let down = now()
post(.leftMouseDown)
Thread.sleep(forTimeInterval: hold)
let up = now()
post(.leftMouseUp)
print(String(format: "down=%.4f up=%.4f", down, up))
