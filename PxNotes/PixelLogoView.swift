import SwiftUI

/// A minimal, subtle pixel art logo for the PxNotes app
/// Features a small animated pixel icon that subtly breathes and pulses
struct PixelLogoView: View {
    @State private var breathe: Bool = false
    @State private var pixelGlow: Double = 0.3
    
    var body: some View {
        HStack(spacing: 8) {
            // Small pixel art icon
            PixelIcon()
                .frame(width: 24, height: 24)
                .scaleEffect(breathe ? 1.05 : 1.0)
                .shadow(
                    color: Color.cyan.opacity(pixelGlow * 0.4),
                    radius: breathe ? 4 : 2,
                    x: 0,
                    y: 0
                )
            
            // App name in clean, minimal style
            Text("PxNotes")
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .onAppear {
            // Subtle breathing animation
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                breathe = true
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                pixelGlow = 0.6
            }
        }
    }
}

/// Simple pixel art icon using an 8x8 grid
struct PixelIcon: View {
    @State private var colorPhase: Int = 0
    
    // Simplified 8x8 pixel pattern - minimalist "P" shape
    let pixelPattern: [[Int]] = [
        [0, 1, 1, 1, 0, 0, 0, 0],
        [0, 1, 0, 0, 1, 0, 0, 0],
        [0, 1, 0, 0, 1, 0, 0, 0],
        [0, 1, 1, 1, 0, 0, 0, 0],
        [0, 1, 0, 0, 0, 0, 0, 0],
        [0, 1, 0, 0, 0, 2, 0, 0],
        [0, 0, 0, 0, 0, 2, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0]
    ]
    
    // Limited, tasteful color palette
    let primaryColor = Color(red: 0.4, green: 0.8, blue: 1.0)  // Soft cyan
    let accentColor = Color(red: 0.7, green: 0.5, blue: 1.0)   // Soft purple
    
    var body: some View {
        Canvas { context, size in
            let pixelSize = min(size.width, size.height) / 8
            
            for row in 0..<8 {
                for col in 0..<8 {
                    let value = pixelPattern[row][col]
                    if value > 0 {
                        let rect = CGRect(
                            x: CGFloat(col) * pixelSize,
                            y: CGFloat(row) * pixelSize,
                            width: pixelSize - 0.5,
                            height: pixelSize - 0.5
                        )
                        
                        let color = value == 1 ? primaryColor : accentColor
                        
                        context.fill(
                            RoundedRectangle(cornerRadius: 0.5).path(in: rect),
                            with: .color(color)
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    PixelLogoView()
        .padding()
        .background(Color.black)
}
