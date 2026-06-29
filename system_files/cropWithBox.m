function [plateCrop, boxedImage] = cropWithBox(originalImage, bbox)
% cropWithBox
% Draws a red bbox on the original image and crops the bounded plate region.

    if ischar(originalImage) || isstring(originalImage)
        I = imread(originalImage);
    else
        I = originalImage;
    end

    if isempty(bbox) || numel(bbox) ~= 4 || any(~isfinite(bbox)) || any(bbox(3:4) <= 1)
        plateCrop = [];
        boxedImage = I;
        return;
    end

    bbox = double(bbox);

    % Clamp bbox
    [H, W, ~] = size(I);
    x = max(1, bbox(1));
    y = max(1, bbox(2));
    w = min(W - x, bbox(3));
    h = min(H - y, bbox(4));

    bbox = [x y w h];

    % Draw rectangle
    try
        boxedImage = insertShape(I, "Rectangle", bbox, "Color", "red", "LineWidth", 4);
    catch
        % Fallback
        boxedImage = I;
    end

    % Crop
    plateCrop = imcrop(I, bbox);

end
