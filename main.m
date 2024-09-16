
classifier = CFA_FeatureGenerator(InterpolationAlgorithms.Linear, Bayer.BGGR);
i = ImageLoader("C:\Users\user\Desktop\test_dataset", "testing");
i = loadData(i, "real", "fake");



m = magic(8);
m(:, :, 2) = magic(8);
m(:, :, 3) = magic(8);
m

raw = imageToRaw(classifier, m)