function [processedImage, grayImg, binaryImg, edges, morphImg] = preprocessImage(inputImage)

    if ischar(inputImage) || isstring(inputImage)
        img = imread(inputImage);
    else
        img = inputImage;
    end

    targetWidth = 1000;
    [~, w, ~] = size(img);
    scale = targetWidth / w;
    img = imresize(img, scale);

    if size(img, 3) == 3
        grayImg = rgb2gray(img);
    else
        grayImg = img;
    end

    % Binary
    thresholdValue = graythresh(grayImg);
    binaryImg = imbinarize(grayImg, thresholdValue);

    % Edges
    edges = edge(grayImg, 'Canny', [0.5 0.55], 1.5);

    % Morphology
    se_texture = strel('rectangle', [2, 50]);
    morphImg = imclose(edges, se_texture);

    % Final Mask
    maxHoleArea = 1000;
    bw0 = morphImg;
    bwFilled = imfill(bw0, 'holes');
    holes = bwFilled & ~bw0;
    holesSmall = holes & ~bwareaopen(holes, maxHoleArea);
    
    processedImage = bw0 | holesSmall;
    processedImage = bwareaopen(processedImage, 1000);

end