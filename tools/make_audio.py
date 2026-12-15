#!/usr/bin/env python3
"""Generate free multi-voice Ear Pass MP3s from War Idol markdown drafts via edge-tts + ffmpeg.

Examples:
  # Multi-voice chapter MP3s for Phoroneus 1st draft (outputs to scratch/audio/phoroneus/):
  python tools/make_audio.py archive/1st_draft_2026-12-09/01_phoroneus.md

  # Single chapter only (e.g. just "00" or "02"):
  python tools/make_audio.py archive/1st_draft_2026-12-09/01_phoroneus.md --chapter 02

  # Single-narrator audiobook mode:
  python tools/make_audio.py archive/1st_draft_2026-12-09/01_phoroneus.md --single-voice

  # Generate a quick voice audition clip for Phoroneus & Chip:
  python tools/make_audio.py --audition
"""

from __future__ import annotations

import argparse
import asyncio
import re
import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

import edge_tts


@dataclass(frozen=True)
class VoiceSpec:
    voice: str
    rate: str = "+0%"
    pitch: str = "+0Hz"
    fx: str = ""  # optional ffmpeg -af filter (e.g. voice-changer distortion for Faceless)


# Cast voice map — edit here to tune any character's voice, rate, or pitch.
CAST: dict[str, VoiceSpec] = {
    "NARRATOR":          VoiceSpec("en-US-ChristopherNeural", rate="-2%", pitch="-6Hz"),
    "NARRATOR_NEUTRAL":  VoiceSpec("en-US-AndrewNeural", rate="-2%", pitch="-4Hz"),
    "P":                 VoiceSpec("en-US-ChristopherNeural", rate="-2%", pitch="-10Hz"),
    "PHORONEUS":         VoiceSpec("en-US-ChristopherNeural", rate="-2%", pitch="-10Hz"),
    "C":                 VoiceSpec("en-US-AvaNeural", rate="+5%", pitch="+5Hz"),  # alt: en-US-AriaNeural
    "CHIP":              VoiceSpec("en-US-AvaNeural", rate="+5%", pitch="+5Hz"),
    "STRANGE PINK GIRL": VoiceSpec("en-US-AvaNeural", rate="+5%", pitch="+5Hz"),
    "OLD MAN":           VoiceSpec("en-GB-RyanNeural", rate="-2%", pitch="-14Hz"),
    "TY GE":             VoiceSpec("en-GB-RyanNeural", rate="-2%", pitch="-14Hz"),
    "KENO":              VoiceSpec("en-US-AndrewNeural", rate="-3%", pitch="-5Hz"),
    "RECRUITER":         VoiceSpec("en-US-EricNeural", rate="+3%", pitch="+2Hz"),
    "MARINE":            VoiceSpec("en-US-BrianNeural", rate="+4%", pitch="+3Hz"),
    "THUG":              VoiceSpec("en-US-SteffanNeural", rate="-2%", pitch="-8Hz"),
    "L":                 VoiceSpec("en-US-JennyNeural", rate="-2%", pitch="-2Hz"),
    "LANGLEY":           VoiceSpec("en-US-JennyNeural", rate="-2%", pitch="-2Hz"),
    "E":                 VoiceSpec("en-ZA-LeahNeural", rate="-6%", pitch="-5Hz"),
    "ESAGILA":           VoiceSpec("en-ZA-LeahNeural", rate="-6%", pitch="-5Hz"),
    "AYSEL":             VoiceSpec("en-GB-SoniaNeural", rate="+8%", pitch="-2Hz"),  # alt: en-GB-LibbyNeural
    "R":                 VoiceSpec("en-IE-ConnorNeural", rate="-3%", pitch="-2Hz"),
    "PADRE REY":         VoiceSpec("en-IE-ConnorNeural", rate="-3%", pitch="-2Hz"),
    "K":                 VoiceSpec("en-AU-NatashaNeural", rate="+4%", pitch="-7Hz"),  # alt: en-US-MichelleNeural
    "KATHAY":            VoiceSpec("en-AU-NatashaNeural", rate="+4%", pitch="-7Hz"),
    "A":                 VoiceSpec("en-GB-ThomasNeural", rate="-5%", pitch="-10Hz"),
    "ALBRECHT":          VoiceSpec("en-GB-ThomasNeural", rate="-5%", pitch="-10Hz"),
    "OTT":               VoiceSpec("en-US-BrianNeural", rate="+0%", pitch="-2Hz"),
    "OTTENOK":           VoiceSpec("en-US-BrianNeural", rate="+0%", pitch="-2Hz"),
    "FACELESS":          VoiceSpec(
        "en-US-BrianNeural",
        rate="-4%",
        pitch="-14Hz",
        fx="highpass=f=180,lowpass=f=2800,acrusher=bits=10:mode=log:aa=1",
    ),
    "HEADING":           VoiceSpec("en-US-ChristopherNeural", rate="-4%", pitch="-8Hz"),
}

# TTS-only pronunciation overrides (never touches source markdown).
PRONUNCIATIONS: dict[str, str] = {
    "Phoroneus": "For-oh-nee-us",
    "Dekarchos": "Deh-kar-kos",
    "Decanus": "Deh-kah-nus",
    "Chaac Patera": "Chahk Pah-teh-rah",
    "Opiconsivia": "Oh-pee-kon-siv-ee-ah",
    "Esagila": "Eh-sah-gee-lah",
    "Ottenok": "Ot-ten-ok",
}

SPEAKER_RE = re.compile(r"^([A-Za-z][A-Za-z0-9 ?.'-]{0,24}):\s+(.+)$")


def clean_text(raw: str, apply_pronunciations: bool = True) -> str:
    s = raw.strip()
    # Unescape markdown backslashes
    s = re.sub(r"\\([*_~`\[\]])", r"\1", s)
    # Remove fix markers like ⟦?1⟧ and inline red notes [note: ...] / [why: ...] / <...>
    s = re.sub(r"⟦[^⟧]*⟧", "", s)
    s = re.sub(r"\[(?:note|why|TK):[^\]]*\]", "", s, flags=re.IGNORECASE)
    # Strip markdown emphasis markers
    s = s.replace("***", "").replace("**", "").replace("*", "").replace("__", "").replace("_", "")
    # Tildes are Chip's tonal flourish; strip so TTS doesn't say "tilde"
    s = s.replace("~", "")
    # Apply TTS-only pronunciation hints
    if apply_pronunciations:
        for term, spoken in PRONUNCIATIONS.items():
            s = re.sub(rf"\b{re.escape(term)}\b", spoken, s)
    # Collapse whitespace
    s = re.sub(r"\s+", " ", s).strip()
    return s


def chapter_narrator_key(title: str) -> str:
    low = title.lower()
    if "h3r3t1c" in low or "10b." in low:
        return "KATHAY"
    if "faith on io" in low or "watcher 6" in low or "finding a connection" in low:
        return "NARRATOR_NEUTRAL"
    return "NARRATOR"


def parse_chapters(md_text: str) -> list[tuple[str, list[tuple[str, str]]]]:
    """Return list of (chapter_title, [(speaker_key, text), ...]).
    Special speaker_key '_PAUSE_<ms>' inserts silence."""
    chapters: list[tuple[str, list[tuple[str, str]]]] = []
    cur_title = "00_intro"
    cur_narrator = "NARRATOR"
    cur_items: list[tuple[str, str]] = []

    for raw_line in md_text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        # Skip grey source-note lines and VN [choice] option lines
        if line.startswith("*Source:") or (line.startswith("[") and line.endswith("]") and "," in line):
            continue
        # Chapter heading (# or ##)
        if line.startswith("#"):
            if cur_items:
                chapters.append((cur_title, cur_items))
                cur_items = []
            raw_title = line.lstrip("#").strip()
            cur_title = clean_text(raw_title, apply_pronunciations=False)
            cur_narrator = chapter_narrator_key(cur_title)
            spoken_title = clean_text(raw_title, apply_pronunciations=True)
            cur_items.append(("HEADING", spoken_title))
            cur_items.append(("_PAUSE_1100", ""))
            continue
        # Scene break
        if re.fullmatch(r"(\\\*\s*){3}|(\*\s*){3}|-{3,}", line):
            cur_items.append(("_PAUSE_1000", ""))
            continue

        # Check for speaker tag
        m = SPEAKER_RE.match(line)
        if m:
            raw_spk = m.group(1).strip().rstrip("?").upper()
            utterance = clean_text(m.group(2))
            if raw_spk in CAST and utterance:
                cur_items.append((raw_spk, utterance))
                cur_items.append(("_PAUSE_380", ""))
                continue

        # Otherwise narration
        txt = clean_text(line)
        if txt:
            # Handle inline "[choice]" gracefully if still present
            txt = txt.replace("[choice]", "old-fashioned")
            cur_items.append((cur_narrator, txt))
            cur_items.append(("_PAUSE_320", ""))

    if cur_items:
        chapters.append((cur_title, cur_items))
    return chapters


def slugify(name: str) -> str:
    s = re.sub(r"[^A-Za-z0-9]+", "_", name.lower()).strip("_")
    return s[:48] or "chapter"


def shift_rate(base_rate: str, extra_pct: int) -> str:
    m = re.fullmatch(r"([+-]?\d+)%", base_rate.strip())
    val = int(m.group(1)) if m else 0
    total = val + extra_pct
    return f"{total:+d}%"


async def synth_segment(
    sem: asyncio.Semaphore,
    text: str,
    spec: VoiceSpec,
    extra_rate: int,
    out_mp3: Path,
    ffmpeg_bin: str = "",
) -> None:
    async with sem:
        rate = shift_rate(spec.rate, extra_rate)
        comm = edge_tts.Communicate(text=text, voice=spec.voice, rate=rate, pitch=spec.pitch)
        if spec.fx and ffmpeg_bin:
            raw_mp3 = out_mp3.with_suffix(".raw.mp3")
            await comm.save(str(raw_mp3))
            subprocess.run(
                [ffmpeg_bin, "-y", "-loglevel", "error", "-i", str(raw_mp3), "-af", spec.fx,
                 "-c:a", "libmp3lame", "-b:a", "48k", str(out_mp3)],
                check=True,
            )
            raw_mp3.unlink(missing_ok=True)
        else:
            await comm.save(str(out_mp3))


def make_silence(ffmpeg_bin: str, ms: int, out_mp3: Path) -> None:
    sec = ms / 1000.0
    subprocess.run(
        [
            ffmpeg_bin,
            "-y",
            "-loglevel",
            "error",
            "-f",
            "lavfi",
            "-i",
            "anullsrc=r=24000:cl=mono",
            "-t",
            f"{sec:.3f}",
            "-c:a",
            "libmp3lame",
            "-b:a",
            "48k",
            str(out_mp3),
        ],
        check=True,
    )


def concat_mp3s(ffmpeg_bin: str, files: list[Path], out_mp3: Path) -> None:
    list_file = out_mp3.parent / f".concat_{out_mp3.stem}.txt"
    lines = [f"file '{p.as_posix()}'" for p in files]
    list_file.write_text("\n".join(lines) + "\n", encoding="utf-8")
    try:
        subprocess.run(
            [
                ffmpeg_bin,
                "-y",
                "-loglevel",
                "error",
                "-f",
                "concat",
                "-safe",
                "0",
                "-i",
                str(list_file),
                "-c:a",
                "libmp3lame",
                "-b:a",
                "64k",
                str(out_mp3),
            ],
            check=True,
        )
    finally:
        if list_file.exists():
            list_file.unlink()


async def render_chapter(
    title: str,
    items: list[tuple[str, str]],
    out_mp3: Path,
    ffmpeg_bin: str,
    single_voice: bool,
    extra_rate: int,
) -> None:
    out_mp3.parent.mkdir(parents=True, exist_ok=True)
    sem = asyncio.Semaphore(8)
    with tempfile.TemporaryDirectory(prefix="war_idol_tts_") as tmp:
        tmp_dir = Path(tmp)
        silence_cache: dict[int, Path] = {}
        tasks = []
        ordered_files: list[Path] = []

        # Batch consecutive same-speaker paragraphs? Keeping per-paragraph preserves pauses cleanly.
        for idx, (spk, text) in enumerate(items):
            if spk.startswith("_PAUSE_"):
                ms = int(spk.split("_")[-1])
                if ms not in silence_cache:
                    sil = tmp_dir / f"sil_{ms}.mp3"
                    make_silence(ffmpeg_bin, ms, sil)
                    silence_cache[ms] = sil
                ordered_files.append(silence_cache[ms])
                continue

            spec = CAST["NARRATOR"] if single_voice else CAST.get(spk, CAST["NARRATOR"])
            seg = tmp_dir / f"seg_{idx:04d}.mp3"
            ordered_files.append(seg)
            tasks.append(synth_segment(sem, text, spec, extra_rate, seg, ffmpeg_bin))

        await asyncio.gather(*tasks)
        concat_mp3s(ffmpeg_bin, ordered_files, out_mp3)


async def build_audition(out_mp3: Path, ffmpeg_bin: str) -> None:
    samples = [
        ("HEADING", "Voice audition for Phoroneus.", CAST["HEADING"]),
        (
            "P1",
            "Option 1, Christopher, pitched down. Lady, you've got no gun, no muscle, and no dictionary. What's a tart like you doing out here?",
            VoiceSpec("en-US-ChristopherNeural", rate="-3%", pitch="-4Hz"),
        ),
        (
            "P2",
            "Option 2, Andrew, warm and grounded. Lady, you've got no gun, no muscle, and no dictionary. What's a tart like you doing out here?",
            VoiceSpec("en-US-AndrewNeural", rate="-4%", pitch="-5Hz"),
        ),
        (
            "P3",
            "Option 3, Guy, rougher edge. Lady, you've got no gun, no muscle, and no dictionary. What's a tart like you doing out here?",
            VoiceSpec("en-US-GuyNeural", rate="-4%", pitch="-5Hz"),
        ),
        (
            "P4",
            "Option 4, Steffan, flat and clipped. Lady, you've got no gun, no muscle, and no dictionary. What's a tart like you doing out here?",
            VoiceSpec("en-US-SteffanNeural", rate="-4%", pitch="-4Hz"),
        ),
        ("HEADING", "Voice audition for Chip.", CAST["HEADING"]),
        (
            "C1",
            "Option 1, Ava Multilingual. Privetstuyu vas! Konbanwa! Nei hou ma! Chip here, reporting to you from this cool bar in the seedy underbelly of Io!",
            VoiceSpec("en-US-AvaMultilingualNeural", rate="+6%", pitch="+6Hz"),
        ),
        (
            "C2",
            "Option 2, Emma Multilingual. Privetstuyu vas! Konbanwa! Nei hou ma! Chip here, reporting to you from this cool bar in the seedy underbelly of Io!",
            VoiceSpec("en-US-EmmaMultilingualNeural", rate="+6%", pitch="+6Hz"),
        ),
        (
            "C3",
            "Option 3, Ana, brighter cartoon energy. Privetstuyu vas! Konbanwa! Nei hou ma! Chip here, reporting to you from this cool bar in the seedy underbelly of Io!",
            VoiceSpec("en-US-AnaNeural", rate="+4%", pitch="+2Hz"),
        ),
    ]
    out_mp3.parent.mkdir(parents=True, exist_ok=True)
    sem = asyncio.Semaphore(4)
    with tempfile.TemporaryDirectory(prefix="war_idol_aud_") as tmp:
        tmp_dir = Path(tmp)
        sil = tmp_dir / "sil.mp3"
        make_silence(ffmpeg_bin, 650, sil)
        tasks = []
        files: list[Path] = []
        for idx, (_, text, spec) in enumerate(samples):
            seg = tmp_dir / f"aud_{idx:02d}.mp3"
            tasks.append(synth_segment(sem, text, spec, 0, seg))
            files.extend([seg, sil])
        await asyncio.gather(*tasks)
        concat_mp3s(ffmpeg_bin, files, out_mp3)


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate free multi-voice Ear Pass MP3s with edge-tts.")
    parser.add_argument("input", nargs="?", type=Path, help="Markdown chapter/tab file to convert")
    parser.add_argument("--out-dir", type=Path, default=None, help="Output folder (default: scratch/audio/<stem>)")
    parser.add_argument("--chapter", type=str, default=None, help="Only render chapters whose title contains this substring (e.g. '02')")
    parser.add_argument("--single-voice", action="store_true", help="Read everything in Phoroneus's narrator voice")
    parser.add_argument("--rate", type=int, default=0, help="Global speed adjustment in percent (e.g. 10 for +10%%)")
    parser.add_argument("--audition", action="store_true", help="Generate a short voice audition MP3 for Phoroneus & Chip")
    args = parser.parse_args()

    ffmpeg_bin = shutil.which("ffmpeg")
    if not ffmpeg_bin:
        raise SystemExit("ffmpeg not found on PATH.")

    if args.audition:
        out = Path("scratch/audio/audition_phoro_chip.mp3")
        asyncio.run(build_audition(out, ffmpeg_bin))
        print(f"Wrote audition MP3: {out.resolve()}")
        return

    if not args.input or not args.input.exists():
        raise SystemExit("Provide an existing markdown file (or pass --audition).")

    out_dir = args.out_dir or (Path("scratch/audio") / args.input.stem)
    chapters = parse_chapters(args.input.read_text(encoding="utf-8-sig"))
    if args.chapter:
        chapters = [(t, it) for (t, it) in chapters if args.chapter.lower() in t.lower()]
        if not chapters:
            raise SystemExit(f"No chapter matching {args.chapter!r}.")

    for title, items in chapters:
        out_mp3 = out_dir / f"{slugify(title)}.mp3"
        print(f"Rendering: {title} ({sum(1 for s, _ in items if not s.startswith('_PAUSE_'))} lines) -> {out_mp3}", flush=True)
        asyncio.run(render_chapter(title, items, out_mp3, ffmpeg_bin, args.single_voice, args.rate))

    print(f"Done! Files in: {out_dir.resolve()}")


if __name__ == "__main__":
    main()
