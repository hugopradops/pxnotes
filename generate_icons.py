#!/usr/bin/env python3
"""
Generate pixel art style icons for PxNotes app
Requires: pillow (install with: pip3 install pillow)
"""

from PIL import Image, ImageDraw
import os

# Icon sizes needed for macOS
SIZES = [16, 32, 64, 128, 256, 512, 1024]

# Output directory
OUTPUT_DIR = "PxNotes/Assets.xcassets/AppIcon.appiconset"

def create_pixel_art_icon(size):
    """Create a simple pixel art notepad icon"""
    # Create image with transparency
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Calculate pixel sizes based on icon size
    border = max(1, size // 16)
    padding = max(2, size // 8)
    
    # Background color - paper white
    paper_color = (255, 255, 255, 255)
    
    # Border color - dark gray
    border_color = (60, 60, 60, 255)
    
    # Accent color - blue for the header
    accent_color = (70, 130, 255, 255)
    
    # Line color - light gray for text lines
    line_color = (180, 180, 180, 255)
    
    # Draw paper background
    paper_rect = [
        padding,
        padding + size // 8,
        size - padding,
        size - padding
    ]
    draw.rectangle(paper_rect, fill=paper_color, outline=border_color, width=border)
    
    # Draw header/binding at top
    header_rect = [
        padding,
        padding + size // 8,
        size - padding,
        padding + size // 4
    ]
    draw.rectangle(header_rect, fill=accent_color)
    
    # Draw text lines
    line_spacing = max(3, size // 12)
    line_start_y = padding + size // 4 + line_spacing
    line_left = padding + size // 6
    line_right = size - padding - size // 6
    line_thickness = max(1, size // 64)
    
    for i in range(4):
        y = line_start_y + (i * line_spacing)
        if y < size - padding - line_spacing:
            draw.line(
                [(line_left, y), (line_right, y)],
                fill=line_color,
                width=line_thickness
            )
    
    # Draw small "pixels" on the binding for decoration
    if size >= 64:
        dot_size = max(2, size // 32)
        dot_spacing = size // 8
        for i in range(3):
            x = size // 2
            y = padding + size // 8 + (size // 16) + (i * dot_spacing // 2)
            if y < padding + size // 4 - dot_size:
                draw.ellipse(
                    [x - dot_size, y - dot_size, x + dot_size, y + dot_size],
                    fill=(255, 255, 255, 200)
                )
    
    return img

def main():
    """Generate all icon sizes"""
    # Create output directory if it doesn't exist
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    
    print("Generating pixel art icons for PxNotes...")
    
    for size in SIZES:
        print(f"  Creating {size}x{size} icon...")
        icon = create_pixel_art_icon(size)
        
        # Save at 1x
        filename_1x = f"icon_{size}x{size}.png"
        icon.save(os.path.join(OUTPUT_DIR, filename_1x), "PNG")
        
        # Save at 2x (double resolution)
        if size <= 512:  # Don't create 2x for 1024
            icon_2x = create_pixel_art_icon(size * 2)
            filename_2x = f"icon_{size}x{size}@2x.png"
            icon_2x.save(os.path.join(OUTPUT_DIR, filename_2x), "PNG")
    
    print(f"\n✅ Icons generated successfully in {OUTPUT_DIR}/")
    print("\nTo use these icons:")
    print("1. Open PxNotes.xcodeproj in Xcode")
    print("2. Select Assets.xcassets in the project navigator")
    print("3. The icons should automatically appear in AppIcon")
    print("\nIf icons don't appear automatically, drag and drop them into")
    print("the appropriate slots in the AppIcon section.")

if __name__ == "__main__":
    try:
        main()
    except ImportError:
        print("❌ Error: PIL (Pillow) is not installed.")
        print("\nInstall it with:")
        print("  pip3 install pillow")
        print("\nThen run this script again.")
    except Exception as e:
        print(f"❌ Error: {e}")
