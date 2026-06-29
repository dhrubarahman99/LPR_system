% helper file to run entire project to generate content for GUI

function [imgOriginal, imgGray, imgEdges, imgMorph, imgMask, imgBoxed, imgCropped, imgBinarySeg, imgSplit, finalData] = runDetectionForGUI(filename)

    % original image
    rawOriginal = imread(filename);
    
    % get all 5 stages of preprocess
    [rawMask, rawGray, ~, rawEdges, rawMorph] = preprocessImage(rawOriginal);
    
    % get bbox
    [bbox, ~] = getPlateBox(rawOriginal, rawMask);
    
    % crop plate and draw bbox
    [rawCropped, rawBoxed] = cropWithBox(rawOriginal, bbox);
    
    
    rawBinarySeg = zeros(50,200);
    rawSplit = zeros(50,200);
    finalData.PlateNumber = "N/A";
    finalData.State = "Unknown";
    finalData.Conf = 0;
    
    % loop
    if ~isempty(rawCropped)
        [rawBinarySeg, sortedStats] = segmentPlateCharacters(rawCropped);
        
        if ~isempty(sortedStats)
            [pText, pState, pConf] = recognizePlate(rawBinarySeg, sortedStats);
            finalData.PlateNumber = pText;
            finalData.State = pState;
            finalData.Conf = pConf;
            
            % create split characters from plate
            strip = [];
            for k = 1:length(sortedStats)
                bb = sortedStats(k).BoundingBox;
                chip = imcrop(rawBinarySeg, bb);
                chip = imresize(chip, [50 NaN]); 
                sep = zeros(50, 2); 
                strip = [strip, sep, chip]; 
            end
            if ~isempty(strip)
                rawSplit = ~strip; 
            end
        end
    end
    
    % convert outputs to RGB for GUI
    imgOriginal  = toRGB(rawOriginal);
    imgGray      = toRGB(rawGray);
    imgEdges     = toRGB(rawEdges);
    imgMorph     = toRGB(rawMorph);
    imgMask      = toRGB(rawMask);
    imgBoxed     = toRGB(rawBoxed);
    imgCropped   = toRGB(rawCropped);
    imgBinarySeg = toRGB(rawBinarySeg);
    imgSplit     = toRGB(rawSplit);

end

% helper function for producing gui friendly images
function rgb = toRGB(img)
    if isempty(img)
        rgb = [];
        return;
    end
    
    
    if islogical(img)
        img = uint8(img) * 255;
    end
    
    
    if size(img, 3) == 1
        rgb = cat(3, img, img, img);
    else
        rgb = img;
    end
end