classdef CFA_FeatureGenerator
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        selectedAlgorithm
        bayerArrangement
    end
  
    
    methods
        function obj = CFA_FeatureGenerator(selectedAlgo, selectedBayer)
            %CFA_FeatureGenerator Construct an instance of this class
            %   Detailed explanation goes here
            obj.selectedAlgorithm = selectedAlgo;
            obj.bayerArrangement = selectedBayer;
        end
        


        function image = imageToRaw(obj, image)
            %imageToRaw Convert a n * m * 3 (RGB) image to am approximate
            %  raw image based on a Bayer array configuration.
            %  Returns a n * m * 3 matrix.

            switch obj.bayerArrangement
                case Bayer.GRBG
                    % Red Filter
                    image(2:2:end, :, 1)=0;
                    image(:, 1:2:end, 1)=0;

                    % Green Filter
                    image(2:2:end, 1:2:end, 2)=0;
                    image(1:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(1:2:end, :, 3)=0;
                    image(:, 2:2:end, 3)=0;


                case Bayer.GBRG
                    % Red Filter
                    image(1:2:end, :, 1)=0;
                    image(:, 2:2:end, 1)=0;

                    % Green Filter
                    image(2:2:end, 1:2:end, 2)=0;
                    image(1:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(2:2:end, :, 3)=0;
                    image(:, 1:2:end, 3)=0;


                case Bayer.BGGR
                    % Red Filter
                    image(1:2:end, :, 1)=0;
                    image(:, 1:2:end, 1)=0;

                    % Green Filter
                    image(1:2:end, 1:2:end, 2)=0;
                    image(2:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(2:2:end, :, 3)=0;
                    image(:, 2:2:end, 3)=0;


                case Bayer.RGGB
                    % Red Filter
                    image(2:2:end, :, 1)=0;
                    image(:, 2:2:end, 1)=0;

                    % Green Filter
                    image(1:2:end, 1:2:end, 2)=0;
                    image(2:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(1:2:end, :, 3)=0;
                    image(:, 1:2:end, 3)=0;

                otherwise
                    error("Invalid Bayer array configuration. Please ensure an arrangement (from Bayer.m) is specified in your CFA_FeatureGenerator.");

            end
        end





        function  percentDiff = bilinear(img, src)
            % bilinear3D: Return a double that represents the sum of RGB percent differences using bilinear interpolation
            %   img: The "raw" approximation image of the image src
            %   src: The original full color image to use in the percent difference
            %           compairison
            
            [w, h, ~] = size(img);
            new = zeros(w,h,3);
            
            % Define the green kernel (gf), and red and blue kernel (rbf) for this
            % convolution
            greenFilter = [[0,    0.25, 0]; 
                           [0.25, 1.0,  0.25]; 
                           [0,    0.25, 0];];

            redBlueFilter = [[0.25, 0.5, 0.25]; 
                              [0.5,  1,   0.5];
                              [0.25, 0.5, 0.25];];
            
            % Perform the convolution
            for x = 2:w - 1
                for y = 2:h - 1
                    gsum = 0.0;
                    rsum = 0.0;
                    bsum = 0.0;
            
                    for u = 1:3
                        for v = 1:3
                            rsum = rsum + redBlueFilter(u,v) * double(img(x - u + 2, y - v + 2,1));
                            gsum = gsum + greenFilter(u,v) * double(img(x - u + 2, y - v + 2,2));
                            bsum = bsum + redBlueFilter(u,v) * double(img(x - u + 2, y - v + 2,3));
            
                        end
                    end
                    new(x,y,1) = rsum ;
                    new(x,y,2) = gsum ;
                    new(x,y,3) = bsum;
                end
            end
            
            % Calculate the percent difference between the reinterpolated image and the
            % original image, and return the result
            diff = uint8(src(2:w-1, 2:h-1, :)) - uint8(new(2:w-1, 2:h-1, :));
            res = diff(:,:,1) + diff(:,:,2) + diff(:,:,2);
            percentDiff = double(sum(res, "all")) / ((w-2) * (h-2));
         end



    end
end

