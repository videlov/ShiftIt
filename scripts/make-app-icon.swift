// Writes ShiftIt/AppIcon.icon, the Liquid Glass app icon: icon.json plus one SVG per layer.
// Run from the repository root: swift scripts/make-app-icon.swift
// The layers can be refined in Icon Composer (Xcode → Open Developer Tool → Icon Composer).
//
// The design is the menu bar icon scaled up (SIMenuSymbols.menuBarImage in ShiftIt/Settings/SettingsModel.swift):
// the shift pattern of a gearbox, three gates joined by a bar, on a rounded plate. Here the plate is
// frosted white glass and the pattern blue glass, on a light blue background.

import Foundation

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

/// A rectangle with rounded corners, as a path.
func roundedRect(x: Double, y: Double, width: Double, height: Double, radius r: Double) -> String {
    """
    M\(f(x + r)) \(f(y))H\(f(x + width - r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + width)) \(f(y + r))\
    V\(f(y + height - r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + width - r)) \(f(y + height))\
    H\(f(x + r))A\(f(r)) \(f(r)) 0 0 1 \(f(x)) \(f(y + height - r))\
    V\(f(y + r))A\(f(r)) \(f(r)) 0 0 1 \(f(x + r)) \(f(y))Z
    """
}

/// A rectangle with fully rounded ends, as a path.
func capsule(x: Double, y: Double, width: Double, height: Double) -> String {
    roundedRect(x: x, y: y, width: width, height: height, radius: min(width, height) / 2)
}

// MARK: Layers

// The menu bar icon is 22 × 15 points. Here one of its points is `unit` pixels, so the plate is 768 pixels wide.
let unit = 768.0 / 22

// the plate, with the outer corner radius of the menu bar icon's outline (radius 4 points at its centre line, 1.5 wide)
let plateWidth = 22 * unit, plateHeight = 15 * unit
let plateOutline = roundedRect(x: center - plateWidth / 2, y: center - plateHeight / 2,
                               width: plateWidth, height: plateHeight, radius: 4.75 * unit)
let plate = svg("""
<path d="\(plateOutline)" fill="#FFFFFF"/>
""")

// the shift pattern: three gates joined by a bar across the middle, lines 1.5 points wide in a 12 × 7.5 point box
let stroke = 1.5 * unit
let gateSpacing = 5.25 * unit
let gateReach = 3.75 * unit   // from the middle to the end of a gate
let gates = [center - gateSpacing, center, center + gateSpacing]
var pattern = capsule(x: gates[0] - stroke / 2, y: center - stroke / 2,
                      width: gates[2] - gates[0] + stroke, height: stroke)
for gate in gates {
    pattern += capsule(x: gate - stroke / 2, y: center - gateReach, width: stroke, height: 2 * gateReach)
}
let shift = svg("""
<path d="\(pattern)" fill="#0A84FF"/>
""")

// MARK: icon.json

let iconJSON = """
{
  "fill" : {
    "linear-gradient" : [
      "display-p3:0.86000,0.91000,1.00000,1.00000",
      "display-p3:0.58000,0.68000,0.90000,1.00000"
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
        "opacity" : 0.4
      },
      "translucency" : {
        "enabled" : true,
        "value" : 0.15
      }
    },
    {
      "layers" : [
        {
          "glass" : true,
          "image-name" : "plate.svg",
          "name" : "plate"
        }
      ],
      "shadow" : {
        "kind" : "neutral",
        "opacity" : 0.5
      },
      "translucency" : {
        "enabled" : true,
        "value" : 0.3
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
// no layer of an earlier design may stay behind
if out.pathExtension == "icon" { try? FileManager.default.removeItem(at: assets) }
try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
try iconJSON.write(to: out.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
try plate.write(to: assets.appendingPathComponent("plate.svg"), atomically: true, encoding: .utf8)
try shift.write(to: assets.appendingPathComponent("shift.svg"), atomically: true, encoding: .utf8)
print("Wrote \(out.path)")
