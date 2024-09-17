

i = ImageLoader("C:\Users\user\Desktop\test_dataset", "testing");
i = loadData(i, "real", "fake");


img = imread(i.data(2).path);
% imshow(img)

% Ensure that an 8-bit int can handel all of the calculations
% What should be done about partial boarder? (Crop image, avg error across
% sections, etc.)

% classifier1 = CFA_FeatureGenerator(InterpolationAlgorithms.Bilinear, Bayer.GRBG);
% % ret1 = interpolateImage(classifier1, img);
% ret = percentError(classifier1, img)
% 
% classifier2 = CFA_FeatureGenerator(InterpolationAlgorithms.Bicubic, Bayer.GRBG);
% % ret2 = interpolateImage(classifier2, img);
% ret = percentError(classifier2, img)
% 
% classifier3 = CFA_FeatureGenerator(InterpolationAlgorithms.SmoothHue, Bayer.GBRG);
% % ret3 = interpolateImage(classifier3, img);
% ret = percentError(classifier3, img)
% 
% classifier4 = CFA_FeatureGenerator(InterpolationAlgorithms.Gradient, Bayer.GBRG);
% % ret4 = interpolateImage(classifier4, img);
% ret = percentError(classifier4, img)

imshow(ret3)
