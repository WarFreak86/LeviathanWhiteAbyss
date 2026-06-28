#!/usr/bin/env python3
"""Prepare the Phase 3 captain sheets for Godot without altering the raw exports."""

from __future__ import annotations

import argparse
import json
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image


@dataclass(frozen=True)
class AnimationSpec:
    animation_id: str
    source_name: str
    frames: int
    frame_width: int
    frame_height: int
    pivot_x: int
    pivot_y: int


SPECS = (
    AnimationSpec(
        "idle",
        "ChatGPT Image Jun 27, 2026, 11_41_20 AM (1).png",
        4,
        128,
        160,
        64,
        150,
    ),
    AnimationSpec(
        "walk",
        "ChatGPT Image Jun 27, 2026, 11_41_20 AM (2).png",
        6,
        128,
        160,
        64,
        150,
    ),
    AnimationSpec(
        "attack_harpoon",
        "ChatGPT Image Jun 27, 2026, 11_41_20 AM (3).png",
        6,
        192,
        160,
        72,
        150,
    ),
)

BACKGROUND_MIN_CHANNEL = 215
BACKGROUND_MAX_CHROMA = 22
BACKGROUND_MIN_NEIGHBORS = 4
CONTENT_ALPHA_THRESHOLD = 8
FRAME_MARGIN = 2
TARGET_BODY_HEIGHT = 140
MIN_COMPONENT_AREA = 32


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Remove baked checkerboards and normalize captain animation strips."
    )
    parser.add_argument("--source-dir", required=True, type=Path)
    parser.add_argument("--spritesheet-dir", required=True, type=Path)
    parser.add_argument("--processed-dir", required=True, type=Path)
    return parser.parse_args()


def label_components(mask: np.ndarray) -> tuple[np.ndarray, list[dict[str, object]]]:
    height, width = mask.shape
    labels = np.zeros(mask.shape, dtype=np.int32)
    components: list[dict[str, object]] = []
    component_id = 0

    for start_y in range(height):
        for start_x in range(width):
            if not mask[start_y, start_x] or labels[start_y, start_x] != 0:
                continue

            component_id += 1
            stack = [(start_y, start_x)]
            labels[start_y, start_x] = component_id
            area = 0
            sum_x = 0
            minimum_x = maximum_x = start_x
            minimum_y = maximum_y = start_y

            while stack:
                y, x = stack.pop()
                area += 1
                sum_x += x
                minimum_x = min(minimum_x, x)
                maximum_x = max(maximum_x, x)
                minimum_y = min(minimum_y, y)
                maximum_y = max(maximum_y, y)

                for next_y in range(max(0, y - 1), min(height, y + 2)):
                    for next_x in range(max(0, x - 1), min(width, x + 2)):
                        if (
                            mask[next_y, next_x]
                            and labels[next_y, next_x] == 0
                        ):
                            labels[next_y, next_x] = component_id
                            stack.append((next_y, next_x))

            components.append(
                {
                    "id": component_id,
                    "area": area,
                    "centroid_x": sum_x / area,
                    "bbox": [
                        minimum_x,
                        minimum_y,
                        maximum_x + 1,
                        maximum_y + 1,
                    ],
                }
            )

    return labels, components


def extract_component_frames(
    strip: Image.Image, frame_count: int
) -> tuple[list[Image.Image], dict[str, object]]:
    pixels = np.asarray(strip.convert("RGBA"))
    labels, components = label_components(pixels[:, :, 3] > CONTENT_ALPHA_THRESHOLD)
    substantial = [
        component
        for component in components
        if int(component["area"]) >= MIN_COMPONENT_AREA
    ]
    if len(substantial) < frame_count:
        if len(substantial) != frame_count - 1:
            raise ValueError(
                f"Detected {len(substantial)} substantial sprite components for "
                f"{frame_count} expected frames."
            )

        fused = max(
            substantial,
            key=lambda component: int(component["bbox"][2])
            - int(component["bbox"][0]),
        )
        fused_mask = labels == int(fused["id"])
        source_step = strip.width / frame_count
        fused_midpoint = (
            int(fused["bbox"][0]) + int(fused["bbox"][2])
        ) / 2
        boundaries = [
            int(round(index * source_step)) for index in range(1, frame_count)
        ]
        expected_split = min(
            boundaries, key=lambda boundary: abs(boundary - fused_midpoint)
        )
        column_counts = fused_mask.sum(axis=0)
        search_radius = int(round(source_step * 0.22))
        search_left = max(int(fused["bbox"][0]), expected_split - search_radius)
        search_right = min(int(fused["bbox"][2]), expected_split + search_radius)
        background_level = float(
            np.median(column_counts[search_left:expected_split])
        )
        body_onset = max(40, int(round(background_level * 3)))
        onset_columns = np.where(
            column_counts[expected_split:search_right] >= body_onset
        )[0]
        split_x = (
            expected_split + int(onset_columns[0])
            if len(onset_columns)
            else expected_split
        )

        candidate_masks = [
            labels == int(component["id"])
            for component in substantial
            if int(component["id"]) != int(fused["id"])
        ]
        left_mask = fused_mask.copy()
        left_mask[:, split_x:] = False
        right_mask = fused_mask.copy()
        right_mask[:, :split_x] = False
        bridge_rows = np.where(fused_mask[:, expected_split])[0]
        if len(bridge_rows):
            bleed_right = min(
                strip.width,
                split_x + int(round(source_step * 0.04)),
            )
            bleed_top = max(0, int(bridge_rows.min()) - 12)
            bleed_bottom = min(strip.height, int(bridge_rows.max()) + 26)
            right_mask[bleed_top:bleed_bottom, :bleed_right] = False
        candidate_masks.extend((left_mask, right_mask))
        split_report: dict[str, int] | None = {
            "component_id": int(fused["id"]),
            "expected_boundary": expected_split,
            "applied_split_x": split_x,
        }
    else:
        main_components = sorted(
            substantial,
            key=lambda component: float(component["centroid_x"]),
        )[:frame_count]
        candidate_masks = [
            labels == int(component["id"]) for component in main_components
        ]
        split_report = None

    candidate_masks.sort(
        key=lambda candidate: float(np.where(candidate)[1].mean())
    )
    frames: list[Image.Image] = []
    frame_report: list[dict[str, object]] = []
    for candidate in candidate_masks:
        ys, xs = np.where(candidate)
        left = int(xs.min())
        top = int(ys.min())
        right = int(xs.max()) + 1
        bottom = int(ys.max()) + 1
        selected = candidate[top:bottom, left:right]
        frame_pixels = pixels[top:bottom, left:right].copy()
        frame_pixels[~selected] = 0
        frames.append(Image.fromarray(frame_pixels, "RGBA"))
        frame_report.append(
            {
                "source_bbox": [left, top, right, bottom],
                "content_pixels": int(candidate.sum()),
            }
        )

    return frames, {
        "detected_components": len(components),
        "substantial_components": len(substantial),
        "fused_component_split": split_report,
        "extracted_frames": frame_report,
    }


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


def content_mask(image: Image.Image) -> np.ndarray:
    return np.asarray(image.getchannel("A")) > CONTENT_ALPHA_THRESHOLD


def measure_frame(image: Image.Image) -> dict[str, int | list[int]]:
    mask = content_mask(image)
    ys, xs = np.where(mask)
    if len(xs) == 0:
        raise ValueError("No sprite content detected in frame.")

    row_counts = mask.sum(axis=1)
    body_row_threshold = max(8, int(round(image.width * 0.05)))
    body_rows = np.where(row_counts >= body_row_threshold)[0]
    if len(body_rows) == 0:
        body_rows = np.unique(ys)

    body_top = int(body_rows[0])
    baseline_y = int(body_rows[-1])
    body_height = baseline_y - body_top + 1
    lower_body_top = body_top + int(round(body_height * 0.55))
    lower_ys, lower_xs = np.where(
        mask & (np.indices(mask.shape)[0] >= lower_body_top)
        & (np.indices(mask.shape)[0] <= baseline_y)
    )
    anchor_x = int(round(float(np.median(lower_xs)))) if len(lower_xs) else int(
        round(float(np.median(xs)))
    )

    return {
        "bbox": [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1],
        "body_top": body_top,
        "baseline_y": baseline_y,
        "body_height": body_height,
        "anchor_x": anchor_x,
        "opaque_pixels": int(mask.sum()),
    }


def maximum_fitting_scale(
    measurements: list[dict[str, int | list[int]]],
    spec: AnimationSpec,
) -> float:
    limits: list[float] = []
    for measurement in measurements:
        left, top, right, bottom = measurement["bbox"]
        anchor_x = int(measurement["anchor_x"])
        baseline_y = int(measurement["baseline_y"])
        extents = (
            (anchor_x - left, spec.pivot_x - FRAME_MARGIN),
            (right - anchor_x, spec.frame_width - spec.pivot_x - FRAME_MARGIN),
            (baseline_y - top, spec.pivot_y - FRAME_MARGIN),
            (bottom - baseline_y, spec.frame_height - spec.pivot_y - FRAME_MARGIN),
        )
        for source_extent, available_extent in extents:
            if source_extent > 0:
                limits.append(available_extent / source_extent)
    return min(limits)


def normalize_frame(
    image: Image.Image,
    measurement: dict[str, int | list[int]],
    spec: AnimationSpec,
    scale: float,
) -> Image.Image:
    left, top, right, bottom = measurement["bbox"]
    anchor_x = int(measurement["anchor_x"])
    baseline_y = int(measurement["baseline_y"])
    crop = image.crop((left, top, right, bottom))
    output_width = max(1, int(round(crop.width * scale)))
    output_height = max(1, int(round(crop.height * scale)))
    crop = crop.resize((output_width, output_height), Image.Resampling.NEAREST)

    scaled_anchor_x = int(round((anchor_x - left) * scale))
    scaled_baseline_y = int(round((baseline_y - top) * scale))
    destination_x = spec.pivot_x - scaled_anchor_x
    destination_y = spec.pivot_y - scaled_baseline_y

    canvas = Image.new(
        "RGBA", (spec.frame_width, spec.frame_height), (0, 0, 0, 0)
    )
    canvas.alpha_composite(crop, (destination_x, destination_y))
    return retain_primary_silhouette(canvas)


def retain_primary_silhouette(image: Image.Image) -> Image.Image:
    pixels = np.asarray(image.convert("RGBA")).copy()
    labels, components = label_components(
        pixels[:, :, 3] > CONTENT_ALPHA_THRESHOLD
    )
    if len(components) <= 1:
        return image
    primary = max(components, key=lambda component: int(component["area"]))
    pixels[labels != int(primary["id"])] = 0
    return Image.fromarray(pixels, "RGBA")


def compose_strip(frames: list[Image.Image], spec: AnimationSpec) -> Image.Image:
    strip = Image.new(
        "RGBA",
        (spec.frame_width * len(frames), spec.frame_height),
        (0, 0, 0, 0),
    )
    for index, frame in enumerate(frames):
        strip.alpha_composite(frame, (index * spec.frame_width, 0))
    return strip


def process_animation(
    source_dir: Path,
    spritesheet_dir: Path,
    processed_dir: Path,
    spec: AnimationSpec,
) -> dict[str, object]:
    source_path = source_dir / spec.source_name
    if not source_path.exists():
        raise FileNotFoundError(f"Missing source sheet: {source_path}")

    source = Image.open(source_path).convert("RGBA")
    clean_source = remove_checkerboard(source)
    spritesheet_dir.mkdir(parents=True, exist_ok=True)
    clean_source_path = spritesheet_dir / f"captain_{spec.animation_id}.png"
    clean_source.save(clean_source_path)

    source_frames, extraction_report = extract_component_frames(
        clean_source, spec.frames
    )
    measurements = [measure_frame(frame) for frame in source_frames]
    desired_scale = TARGET_BODY_HEIGHT / int(measurements[0]["body_height"])
    fitting_scale = maximum_fitting_scale(measurements, spec)
    scale = min(desired_scale, fitting_scale)
    normalized_frames = [
        normalize_frame(frame, measurement, spec, scale)
        for frame, measurement in zip(source_frames, measurements, strict=True)
    ]

    frames_dir = processed_dir / "frames" / spec.animation_id
    frames_dir.mkdir(parents=True, exist_ok=True)
    for index, frame in enumerate(normalized_frames, start=1):
        frame.save(frames_dir / f"{index:02d}.png")

    processed_dir.mkdir(parents=True, exist_ok=True)
    output_path = processed_dir / f"captain_{spec.animation_id}_clean.png"
    compose_strip(normalized_frames, spec).save(output_path)

    return {
        "source_file": source_path.as_posix(),
        "transparent_source_file": clean_source_path.as_posix(),
        "output_file": output_path.as_posix(),
        "frame_count": spec.frames,
        "frame_width": spec.frame_width,
        "frame_height": spec.frame_height,
        "pivot": {"x": spec.pivot_x, "y": spec.pivot_y},
        "desired_scale": round(desired_scale, 6),
        "fitting_scale": round(fitting_scale, 6),
        "applied_scale": round(scale, 6),
        "extraction": extraction_report,
        "frames": measurements,
    }


def main() -> None:
    args = parse_args()
    report = {
        "pipeline_version": 1,
        "background_detection": {
            "minimum_channel": BACKGROUND_MIN_CHANNEL,
            "maximum_chroma": BACKGROUND_MAX_CHROMA,
            "minimum_candidate_neighbors": BACKGROUND_MIN_NEIGHBORS,
        },
        "animations": {},
    }

    for spec in SPECS:
        report["animations"][spec.animation_id] = process_animation(
            args.source_dir,
            args.spritesheet_dir,
            args.processed_dir,
            spec,
        )

    report_path = args.processed_dir / "captain_processing_report.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Processed {len(SPECS)} captain animation strips.")
    print(f"Report: {report_path}")


if __name__ == "__main__":
    main()
