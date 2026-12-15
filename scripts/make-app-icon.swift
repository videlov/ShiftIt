// Writes ShiftIt/AppIcon.icon, the Liquid Glass app icon: icon.json plus one SVG per layer.
// Run from the repository root: swift scripts/make-app-icon.swift
// The layers can be refined in Icon Composer (Xcode → Open Developer Tool → Icon Composer).
//
// The design keeps ShiftIt's original icon: the shift pattern of a five-speed gearbox
// (1 3 5 above, 2 4 below) on the round top of a gear knob.

import AppKit
import CoreText

let canvas = 1024.0
let center = canvas / 2

// MARK: SVG helpers

func svg(_ body: String) -> String {
    """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(Int(canvas))" height="\(Int(canvas))" viewBox="0 0 \(Int(canvas)) \(Int(canvas))">
    \(body)
    </svg>

    """
}

func f(_ v: Double) -> String { String(format: "%.2f", v) }

/// The outline of `text` in SF Pro Rounded, centred on (x, y) in SVG coordinates (y down).
func glyphPath(_ text: String, size: Double, weight: NSFont.Weight, centerX x: Double, centerY y: Double) -> String {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    let font = NSFont(descriptor: base.fontDescriptor.withDesign(.rounded)!, size: size)! as CTFont
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    let runs = CTLineGetGlyphRuns(line) as! [CTRun]
    var d = ""
    for run in runs {
        let count = CTRunGetGlyphCount(run)
        var glyphs = [CGGlyph](repeating: 0, count: count)
        var positions = [CGPoint](repeating: .zero, count: count)
        CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
        CTRunGetPositions(run, CFRange(location: 0, length: count), &positions)
        for i in 0..<count {
            guard let path = CTFontCreatePathForGlyph(font, glyphs[i], nil) else { continue }
            // glyph space is y up; move the bounds' centre to (x, y) and flip
            let ox = x - bounds.midX + positions[i].x
            let oy = y + bounds.midY
            func p(_ pt: CGPoint) -> String { "\(f(ox + pt.x)) \(f(oy - pt.y))" }
            path.applyWithBlock { element in
                let e = element.pointee
                switch e.type {
                case .moveToPoint: d += "M\(p(e.points[0]))"
                case .addLineToPoint: d += "L\(p(e.points[0]))"
                case .addQuadCurveToPoint: d += "Q\(p(e.points[0])) \(p(e.points[1]))"
                case .addCurveToPoint: d += "C\(p(e.points[0])) \(p(e.points[1])) \(p(e.points[2]))"
                case .closeSubpath: d += "Z"
                @unknown default: break
                }
            }
        }
    }
    return d
}

/// A rectangle with fully rounded ends, as a path.
func capsule(x: Double, y: Double, width: Double, height: Double) -> String {
    let r = min(width, height) / 2
    return """
    M\(f(x + r)) \(f(y))H\(f(x + width - r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + width)) \(f(y + r))\
    V\(f(y + height - r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + width - r)) \(f(y + height))\
    H\(f(x + r))A\(f(r)) \(f(r)) 0 0 1 \(f(x)) \(f(y + height - r))\
    V\(f(y + r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + r)) \(f(y))Z
    """
}

// MARK: Layers

// the knob: a disc
let knobRadius = 372.0
let knob = svg("""
<circle cx="\(f(center))" cy="\(f(center))" r="\(f(knobRadius))" fill="#FFFFFF"/>
""")

// the shift pattern: three gates joined by a bar across the middle
let stroke = 50.0
let gateSpacing = 172.0
let gateTop = center - 172, gateBottom = center + 172
let gates = [center - gateSpacing, center, center + gateSpacing]
var pattern = capsule(x: gates[0] - stroke / 2, y: center - stroke / 2,
                      width: gates[2] - gates[0] + stroke, height: stroke)
pattern += capsule(x: gates[0] - stroke / 2, y: gateTop, width: stroke, height: gateBottom - gateTop)
pattern += capsule(x: gates[1] - stroke / 2, y: gateTop, width: stroke, height: gateBottom - gateTop)
pattern += capsule(x: gates[2] - stroke / 2, y: gateTop, width: stroke, height: center + stroke / 2 - gateTop)

// the gear numbers above and below the gates
let digitSize = 118.0
let digitGap = 92.0
var digits = ""
for (gate, digit) in zip(gates, ["1", "3", "5"]) {
    digits += glyphPath(digit, size: digitSize, weight: .bold, centerX: gate, centerY: gateTop - digitGap)
}
for (gate, digit) in zip(gates, ["2", "4"]) {
    digits += glyphPath(digit, size: digitSize, weight: .bold, centerX: gate, centerY: gateBottom + digitGap)
}

let ink = "#1D1F24"
let shift = svg("""
<path d="\(pattern)" fill="\(ink)"/>
<path d="\(digits)" fill="\(ink)"/>
""")

// MARK: icon.json

let iconJSON = """
{
  "fill" : {
    "linear-gradient" : [
      "display-p3:0.32157,0.34510,0.38824,1.00000",
      "display-p3:0.07843,0.08627,0.10196,1.00000"
    ]
  },
  "groups" : [
    {
      "layers" : [
        {
          "glass" : true,
          "image-name" : "shift.svg",
          "name" : "shift"
        }
      ],
      "shadow" : {
        "kind" : "neutral",
        "opacity" : 0.5
      },
      "translucency" : {
        "enabled" : true,
        "value" : 0.25
      }
    },
    {
      "layers" : [
        {
          "glass" : true,
          "image-name" : "knob.svg",
          "name" : "knob"
        }
      ],
      "shadow" : {
        "kind" : "neutral",
        "opacity" : 0.5
      },
      "translucency" : {
        "enabled" : true,
        "value" : 0.15
      }
    }
  ],
  "supported-platforms" : {
    "squares" : [
      "macOS"
    ]
  }
}

"""

// MARK: Write

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "ShiftIt/AppIcon.icon")
let assets = out.appendingPathComponent("Assets")
try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
try iconJSON.write(to: out.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
try knob.write(to: assets.appendingPathComponent("knob.svg"), atomically: true, encoding: .utf8)
try shift.write(to: assets.appendingPathComponent("shift.svg"), atomically: true, encoding: .utf8)
print("Wrote \(out.path)")
