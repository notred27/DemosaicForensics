


function mosim = AdaptiveGradient(srcImage)


% Convert to double
gt = im2double(srcImage);

% Create a mosaiced image
im = mosaicImage(gt);



 mosim = demosaicBaseline(im);
%
[imageWidth,imageHeight]=size(im);

%creating masks for the bayer pattern
bayer_red = repmat([1 0; 0 0], ceil(imageWidth/2),ceil(imageHeight/2));
bayer_blue = repmat([0 0; 0 1], ceil(imageWidth/2),ceil(imageHeight/2));
bayer_green = repmat([0 1; 1 0], ceil(imageWidth/2),ceil(imageHeight/2));

%truncating the extra pixels at the edges
if(mod(imageWidth,2))==1
   bayer_red(size(bayer_red,1),:)=[];
   bayer_blue(size(bayer_blue,1),:)=[];
   bayer_green(size(bayer_green,1),:)=[];
end
if(mod(imageHeight,2)==1)
   bayer_red(:,size(bayer_red,2))=[];
   bayer_blue(:,size(bayer_blue,2))=[];
   bayer_green(:,size(bayer_green,2))=[];
end
    
%extracting the red, green and blue components of the image using the mask
red_image = im.*bayer_red;
blue_image = im.*bayer_blue;
green_image = im.*bayer_green;

%deducing the green pixels at the missing points
green = green_image + imfilter(green_image, [0 1 0; 1 0 1; 0 1 0]);
for x = 3:2:(imageWidth-2)
    for y = 3:2:(imageHeight-2)
        horizontal_gradient = abs((red_image(x,y-2)+red_image(x,y+2))/2 - red_image(x,y));
        vertical_gradient = abs((red_image(x-2,y)+red_image(x+2,y))/2 - red_image(x,y));
        if(horizontal_gradient<vertical_gradient)
            mosim(x,y,2)=(green(x,y-1)+green(x,y+1))/2;
        elseif (horizontal_gradient>vertical_gradient)
             mosim(x,y,2)=(green(x-1,y)+green(x+1,y))/2;
        else
            mosim(x,y,2)=(green(x-1,y)+green(x+1,y)+green(x,y-1)+green(x,y+1))/4;
        end       
    end
end
for x = 4:2:(imageWidth-2)
    for y = 4:2:(imageHeight-2)
        horizontal_gradient = abs((blue_image(x,y-2)+blue_image(x,y+2))/2 - blue_image(x,y));
        vertical_gradient = abs((blue_image(x-2,y)+blue_image(x+2,y))/2 - blue_image(x,y));
        if(horizontal_gradient<vertical_gradient)
            mosim(x,y,2)=(green(x,y-1)+green(x,y+1))/2;
        elseif (horizontal_gradient>vertical_gradient)
             mosim(x,y,2)=(green(x-1,y)+green(x+1,y))/2;
        else
            mosim(x,y,2)=(green(x-1,y)+green(x+1,y)+green(x,y-1)+green(x,y+1))/4;
        end           
    end
end

%deducing the blue pixels at missing points
blue_1 = imfilter(blue_image, [1 0 1;0 0 0;1 0 1]/4);
blue_2 = imfilter(blue_image, [0 1 0;1 0 1;0 1 0]/2);
blue = blue_image+blue_1+blue_2;

%deducing the red pixels at missing points
red_1 = imfilter(red_image, [1 0 1;0 0 0;1 0 1]/4);
red_2 = imfilter(red_image, [0 1 0;1 0 1;0 1 0]/2);
red = red_image+red_1+red_2;

mosim(:,:,1) = red;
mosim(:,:,3) = blue;



function mosim = demosaicBaseline(im)
mosim = repmat(im, [1 1 3]); % Create an image by stacking the input
[imageHeight, imageWidth] = size(im);

% Red channel (odd rows and columns);
redValues = im(1:2:imageHeight, 1:2:imageWidth);
meanValue = mean(mean(redValues));
mosim(:,:,1) = meanValue;
mosim(1:2:imageHeight, 1:2:imageWidth,1) = im(1:2:imageHeight, 1:2:imageWidth);

% Blue channel (even rows and colums);
blueValues = im(2:2:imageHeight, 2:2:imageWidth);
meanValue = mean(mean(blueValues));
mosim(:,:,3) = meanValue;
mosim(2:2:imageHeight, 2:2:imageWidth,3) = im(2:2:imageHeight, 2:2:imageWidth);

% Green channel (remaining places)
% We will first create a mask for the green pixels (+1 green, -1 not green)
mask = ones(imageHeight, imageWidth);
mask(1:2:imageHeight, 1:2:imageWidth) = -1;
mask(2:2:imageHeight, 2:2:imageWidth) = -1;
greenValues = mosim(mask > 0);
meanValue = mean(greenValues);
% For the green pixels we copy the value
greenChannel = im;
greenChannel(mask < 0) = meanValue;
mosim(:,:,2) = greenChannel;


function mosim = mosaicImage(im)
% MOSAICIMAGE computes the mosaic of an image.
%   MOSIM = MOSAICIMAGE(IM) computes the response of the image under a
%   Bayer filter. Given an image IM = NxMx3, the output is a NxM image
%   where the R,G,B channels are sampled according to RGRG on the top left.
%
% This code is part of:
%
%   CMPSCI 670: Computer Vision
%   University of Massachusetts, Amherst
%   Instructor: Subhransu Maji
[imageHeight, imageWidth, numChanels] = size(im);
assert(numChanels == 3); % Check that it is a color image

% Green channel. This will be overwritten by the red and blue.
mosim = im(:,:,2);

% Red channel (odd rows and columns)
mosim(1:2:imageHeight, 1:2:imageWidth) = im(1:2:imageHeight, 1:2:imageWidth,1);

% Blue channel (even rows and colums)
mosim(2:2:imageHeight, 2:2:imageWidth) = im(2:2:imageHeight, 2:2:imageWidth,3);