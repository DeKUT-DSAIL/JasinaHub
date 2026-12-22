# JasinaHub Pilot Prompt Inventory

This directory contains the health-related prompt inventory used during the Kikuyu speech-data collection pilot conducted from **16 January to 18 February 2026** (followed by transcription from 17 March to 14 May 2026).

## Contents

- **`pilot_prompts_kikuyu_health.csv`** — The complete set of **369 health-related Kikuyu prompts** presented to 25 adult Kikuyu-speaking contributors across four dialects (_Kĩ-mũrang'a_, _Kabete_, _kĩ-ndia/gĩ-gĩchũgũ_, and _kĩ-mathĩra_).

## File Schema

| Column          | Description                                                            |
| :-------------- | :--------------------------------------------------------------------- |
| `prompt_id`     | Sequential unique identifier (`1`–`369`).                              |
| `display_order` | Order in which the prompt appeared in the pilot inventory (`1`–`369`). |
| `prompt_text`   | Exact Kikuyu prompt text shown to contributors (UTF-8 encoded).        |
| `language`      | ISO 639-3 language code (`kik` for Kikuyu).                            |
| `domain`        | Thematic domain (`health`).                                            |

## Notes

- Some prompts reference visual aids (e.g., _"Tarĩria mbica ino..."_ — "Describe this image..."). These prompts were accompanied by images in the platform during collection.
- This file contains **prompt metadata only**. No contributor audio, transcripts, pseudonyms, or personal information are included in this repository.
- Ethics approval for the pilot study was granted by the Dedan Kimathi University of Technology Scientific Ethics Review Committee (`DeKUT/ISREC/03422/109`).

## License

This prompt inventory is released under the same license as the repository (see the root `LICENSE` file).

## Citation

If you use this prompt inventory in your research, please cite the JasinaHub software repository.
