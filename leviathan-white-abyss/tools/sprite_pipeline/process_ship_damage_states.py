#!/usr/bin/env python3
"""Normalize Leviathan ship damage stages with one shared scale and anchor."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image


STAGES = (
    ("base", "leviathan_ship_base.png"),
    ("light_damage", "leviathan_ship_light_damage.png"),
    ("heavy_damage", "leviathan_ship_heavy_damage.png"),
    ("critical_damage", "leviathan_ship_critical_damage.png"),
)

FRAME_WIDTH = 160
FRAME_HEIGHT = 96
FRAME_MARGIN = 2
BACKGROUND_MIN_CHANNEL = 215
BACKGROUND_MAX_CHROMA = 22
BACKGROUND_MIN_NEIGHBORS = 4


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Remove baked checkerboards and normalize Leviathan damage art."
    )
    parser.add_argument("--source-dir", required=True, type=Path)
    parser.add_argument("--spritesheet-dir", required=True, type=Path)
    parser.add_argument("--processed-dir", required=True, type=Path)
    return parser.parse_args()


def remove_checkerboard(image: Image.Image) -> Image.Image:
    pixels = np.asarray(image.convert("RGBA")).copy()
    rgb = pixels[:, :, :3].astype(np.int16)
    minimum = rgb.min(axis=2)
    chroma = rgb.max(axis=2) - minimum
    candidates = (minimum >= BACKGROUND_MIN_CHANNEL) & (
        chroma <= BACKGROUND_MAX_CHROMA
    )

    padded = np.pad(candidates, 1, mode="constant", constant_values=True)
    neighbor_count = np.zeros_like(candidates, dtype=np.uint8)
    for offset_y in range(3):
        for offset_x in range(3):
            if offset_y == 1 and offset_x == 1:
                continue
            neighbor_count += padded[
                offset_y : offset_y + candidates.shape[0],
                offset_x : offset_x + candidates.shape[1],
            ]
    background = candidates & (neighbor_count >= BACKGROUND_MIN_NEIGHBORS)
    pixels[:, :, 3] = np.where(background, 0, 255).astype(np.uint8)
    pixels[background, :3] = 0
    return Image.fromarray(pixels, "RGBA")


def content_bbox(image: Image.Image) -> tuple[int, int, int, int]:
    alpha = np.asarray(image.getchannel("A"))
    ys, xs = np.where(alpha > 8)
    if len(xs) == 0:
        raise ValueError("No ship content detected.")
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def normalize(
    image: Image.Image,
    bbox: tuple[int, int, int, int],
    scale: float,
) -> Image.Image:
    crop = image.crop(bbox)
    output_width = max(1, int(round(crop.width * scale)))
    output_height = max(1, int(round(crop.height * scale)))
    crop = crop.resize((output_width, output_height), Image.Resampling.NEAREST)
    canvas = Image.new("RGBA", (FRAME_WIDTH, FRAME_HEIGHT), (0, 0, 0, 0))
    destination_x = (FRAME_WIDTH - output_width) // 2
    destination_y = FRAME_HEIGHT - FRAME_MARGIN - output_height
    canvas.alpha_composite(crop, (destination_x, destination_y))
    return canvas


def main() -> None:
    args = parse_args()
    args.spritesheet_dir.mkdir(parents=True, exist_ok=True)
    args.processed_dir.mkdir(parents=True, exist_ok=True)
    frames_dir = args.processed_dir / "frames"
    frames_dir.mkdir(parents=True, exist_ok=True)

    clean_images: dict[str, Image.Image] = {}
    bboxes: dict[str, tuple[int, int, int, int]] = {}
    for stage, source_name in STAGES:
        source_path = args.source_dir / source_name
        if not source_path.exists():
            raise FileNotFoundError(source_path)
        clean = remove_checkerboard(Image.open(source_path).convert("RGBA"))
        clean_images[stage] = clean
        bboxes[stage] = content_bbox(clean)
        clean.save(args.spritesheet_dir / source_name)

    maximum_width = max(right - left for left, _, right, _ in bboxes.values())
    maximum_height = max(bottom - top for _, top, _, bottom in bboxes.values())
    scale = min(
        (FRAME_WIDTH - FRAME_MARGIN * 2) / maximum_width,
        (FRAME_HEIGHT - FRAME_MARGIN * 2) / maximum_height,
    )

    report: dict[str, object] = {
        "pipeline_version": 1,
        "frame_width": FRAME_WIDTH,
        "frame_height": FRAME_HEIGHT,
        "shared_scale": round(scale, 8),
        "anchor": {"x": FRAME_WIDTH // 2, "y": FRAME_HEIGHT - FRAME_MARGIN},
        "stages": {},
    }
    for index, (stage, source_name) in enumerate(STAGES, start=1):
        output = normalize(clean_images[stage], bboxes[stage], scale)
        output_name = f"leviathan_ship_{stage}_clean.png"
        output_path = args.processed_dir / output_name
        output.save(output_path)
        output.save(frames_dir / f"{index:02d}_{stage}.png")
        left, top, right, bottom = bboxes[stage]
        report["stages"][stage] = {
            "source_file": f"res://assets/art/ships/leviathan/source/{source_name}",
            "transparent_source_file": (
                f"res://assets/art/ships/leviathan/spritesheets/{source_name}"
            ),
            "output_file": (
                f"res://assets/art/ships/leviathan/processed/{output_name}"
            ),
            "source_bbox": [left, top, right, bottom],
            "output_size": list(output.size),
            "opaque_pixels": int(
                (np.asarray(output.getchannel("A")) > 8).sum()
            ),
        }

    report_path = args.processed_dir / "leviathan_ship_processing_report.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Processed {len(STAGES)} Leviathan ship damage stages.")
    print(f"Shared scale: {scale:.8f}")
    print(f"Report: {report_path}")


if __name__ == "__main__":
    main()
