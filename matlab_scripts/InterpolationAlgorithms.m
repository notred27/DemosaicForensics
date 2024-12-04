classdef InterpolationAlgorithms
    %INTERPOLATIONALGORITHMS Summary of this class goes here
    %   Detailed explanation goes here
    
    enumeration
      Bilinear, Bicubic, SmoothHue, Gradient
    end

    properties(Constant)
        % Define the bilinear kernals
        bilinear_g = [[0,    0.25, 0]; 
                      [0.25, 1.0,  0.25]; 
                      [0,    0.25, 0];];

        bilinear_rb = [[0.25, 0.5, 0.25]; 
                       [0.5,  1,   0.5];
                       [0.25, 0.5, 0.25];];

        % Define the bicubic kernals
        bicubic_g = [[0,  0,  0,   1,  0,  0, 0];
                           [0,  0, -9,   0, -9,  0, 0];
                           [0, -9,  0,  81,  0, -9, 0];
                           [1,  0, 81, 256, 81,  0, 1];
                           [0, -9,  0,  81,  0, -9, 0];
                           [0,  0, -9,   0, -9,  0, 0];
                           [0,  0,  0,   1,  0,  0, 0];] * (1/256);
            
        bicubic_rb = [[1,   0,  -9, -16,  -9, 0,  1];
                         [0,   0,   0,   0,   0, 0,  0];
                         [-9,  0,  81, 144,  81, 0, -9];
                         [-16, 0, 144,   256, 144, 0, -16];
                         [-9,  0,  81, 144,  81, 0, -9];
                         [0,   0,   0,   0,   0, 0,  0];
                         [1,   0,  -9, -16,  -9, 0,  1];] * (1/256);
    end

    methods(Static)

        function img = bilinearInterpolation(img)
            %bilinearInterpolation Takes in a n * m * 3 8int "raw" image and
            %       converts it to a fullcolor image.

            img(:,:,1) = conv2(img(:,:,1), InterpolationAlgorithms.bilinear_rb,  "same");
            img(:,:,2) = conv2(img(:,:,2), InterpolationAlgorithms.bilinear_g,  "same");
            img(:,:,3) = conv2(img(:,:,3), InterpolationAlgorithms.bilinear_rb,  "same");

        end


        function img = bicubicInterpolation(img)
            %bicubicInterpolation Takes in a n * m * 3 8int "raw" image and
            %       converts it to a fullcolor image.

            img(:,:,1) = conv2(img(:,:,1), InterpolationAlgorithms.bicubic_rb,  "same");
            img(:,:,2) = conv2(img(:,:,2), InterpolationAlgorithms.bicubic_g,  "same");
            img(:,:,3) = conv2(img(:,:,3), InterpolationAlgorithms.bicubic_rb,  "same");
        end

        function img = smoothHueInterpolation(img, bayer)
            img = double(img);
            % First preform bilinear interpolation on the green channel
            img(:,:,2) = conv2(img(:,:,2), InterpolationAlgorithms.bilinear_g,  "same");
            
            % Divide the "raw" red and blue channels by the interpolated
            % green channel.
            img(:,:,1) = img(:,:,1) ./ img(:,:,2);
            img(:,:,1) = conv2(img(:,:,1), [1 1 1; 1 1 1; 1 1 1;],  "same");

            img(:,:,3) = img(:,:,3) ./ img(:,:,2);
            img(:,:,3) = conv2(img(:,:,3), [1 1 1; 1 1 1; 1 1 1;],  "same");

            switch bayer
                case Bayer.BGGR
                    red = [4 2; 2 1];
                    blue = [1 2; 2 4];
                    
                case Bayer.RGGB
                    red = [1 2; 2 4];
                    blue = [4 2; 2 1];

                case Bayer.GBRG
                    red = [2 4; 1 2];
                    blue = [2 1; 4 2];

                case Bayer.GRBG
                    red = [2 1; 4 2];
                    blue = [2 4; 1 2];
            end


            [w, h, ~] = size(img);
            rep = ceil(max(w, h) / 2);

            % Idea: set these matrices in properties when the mode/bayer
            % arrangement is set in the constructor
            redFactor = repmat(red, rep);
            blueFactor = repmat(blue, rep);

            % Find number of elements at each position.
            img(:,:,1) = img(:,:,2) ./ redFactor(1:w, 1:h) .* img(:,:,1);
            img(:,:,3) = img(:,:,2) ./ blueFactor(1:w, 1:h) .* img(:,:,3);

            img = uint8(img);
        end


        function img = gradientInterpolation(img, bayer)
            switch bayer
                case Bayer.BGGR
                    bayer = "bggr";
                case Bayer.RGGB
                    bayer = "rggb";
                case Bayer.GBRG
                    bayer = "gbrg";
                case Bayer.GRBG
                    bayer = "grbg";
            end
    

            img = img(:, :, 1) + img(:, :, 2) + img(:, :, 3);
            img = demosaic(img, bayer);
        end


        

    end
end

