#!/usr/bin/env python3

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent.parent
ASSET_ROOT = ROOT / "assets" / "projects"

ARCHITECTURES = {
    "kavela": [
        ("Flutter UI", "Responsive workspace"),
        ("GetX", "State and navigation"),
        ("Canvas Engine", "Zones, paths, markers"),
        ("Repository", "Project data boundary"),
        ("PocketBase API", "Auth, records, realtime"),
    ],
    "haramain-platform": [
        ("Flutter Web & Mobile", "White-label presentation"),
        ("GetX Modules", "Packages, jamaah, booking"),
        ("Domain Rules", "Seats, documents, itinerary"),
        ("Repository Layer", "Validated data access"),
        ("PocketBase", "Realtime multi-tenant backend"),
    ],
    "retail-pos-system": [
        ("POS Interface", "Checkout and inventory"),
        ("GetX State", "Cart and session state"),
        ("Business Services", "Pricing, tax, stock"),
        ("Device Services", "Printer and scanner"),
        ("Local & Remote Data", "Offline-first storage"),
    ],
    "swarm-drone-research": [
        ("Mission Console", "Experiment configuration"),
        ("ROS 2 Nodes", "Telemetry and commands"),
        ("Swarm Coordinator", "Leader and task allocation"),
        ("Simulation Bridge", "Gazebo and flight model"),
        ("Drone Agents", "Sensors and controllers"),
    ],
    "veripalm-carbon": [
        ("Monitoring Dashboard", "Maps and carbon metrics"),
        ("Application API", "Device and project services"),
        ("Analytics Engine", "Carbon and anomaly models"),
        ("Verification Layer", "Audit-ready evidence"),
        ("IoT Sensor Network", "Soil, gas, and weather"),
    ],
}

PALETTES = {
    "kavela": (35, 210, 190),
    "haramain-platform": (54, 211, 153),
    "retail-pos-system": (59, 130, 246),
    "swarm-drone-research": (34, 211, 238),
    "veripalm-carbon": (74, 222, 128),
}


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    name = "Arial Bold.ttf" if bold else "Arial.ttf"
    path = Path("/System/Library/Fonts/Supplemental") / name
    return ImageFont.truetype(str(path), size=size)


def wrap_text(
    draw: ImageDraw.ImageDraw,
    value: str,
    text_font: ImageFont.FreeTypeFont,
    max_width: int,
) -> str:
    """Wrap text by rendered pixel width so labels stay inside their cards."""
    lines: list[str] = []
    current = ""

    for word in value.split():
        candidate = word if not current else f"{current} {word}"
        bounds = draw.textbbox((0, 0), candidate, font=text_font)
        if current and bounds[2] - bounds[0] > max_width:
            lines.append(current)
            current = word
        else:
            current = candidate

    if current:
        lines.append(current)

    return "\n".join(lines)


def draw_architecture(slug: str, layers: list[tuple[str, str]]) -> None:
    image = Image.new("RGB", (1280, 720), (7, 13, 25))
    draw = ImageDraw.Draw(image)
    accent = PALETTES[slug]

    draw.rounded_rectangle((46, 42, 1234, 678), radius=30, fill=(12, 22, 39), outline=(35, 52, 76), width=2)
    draw.text((82, 74), "SYSTEM ARCHITECTURE", font=font(18, True), fill=accent)
    draw.text((82, 110), slug.replace("-", " ").title(), font=font(34, True), fill=(240, 246, 255))
    draw.text((82, 157), "Layered delivery and data flow", font=font(18), fill=(148, 163, 184))

    box_y = 236
    box_width = 198
    gap = 26
    start_x = 75
    for index, (title, subtitle) in enumerate(layers):
        x = start_x + index * (box_width + gap)
        center_x = x + box_width / 2
        draw.rounded_rectangle((x, box_y, x + box_width, box_y + 220), radius=22, fill=(17, 31, 52), outline=accent, width=2)
        draw.ellipse((x + 72, box_y + 24, x + 126, box_y + 78), fill=(*accent,))
        number = str(index + 1)
        bounds = draw.textbbox((0, 0), number, font=font(22, True))
        draw.text((x + 99 - (bounds[2] - bounds[0]) / 2, box_y + 38), number, font=font(22, True), fill=(7, 13, 25))
        title_font = font(17, True)
        subtitle_font = font(13)
        wrapped_title = wrap_text(draw, title, title_font, box_width - 28)
        wrapped_subtitle = wrap_text(draw, subtitle, subtitle_font, box_width - 28)
        draw.multiline_text(
            (center_x, box_y + 98),
            wrapped_title,
            font=title_font,
            fill=(238, 244, 252),
            spacing=4,
            align="center",
            anchor="ma",
        )
        draw.multiline_text(
            (center_x, box_y + 158),
            wrapped_subtitle,
            font=subtitle_font,
            fill=(151, 166, 187),
            spacing=4,
            align="center",
            anchor="ma",
        )

        if index < len(layers) - 1:
            # Keep the complete arrow inside the 26 px gap. Previously its tip
            # extended beneath the next card, making the arrowhead disappear.
            arrow_x = x + box_width + 4
            arrow_y = box_y + 110
            shaft_end = arrow_x + 12
            arrow_tip = arrow_x + 22
            draw.line(
                (arrow_x, arrow_y, shaft_end, arrow_y),
                fill=accent,
                width=7,
            )
            draw.polygon(
                [
                    (shaft_end, arrow_y - 10),
                    (arrow_tip, arrow_y),
                    (shaft_end, arrow_y + 10),
                ],
                fill=accent,
            )

    draw.rounded_rectangle((82, 520, 1198, 622), radius=18, fill=(10, 19, 34), outline=(35, 52, 76), width=1)
    draw.text((108, 542), "FLOW", font=font(14, True), fill=accent)
    flow_steps = [
        "Presentation",
        "application state",
        "domain logic",
        "data boundary",
        "platform services",
    ]
    flow_font = font(18)
    flow_x = 108
    flow_y = 572
    arrow_y = 584

    for index, step in enumerate(flow_steps):
        draw.text((flow_x, flow_y), step, font=flow_font, fill=(184, 197, 215))
        bounds = draw.textbbox((flow_x, flow_y), step, font=flow_font)
        flow_x = bounds[2] + 14

        if index < len(flow_steps) - 1:
            shaft_end = flow_x + 18
            arrow_tip = shaft_end + 8
            draw.line(
                (flow_x, arrow_y, shaft_end, arrow_y),
                fill=accent,
                width=5,
            )
            draw.polygon(
                [
                    (shaft_end, arrow_y - 7),
                    (arrow_tip, arrow_y),
                    (shaft_end, arrow_y + 7),
                ],
                fill=accent,
            )
            flow_x = arrow_tip + 14

    output = ASSET_ROOT / slug / "architecture.webp"
    image.save(output, "WEBP", quality=88, method=6)


def convert_pngs_to_webp() -> None:
    for png_path in ASSET_ROOT.rglob("*.png"):
        webp_path = png_path.with_suffix(".webp")
        with Image.open(png_path) as image:
            image.convert("RGB").save(webp_path, "WEBP", quality=84, method=6)
        png_path.unlink()


def main() -> None:
    convert_pngs_to_webp()
    for slug, layers in ARCHITECTURES.items():
        draw_architecture(slug, layers)


if __name__ == "__main__":
    main()
