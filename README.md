# OvaScan

**OvaScan** is an iOS app for exploring ovarian tumor ultrasound images with machine learning. Pick an image, run an on-device segmentation model, adjust the overlay, and review a Grad-CAM heat map and quantitative radiomic features, all in one SwiftUI app.

> **Research and educational use only.** OvaScan is an assistive prototype, not a diagnostic device, and has not been clinically validated. Results must not be used to make medical decisions.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/images/originalimage.png" width="220" alt="Upload Image from local device"><br><b>Upload Image from local device/b></td>
    <td align="center"><img src="docs/images/segmentation.png" width="220" alt="Segmentation result with overlay slider"><br><b>Segmentation + overlay slider</b></td>
    <td align="center"><img src="docs/images/gradcam.png" width="220" alt="Grad-CAM heat map"><br><b>Grad-CAM heat map</b></td>
    <td align="center"><img src="docs/images/radiomics.png" width="220" alt="Radiomic features"><br><b>Radiomic features</b></td>
  </tr>
</table>

*Screenshots use a publicly available / de-identified example image.*

## Features

- **Image input:** choose an image from the photo library or the Files app.
- **On-device tumor segmentation:** a U-Net converted to Core ML runs locally; the predicted mask is resized back to the original image so nothing is distorted.
- **Adjustable overlay:** a transparency slider with 25 / 50 / 75% presets updates the overlay live without re-running the model.
- **Grad-CAM heat map:** visualizes which regions most influenced the model, with a legend and interpretation guide.
- **Radiomics:** extracts quantitative features from the image and mask, shown as feature cards, with **Export CSV**, **Copy**, and share-sheet support.
- **Save to Photos:** save the segmented overlay or the heat map.
- **Learning resources:** curated articles on ovarian cancer and imaging, a nearby-clinic finder (MapKit), and a glossary with a video walkthrough.
- **Delete All:** clears the image, segmentation, Grad-CAM, and radiomics data from the session.

## How it works

```
 Photo / file
      │  resize to 256×256
      ▼
 Core ML U-Net (on device)  ──►  mask  ──►  resized to original  ──►  overlay + opacity slider
      │                                  │
      │ (image, 256×256)                 │ (image + binary mask)
      ▼                                  ▼
 POST /gradcam                       POST /radiomics        ← local Python backend (127.0.0.1:5050)
      ▼                                  ▼
 Grad-CAM heat map                  Radiomic features → results screen / CSV
```

Segmentation runs on the device. Grad-CAM and radiomics are computed by a separate Python service the app calls over HTTP (see [Backend](#backend-gradcam-and-radiomics)).

## Requirements

- A Mac with **Xcode** (the app uses SwiftUI `NavigationStack`, so the deployment target is **iOS 16+**)
- The **`ovarian_unet.mlpackage`** Core ML model (see below)
- The **backend service** running locally, for Grad-CAM and radiomics

## Getting started

1. **Clone the repository**
   ```bash
   git clone https://github.com/aarnavg54/Ovascan.git
   cd Ovascan
   open OvarianTumorApp2.xcodeproj
   ```
2. **Add the Core ML model.** The model files are too large to store in the repository, so download `ovarian_unet.mlpackage` from the [Releases](https://github.com/aarnavg54/Ovascan/releases) page, unzip it, and drag it into the Xcode project (check the app target). Keep the file name: the code relies on the Xcode-generated `ovarian_unet` class.
3. **Start the backend** on port 5050 (see below).
4. **Run** the app on an iOS Simulator (⌘R).

> The app talks to `http://127.0.0.1:5050`. This works in the **Simulator**. On a **physical iPhone**, `127.0.0.1` refers to the phone itself, so change the URL in `GradCAMService.swift` and `SegmentationViewModel.swift` to your Mac's LAN IP address.

## Models

| Model | Purpose | Status |
|---|---|---|
| `ovarian_unet.mlpackage` | U-Net segmentation, 256×256 image input, mask output | **Used by the app** |
| `OvarianTumorSegmenter.mlpackage` | Segmentation model (256×256, 3-channel input) | Exported, not referenced in the current code |
| `OvarianTumorDetector.mlpackage` | Detection model | Exported, not referenced in the current code |

All models were converted from PyTorch (TorchScript) with `coremltools`.

## Backend: Grad-CAM and radiomics

The app expects a local HTTP service with two JSON endpoints:

**`POST /gradcam`**
```jsonc
// request
{ "image": "<base64 JPEG, 256×256>" }
// response
{ "gradcam": "<base64 image>" }
```

**`POST /radiomics`**
```jsonc
// request
{
  "image":  "<base64 PNG, 256×256>",
  "mask":   [0, 1, 1, 0, ...],   // flattened binary mask, width × height values
  "width":  256,
  "height": 256
}
// response: feature name → value
{ "feature_name": 0.123, ... }
```

## Project structure

| File | Role |
|---|---|
| `OvarianTumorApp2App.swift` | App entry point; creates the shared view model |
| `HomeView.swift` | Landing screen and navigation |
| `ContentView.swift` | Main analysis screen (upload, segment, overlay slider, actions) |
| `SegmentationViewModel.swift` | Pipeline: Core ML inference, overlay rendering, backend calls, state |
| `GradCAMService.swift` | Networking for the `/gradcam` endpoint |
| `GradCAMDisplayView.swift` | Heat map screen, legend, interpretation guide |
| `RadiomicsResultsView.swift` | Radiomic feature cards, CSV export, copy, share |
| `ResourcesView.swift` | Articles and nearby-clinic search |
| `GlossaryDemonstration.swift` | Glossary and video walkthrough |
| `AboutUs.swift` | About screen |
| `UploadSection.swift`, `ImagePicker.swift` | Photo-library and file pickers |
| `ImageCard.swift`, `PrimaryButton.swift`, `HeaderSection.swift` | Reusable UI components |
| `UIImage+Resize.swift` | Image resizing helper |
| `Info.plist` | Photo-library permissions and network settings |

## Tech stack

Swift · SwiftUI · Core ML · PhotosUI · MapKit · URLSession · PyTorch → Core ML (`coremltools`)

## Limitations

- Not clinically validated; no accuracy metrics are reported in this repository.
- Grad-CAM and radiomics require the separate backend; segmentation alone works without it.
- The file picker only decodes standard image files (PDF pages are not rendered).
- The backend URL is currently hard-coded to localhost.

## License

No license has been specified yet. All rights reserved unless a license is added.- The **`ovarian_unet.mlpackage`** Core ML model (see below)
- The **backend service** running locally, for Grad-CAM and radiomics

## Getting started

1. **Clone the repository**
   ```bash
   git clone https://github.com/aarnavg54/Ovascan.git
   cd Ovascan
   open OvarianTumorApp2.xcodeproj
   ```
2. **Add the Core ML model.** The model files are too large to store in the repository, so download `ovarian_unet.mlpackage` from the [Releases](https://github.com/aarnavg54/Ovascan/releases) page, unzip it, and drag it into the Xcode project (check the app target). Keep the file name: the code relies on the Xcode-generated `ovarian_unet` class.
3. **Start the backend** on port 5050 (see below).
4. **Run** the app on an iOS Simulator (⌘R).

> The app talks to `http://127.0.0.1:5050`. This works in the **Simulator**. On a **physical iPhone**, `127.0.0.1` refers to the phone itself, so change the URL in `GradCAMService.swift` and `SegmentationViewModel.swift` to your Mac's LAN IP address.

## Models

| Model | Purpose | Status |
|---|---|---|
| `ovarian_unet.mlpackage` | U-Net segmentation, 256×256 image input, mask output | **Used by the app** |
| `OvarianTumorSegmenter.mlpackage` | Segmentation model (256×256, 3-channel input) | Exported, not referenced in the current code |
| `OvarianTumorDetector.mlpackage` | Detection model | Exported, not referenced in the current code |

All models were converted from PyTorch (TorchScript) with `coremltools`.

## Backend: Grad-CAM and radiomics

The app expects a local HTTP service with two JSON endpoints:

**`POST /gradcam`**
```jsonc
// request
{ "image": "<base64 JPEG, 256×256>" }
// response
{ "gradcam": "<base64 image>" }
```

**`POST /radiomics`**
```jsonc
// request
{
  "image":  "<base64 PNG, 256×256>",
  "mask":   [0, 1, 1, 0, ...],   // flattened binary mask, width × height values
  "width":  256,
  "height": 256
}
// response: feature name → value
{ "feature_name": 0.123, ... }
```

## Project structure

| File | Role |
|---|---|
| `OvarianTumorApp2App.swift` | App entry point; creates the shared view model |
| `HomeView.swift` | Landing screen and navigation |
| `ContentView.swift` | Main analysis screen (upload, segment, overlay slider, actions) |
| `SegmentationViewModel.swift` | Pipeline: Core ML inference, overlay rendering, backend calls, state |
| `GradCAMService.swift` | Networking for the `/gradcam` endpoint |
| `GradCAMDisplayView.swift` | Heat map screen, legend, interpretation guide |
| `RadiomicsResultsView.swift` | Radiomic feature cards, CSV export, copy, share |
| `ResourcesView.swift` | Articles and nearby-clinic search |
| `GlossaryDemonstration.swift` | Glossary and video walkthrough |
| `AboutUs.swift` | About screen |
| `UploadSection.swift`, `ImagePicker.swift` | Photo-library and file pickers |
| `ImageCard.swift`, `PrimaryButton.swift`, `HeaderSection.swift` | Reusable UI components |
| `UIImage+Resize.swift` | Image resizing helper |
| `Info.plist` | Photo-library permissions and network settings |

## Tech stack

Swift · SwiftUI · Core ML · PhotosUI · MapKit · URLSession · PyTorch → Core ML (`coremltools`)

## Limitations

- Not clinically validated; no accuracy metrics are reported in this repository.
- Grad-CAM and radiomics require the separate backend; segmentation alone works without it.
- The file picker only decodes standard image files (PDF pages are not rendered).
- The backend URL is currently hard-coded to localhost.

## License

No license has been specified yet. All rights reserved unless a license is added.
