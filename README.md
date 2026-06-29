# 🚌 Malaysian License Plate Recognition & State Identification — Bus & Van Pipeline

![MATLAB](https://img.shields.io/badge/MATLAB-R2024a-orange?logo=mathworks)
![Computer Vision](https://img.shields.io/badge/Computer%20Vision-Classical%20CV-blue)
![OCR](https://img.shields.io/badge/OCR-MATLAB%20Built--in-green)
![Accuracy](https://img.shields.io/badge/Overall%20Accuracy-80%25-brightgreen)
![Module](https://img.shields.io/badge/Module-CT036--3--3%20IPPR-purple)
![Institution](https://img.shields.io/badge/APU-Malaysia-red)

> A classical image processing pipeline for automatic license plate detection, OCR-based text extraction, and Malaysian state identification — implemented in MATLAB without any deep learning. Tested on a combined dataset of **buses and vans** across diverse urban and suburban scenarios.

**Author:** Dhruba Rahman (TP075774)  
**Module:** CT036-3-3 — Image Processing, Computer Vision and Pattern Recognition  
**Institution:** Asia Pacific University of Technology & Innovation (APU), Malaysia

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Problem Statement](#problem-statement)
3. [Methodology](#methodology)
   - [Image Processing Pipeline](#image-processing-pipeline)
   - [Preprocessing](#1-preprocessing)
   - [Plate Localisation](#2-plate-localisation)
   - [Character Segmentation](#3-character-segmentation)
   - [OCR & State Classification](#4-ocr--state-classification)
4. [Experimental Results](#experimental-results)
   - [Bus Dataset](#bus-dataset-results)
   - [Van Dataset](#van-dataset-results)
5. [Key Findings](#key-findings)
6. [Tech Stack](#tech-stack)
7. [Project Structure](#project-structure)
8. [How to Reproduce](#how-to-reproduce)
9. [Limitations](#limitations)
10. [References](#references)

---

## Overview

This project implements a **License Plate Recognition (LPR) and State Identification System (SIS)** for Malaysian vehicles using classical computer vision techniques in MATLAB. The pipeline does not rely on any neural network or deep learning model — it achieves recognition entirely through deterministic image processing operations, heuristic filtering, and rule-based classification.

The work covers two vehicle categories — **buses** and **vans** — with test cases drawn from real-world images captured under varying lighting conditions, distances, and angles. The system outputs the detected plate string and maps it to one of Malaysia's registered states or special plate categories (e.g. Military, KL Federal, Johor).

**Overall accuracy: 80%** across 20 test images (11 buses + 9 vans).

---

## Problem Statement

Malaysian license plates present several challenges that make automated recognition non-trivial:

- **Heterogeneous formats:** Plates differ in prefix convention, character count, layout (single vs. double row), and physical size across states and vehicle types.
- **Environmental variability:** Real-world images contain motion blur, glare, shadows, and low-contrast scenarios.
- **OCR edge cases:** Visually similar characters (e.g. `W/V/M/N`, `Q/0`, `H`) cause substitution errors under binarisation noise.
- **No standard mounting position:** Plate position varies significantly between buses, vans, and other heavy vehicles.

The goal is to build a **robust, learning-free pipeline** that handles these challenges for the bus and van vehicle classes and correctly identifies both the plate string and the corresponding Malaysian state/plate type.

---

## Methodology

### Image Processing Pipeline

The full pipeline follows a sequential multi-stage architecture:

![Pipeline Diagram](docs/images/pipeline_diagram.png)
*Figure 1 — End-to-end image processing pipeline: from vehicle image upload to state classification output*

---

### 1. Preprocessing

The raw vehicle image undergoes several transformations before plate localisation:

| Step | Technique | Purpose |
|------|-----------|---------|
| Grayscale conversion | Single-channel intensity | Reduces computational load, removes colour dependency |
| Contrast enhancement | Global stretch / CLAHE / Top-hat | Improves character discernibility under varying lighting |
| Noise reduction | Median filtering | Suppresses high-frequency sensor noise |
| Binary thresholding | Otsu's global / Adaptive local | Converts image to binary for further analysis |
| Polarity normalisation | Inversion | Ensures plate characters appear as foreground |
| Morphological opening | Erosion → dilation | Removes small noise artefacts |
| Morphological closing | Dilation → erosion | Fills intra-character gaps; reinforces rectangular plate structure |

---

### 2. Plate Localisation

Candidate plate regions are extracted from the binary/edge image via:

1. **Edge detection** — Canny or Sobel vertical-edge filter detects strong vertical edges characteristic of plate characters.
2. **Connected component analysis** — Blob detection identifies candidate regions.
3. **Geometric filtering** — Candidates are filtered on aspect ratio, area, solidity, and positional heuristics.
4. **Heuristic scoring** — When multiple candidates remain, a scoring function based on spatial/geometric attributes selects the most probable plate region.

---

### 3. Character Segmentation

Once the plate ROI is cropped:

1. **Adaptive binarisation** is re-applied to the plate region for improved local contrast.
2. **Area-based noise removal** eliminates small artefacts.
3. **Connected component segmentation** treats each blob as a character candidate.
4. **Geometric constraint filtering** removes non-character blobs based on height, width, and area ratios relative to plate size.
5. **Left-to-right sorting** orders the surviving blobs before passing to OCR.

---

### 4. OCR & State Classification

- **MATLAB OCR engine** runs on each segmented character region and outputs the alphanumeric string.
- **Post-processing** applies regex-based validation and confidence thresholding to clean the raw output.
- **State/prefix mapping** decodes the plate prefix (e.g. `J` → Johor, `W/V` → Kuala Lumpur, `ZC/ZU` → Military, `GG` → Special Series) and assigns the corresponding registered state.

This prefix-based classification proves more robust than exact string matching — even partial OCR recognition is often sufficient for a correct state identification.

---

## Experimental Results

### Bus Dataset Results

**11 bus images tested | 9 correctly recognised | Accuracy: 81.8%**

#### Sample — Bus 1: JRP6240 (Johor) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Bus 1 Original](docs/images/bus01_original.jpg) | ![Bus 1 Processing](docs/images/bus01_processing.png) | ![Bus 1 Result](docs/images/bus01_result.png) |

*Figure 2 — Bus 1 (plate: JRP6240). Pipeline stages: grayscale → edge detection → morphological mask → plate localisation → binary thresholding → character segmentation → OCR.*

---

#### Sample — Bus 2: JHA1062 (Johor) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Bus 2 Original](docs/images/bus02_original.jpg) | ![Bus 2 Processing](docs/images/bus02_processing.png) | ![Bus 2 Result](docs/images/bus02_result.png) |

*Figure 3 — Bus 2 (plate: JHA1062). Standard Johor plate; all characters correctly segmented and recognised.*

---

#### Sample — Bus 3: VHH3907 (Kuala Lumpur) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Bus 3 Original](docs/images/bus03_original.jpg) | ![Bus 3 Processing](docs/images/bus03_processing.png) | ![Bus 3 Result](docs/images/bus03_result.png) |

*Figure 4 — Bus 3 (plate: VHH3907). Kuala Lumpur `V`-series plate; successfully localised and recognised.*

---

#### Sample — Bus 9: WVJ8156 (rapidKL, Kuala Lumpur) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Bus 9 Original](docs/images/bus09_original.jpg) | ![Bus 9 Processing](docs/images/bus09_processing.png) | ![Bus 9 Result](docs/images/bus09_result.png) |

*Figure 5 — Bus 9 (plate: WVJ8156). RapidKL public bus; complex front-facing angle handled correctly.*

---

#### Sample — Bus 11: ZU1343 (Military) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Bus 11 Original](docs/images/bus11_original.jpg) | ![Bus 11 Processing](docs/images/bus11_processing.png) | ![Bus 11 Result](docs/images/bus11_result.png) |

*Figure 6 — Bus 11 (plate: ZU1343). Military vehicle with camouflage body; plate successfully isolated and classified as Military.*

---

#### Bus Results Table

| # | Actual Plate | Detected Plate | Actual State | Detected State | Status |
|---|---|---|---|---|---|
| 1 | JRP6240 | JRP6240 | Johor | Johor | ✅ |
| 2 | JHA1062 | JHA1062 | Johor | Johor | ✅ |
| 3 | VHH3907 | VHH3907 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 4 | WUW8436 | WUW8436 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 5 | WVH6254 | WVH6254 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 6 | WVL713 | **WL713** | Kuala Lumpur | Kuala Lumpur | ⚠️ |
| 7 | VHK3264 | **VK3264** | Kuala Lumpur | Kuala Lumpur | ⚠️ |
| 8 | WVE4823 | WVE4823 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 9 | WVJ8156 | WVJ8156 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 10 | ZC6534 | ZC6534 | Military | Military | ✅ |
| 11 | UPM6599 | UPM6599 | Special | Special | ✅ |

**State identification accuracy: 100%** (all 11 plates correctly classified by state/type, even in error cases)

#### Bus Failure Analysis

![Bus Failed Cases](docs/images/failed_bus_WVL713_VHK3264.png)
*Figure 7 — Bus failure cases: WVL713 recognised as WL713, VHK3264 recognised as VK3264. Both are character omission errors caused by visually similar adjacent characters (V/W/H) being merged during segmentation.*

---

### Van Dataset Results

**9 van images tested | 7 correctly recognised | Accuracy: 77.8%**

#### Sample — Van 1: JSW2669 (Johor) ⚠️

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Van 1 Original](docs/images/van01_original.jpg) | ![Van 1 Processing](docs/images/van01_processing.png) | ![Van 1 Result](docs/images/van01_result.png) |

*Figure 8 — Van 1 (plate: JSW2669, detected: JSN2669). The `W` character was misread as `N` — a common OCR error caused by font similarity under binarisation noise.*

---

#### Sample — Van 7: GG6 (Special Series) ✅

| Original Image | Processing Pipeline | Detection Result |
|:-:|:-:|:-:|
| ![Van 7 Original](docs/images/van07_original.jpg) | ![Van 7 Processing](docs/images/van07_processing.png) | ![Van 7 Result](docs/images/van07_result.png) |

*Figure 9 — Van 7 (plate: GG6). Toyota Alphard luxury vehicle with a custom Special Series plate; minimal characters extracted and correctly classified.*

---

#### Van Results Table

| # | Actual Plate | Detected Plate | Actual State | Detected State | Status |
|---|---|---|---|---|---|
| 1 | JSW2669 | **JSN2669** | Johor | Johor | ⚠️ |
| 2 | JXH1828 | JXH1828 | Johor | Johor | ✅ |
| 3 | JHW6236 | JHW6236 | Johor | Johor | ✅ |
| 4 | JQV9538 | **J0V9538** | Johor | Johor | ⚠️ |
| 5 | VLJ1890 | VLJ1890 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 6 | WCU8444 | WCU8444 | Kuala Lumpur | Kuala Lumpur | ✅ |
| 7 | ZC6526 | ZC6526 | Military | Military | ✅ |
| 8 | ZU1343 | ZU1343 | Military | Military | ✅ |
| 9 | GG6 | GG6 | Special | Special | ✅ |

**State identification accuracy: 100%** (all 9 vans correctly classified by state/type)

#### Van Failure Analysis

![Van Failed Cases](docs/images/failed_van_JQV9538_JSW2669.png)
*Figure 10 — Van failure cases: JQV9538 detected as J0V9538 (Q→0 substitution) and JSW2669 detected as JSN2669 (W→N substitution). Both errors stem from geometric similarity of the affected characters under binary thresholding and morphological noise.*

---

## Key Findings

### 1. State Classification Outperforms String Accuracy

Despite 20% of plate strings having one or more character errors, **state/plate-type classification was 100% correct** across the entire bus and van dataset. This confirms that prefix-based classification is substantially more robust than full-string OCR matching for real-world LPR deployment.

### 2. Primary Failure Mode: OCR Character Substitution

All recognition errors were character substitution or omission at the character level — not failures in plate detection. The most common error pairs:

| Confused Pair | Root Cause |
|---|---|
| `W` / `N` | Geometric similarity; insufficient contrast after binarisation |
| `Q` / `0` | Near-identical shape under morphological noise |
| `V` / `W` / `H` | Adjacent characters merged during segmentation |

### 3. Specialised Plate Types Handled Correctly

The pipeline correctly identified Military (`ZC`, `ZU` prefix) and Special Series (`GG`, `UPM`) plates, which have non-standard formats. This demonstrates that the prefix-rule classification module generalises beyond the standard state series.

### 4. Classical CV vs. Deep Learning

The system achieves 80% overall accuracy using no machine learning. While this is competitive for controlled scenarios, it is bounded by the deterministic nature of the OCR and the sensitivity of the morphological pipeline to image quality. Deep learning approaches (e.g. YOLO + CRNN) would be expected to substantially outperform this baseline on out-of-distribution images.

---

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Language | MATLAB (R2024a) |
| Preprocessing | Image Processing Toolbox — `rgb2gray`, `histeq`, `adapthisteq`, `medfilt2`, `imbinarize`, `graythresh` |
| Morphological Ops | `imerode`, `imdilate`, `imopen`, `imclose`, `strel` |
| Plate Localisation | `bwconncomp`, `regionprops`, `bwlabel` |
| OCR | `ocr()` — MATLAB built-in OCR engine |
| State Classification | Rule-based prefix mapping (custom MATLAB script) |
| GUI | MATLAB App Designer |
| Dataset | Real-world images sourced from Malaysian road databases |

---

## Project Structure

```
lpr-malaysia-bus-van/
├── README.md
├── docs/
│   └── images/
│       ├── pipeline_diagram.png          # Full processing pipeline flowchart
│       ├── bus01_original.jpg            # Bus test case 1 – original image
│       ├── bus01_processing.png          # Bus test case 1 – pipeline stages
│       ├── bus01_result.png              # Bus test case 1 – OCR output
│       ├── ...                           # Additional bus test cases (2–11)
│       ├── van01_original.jpg            # Van test case 1 – original image
│       ├── van01_processing.png          # Van test case 1 – pipeline stages
│       ├── van01_result.png              # Van test case 1 – OCR output
│       ├── ...                           # Additional van test cases (2–9)
│       ├── failed_bus_WVL713_VHK3264.png # Bus failure case analysis
│       └── failed_van_JQV9538_JSW2669.png# Van failure case analysis
├── src/
│   ├── preprocess.m                      # Grayscale, contrast, noise reduction
│   ├── localise_plate.m                  # Edge detection + blob filtering
│   ├── segment_characters.m              # Connected component character extraction
│   ├── recognise_ocr.m                   # MATLAB OCR + post-processing
│   ├── classify_state.m                  # Prefix → state mapping
│   └── main_pipeline.m                   # Entry point; orchestrates all stages
├── data/
│   ├── buses/                            # 11 bus test images
│   └── vans/                             # 9 van test images
└── gui/
    └── LPR_App.mlapp                     # MATLAB App Designer GUI
```

---

## How to Reproduce

### Prerequisites

- MATLAB R2021b or later
- Image Processing Toolbox
- Computer Vision Toolbox (for `ocr()`)

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/dhruba-rahman/lpr-malaysia-bus-van.git
cd lpr-malaysia-bus-van
```

```matlab
% 2. Open MATLAB and set the working directory
cd('path/to/lpr-malaysia-bus-van')

% 3. Run the full pipeline on a single image
result = main_pipeline('data/buses/bus01.jpg', 'bus');
disp(result.plate)      % e.g. 'JRP6240'
disp(result.state)      % e.g. 'Johor'

% 4. Run batch evaluation on all test images
run_evaluation('data/buses/', 'bus');
run_evaluation('data/vans/', 'van');

% 5. Launch the GUI
open('gui/LPR_App.mlapp')
```

### GUI Usage

1. Launch `LPR_App.mlapp` in MATLAB App Designer or double-click the `.mlapp` file.
2. Select the vehicle category (Bus / Van) from the dropdown.
3. Upload a vehicle image.
4. Click **Run** — the GUI displays each pipeline stage and the final plate/state output.

---

## Limitations

| # | Limitation | Impact |
|---|---|---|
| 1 | **OCR character confusion** (`W/N`, `Q/0`, `V/H`) | ~20% of plates have one or more character-level errors |
| 2 | **Double-row plates** | The pipeline is optimised for single-row plates; two-line layouts (common in trucks/lorries) cause segmentation failures |
| 3 | **Heuristic plate localisation** | Cannot reliably distinguish plate regions from visually similar textures (grills, bumper text, decals) |
| 4 | **Static image only** | No temporal processing — motion blur in a single frame is not recoverable |
| 5 | **No deep learning** | Performance ceiling is lower than CNN-based detectors (YOLO, SSD) for complex backgrounds |

### Future Directions

- **Deep Learning Localisation:** Replace heuristic blob filtering with a YOLO-v8 or SSD detector fine-tuned on Malaysian plate data to improve recall on complex backgrounds.
- **Pre-OCR Character Separation:** Apply Projection Profile Analysis before OCR to resolve fused characters and reduce omission errors.
- **Video Stream Integration:** Implement temporal redundancy (frame integration) to suppress transient blur and glare artefacts.

---

## References

Abdullah, M., Ali, M., Bakhtan, H., & Mokhtar, S. (2017). Number plate recognition of Malaysia vehicles using smearing algorithm. *Sci.Int.(Lahore)*, *29*(4), 823–827.

Ammar, A., Koubaa, A., Boulila, W., Benjdira, B., & Alhabashi, Y. (2023). A multi-stage deep-learning-based vehicle and license plate recognition system with real-time edge inference. *Sensors*, *23*(4), 2120. https://doi.org/10.3390/s23042120

Chan, Y. H. (2016). *Licence plate recognition with motion blur*. https://yihao001.github.io/projects/ureca_alpr/

Dey, S., Choudhury, A., & Mukherjee, J. (2014). An efficient technique to locate number plate using morphological edge detection and character matching algorithm. *International Journal of Computer Applications*, *101*(15), 36–41. https://doi.org/10.5120/17766-8883

FMT. (2021, November 4). *Know your Malaysian vehicle number plates*. Free Malaysia Today. https://www.freemalaysiatoday.com/category/leisure/automotive/2021/11/04/know-your-malaysian-vehicle-number-plates

Kuken Raj Pugalenthy, Mohd Afif, A., & Bin, R. (2022). Malaysian vehicle license plate recognition using deep learning and computer vision. *Lecture Notes in Electrical Engineering*, 1011–1023. https://doi.org/10.1007/978-981-16-8690-0_88

Lubna, Mufti, N., & Shah, S. A. A. (2021). Automatic number plate recognition: A detailed survey of relevant algorithms. *Sensors*, *21*(9), 3028. https://doi.org/10.3390/s21093028

Sultan, F., Khan, K., Shah, Y. A., Shahzad, M., Khan, U., & Mahmood, Z. (2023). Towards automatic license plate recognition in challenging conditions. *Applied Sciences*, *13*(6), 3956. https://doi.org/10.3390/app13063956

Tejaswi S, Babu, T., & Tejaswi K. (2024). A comparative analysis of image processing and deep learning techniques for license plate recognition in difficult environments. *Proceedings of ICICNIS 2024*, 1225–1231. https://doi.org/10.1109/icicnis64247.2024.10823137

Xu, L., Shang, W., Lin, W., & Huang, W. (2021). *License plate detection methods based on OpenCV*. https://doi.org/10.1109/snpdwinter52325.2021.00012

---

<p align="center">
  Made with MATLAB · APU Malaysia · CT036-3-3 IPPR · 2025<br>
  <a href="https://github.com/dhruba-rahman">Dhruba Rahman</a>
</p>
