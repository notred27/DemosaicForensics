path = "ARIA_Dataset\Midjourney\T2I\news\59c870c9-9d76-5e43-8d22-2fa32fe6d90d.jpg"
% files = dir(path);
% img = imread(path, "webp")
% imshow(img)

% img = imread(path);
% imshow(img);
% 
% fid = fopen(path);
% fileHeader = fread(fid, 4, 'uint8');
% fclose(fid);
% disp(fileHeader); % Inspect the file's magic numbers

% try
    img = imread(path);
    imshow(img);
% catch
%     error('Unsupported file format or file is corrupted.');
% end