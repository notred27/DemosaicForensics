# CFAv2: Detecting AI-generated images from camera artifacts

Code from my research on telling real photos apart from AI-generated images, using the traces a camera's color filter array (CFA) leaves in a picture.

A camera sensor records only one color per pixel, through a Bayer filter, and the camera fills in the other two colors by interpolating from neighboring pixels (demosaicing). That leaves small, regular correlations between pixels. Images from diffusion models and GANs never went through that step, so they don't have them.

To measure this, I re-run the demosaicing on an image and compare the result with the original. A real photo changes very little, because it was already interpolated; a generated image changes more.

## Features

`matlab/CFA_FeatureGenerator.m` takes an image, mosaics it with a Bayer pattern, re-interpolates it and computes the percent error:

- **F2:** the per-channel error, a 3-value vector (R, G, B).
- **F1:** the sum of F2, a single number.

I compare four interpolation algorithms (bilinear, bicubic, smooth hue and gradient-based) and the four Bayer layouts. `matlab/AdaptiveGradient.m` adds an adaptive-gradient interpolation as a fifth.

![F1 distributions for AI-generated images, for each interpolation algorithm](figures/fakeDist.jpg)

## Experiments

I tested on the ARIA dataset: real photos and images from DALL·E, DreamStudio, Midjourney and StarryAI, both text-to-image (T2I) and image-to-image (IT2I), across three categories (disaster, Instagram and news).

- **Threshold on F1** (`matlab/main.m`): classifies one image as real or generated, using the minimum F1 across the four algorithms and a threshold of 1.33.
- **MLP on F2** (`python/train.py`): a small PyTorch network trained on the adaptive-gradient F2 features. It reached about 74% test accuracy and an ROC AUC of 0.82.
- **CNNs** (`matlab/train.m`, `matlab/cnn_test_ARIA_small.m`): MATLAB CNNs trained on small, medium and large splits of ARIA, as a comparison with the hand-made features.
- **Zero-shot baseline** (`zero-fake/`): inverts an image through Stable Diffusion using a BLIP caption, then compares the reconstruction with SSIM. It also generates adversarial captions with DistilBERT. It reached an AUC of 0.62.

<p>
  <img src="figures/mlp_roc_curve.png" width="48%" alt="ROC curve of the MLP trained on F2, AUC 0.82">
  <img src="figures/zero-shot_ROC.png" width="48%" alt="ROC curve of the zero-shot baseline, AUC 0.62">
</p>

## Layout

| Folder | Contents |
|---|---|
| `matlab/` | Feature generation (`CFA_FeatureGenerator`, `Bayer`, `InterpolationAlgorithms`, `AdaptiveGradient`), dataset splits, CNN training and plots |
| `python/` | MLP training, scoring and ROC curves, and converters from the MATLAB JSON output to CSV |
| `zero-fake/` | The zero-shot Stable Diffusion baseline |
| `figures/` | Plots of the feature distributions, training curves and ROC curves |
| `results/` | Logs from two MLP runs |

## Running it

The dataset, extracted features and trained models aren't in this repo because they're too large. To reproduce the results:

1. Download the ARIA dataset and put it in `ARIA_Dataset/` at the root of the repo, with one folder per generator (`REAL`, `DALLE`, `DreamStudio`, `Midjourney`, `StarryAI`).
2. Run the scripts from the root of the repo, so the relative paths to `ARIA_Dataset/` and `results/` resolve.
3. Generate features in MATLAB, for example `generateCFA4f("Midjourney\IT2I", "disaster")`. This writes JSON to `results/`; `python/json2csv.py` turns it into CSV.
4. Train and score the MLP with `python python/train.py` and `python python/calc_scores.py`.

To classify a single image, set `IMAGE_PATH` in `matlab/main.m` and run it.

Requirements: MATLAB with the Image Processing and Deep Learning toolboxes, and Python with PyTorch, scikit-learn, pandas and matplotlib. The zero-shot code also needs `diffusers`, `transformers`, `nltk` and a CUDA GPU.

## Credits

`matlab/progressbar.m` is by Steve Hoelzer.
