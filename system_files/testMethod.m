% testMethodLikeFriend.m
% Visualise: Row 1 (Scene) | Row 2 (Recognition Details)
clear; close all; clc;

% ===========================
% 1. SETUP
% ===========================
imageFolder = "images"; 
if ~isfolder(imageFolder)
    error("Error: Folder '%s' not found.", imageFolder);
end

imageFiles = [
    dir(fullfile(imageFolder, "*.jpg"));
    dir(fullfile(imageFolder, "*.png"));
    dir(fullfile(imageFolder, "*.jpeg"))
];

fprintf("Found %d images. Processing...\n", numel(imageFiles));
fprintf("Press SPACEBAR to next image. Press CTRL+C to stop.\n\n");

% ===========================
% 2. MAIN LOOP
% ===========================
for i = 1:numel(imageFiles)
    % --- A. Load & Preprocess ---
    filename = imageFiles(i).name;
    imgPath = fullfile(imageFolder, filename);
    originalImg = imread(imgPath);
    
    maskImg = preprocessImage(originalImg);
    
    % --- B. Detection & Crop ---
    [bbox, ~] = getPlateBox(originalImg, maskImg);
    [plateCrop, boxedImg] = cropWithBox(originalImg, bbox);
    
    % --- C. Segmentation & Recognition ---
    charMask = []; 
    sortedStats = [];
    finalText = "N/A"; 
    finalState = "N/A"; 
    ocrConf = 0;

    if ~isempty(plateCrop)
        % 1. Segment
        [charMask, sortedStats] = segmentPlateCharacters(plateCrop);
        
        % 2. Recognize (Only if we have boxes)
        if ~isempty(sortedStats)
            [finalText, finalState, ocrConf] = recognizePlate(charMask, sortedStats);
            fprintf("[%d] %s -> %s (%s)\n", i, filename, finalText, finalState);
        else
             fprintf("[%d] %s -> No Characters Found\n", i, filename);
        end
    else
        fprintf("[%d] %s -> Plate Not Detected\n", i, filename);
    end

    % ===========================
    % 3. DASHBOARD VISUALIZATION
    % ===========================
    f = figure('Color','w', 'WindowState','maximized', 'Name', filename);
    
    % Use 2 Rows, 4 Columns
    t = tiledlayout(2, 4, 'Padding','compact', 'TileSpacing','compact');
    title(t, ["Analysis: " + filename], 'FontSize', 14, 'FontWeight', 'bold');

    % --- ROW 1: SCENE ANALYSIS ---
    
    % Tile 1: Original
    nexttile; imshow(originalImg); title("1. Original");

    % Tile 2: Scene Mask
    nexttile; imshow(maskImg); title("2. Scene Mask");

    % Tile 3: Detection Box
    nexttile; 
    if isempty(bbox), imshow(originalImg); else, imshow(boxedImg); end
    title("3. Plate Detection");

    % Tile 4: RGB Crop
    nexttile; 
    if isempty(plateCrop)
        axis off; text(0.5,0.5,"No Plate",'Color','r','Horiz','center');
    else
        imshow(plateCrop); 
    end
    title("4. Cropped Plate (RGB)");

    % --- ROW 2: OCR PROCESSING ---

    % Tile 5: Character Segmentation (Binarized) -> MOVED HERE
    nexttile;
    if isempty(charMask)
        axis off; text(0.5,0.5,"Seg Failed",'Color','r','Horiz','center');
    else
        imshow(charMask); 
    end
    title("5. Character Seg (Binary)", 'FontWeight', 'bold');

    % Tile 6: Split Characters (The Strip)
    nexttile;
    if isempty(sortedStats)
        axis off; text(0.5,0.5,"No Chars",'Color','r','Horiz','center');
    else
        % Generate the Visual Strip
        visualStrip = [];
        for k = 1:length(sortedStats)
            bb = sortedStats(k).BoundingBox;
            chip = imcrop(charMask, bb);
            chip = imresize(chip, [50 NaN]); % Fix height to 50px
            chip = ~chip; % Invert to Black-on-White
            
            % Add separator and append
            visualStrip = [visualStrip, zeros(50,1), chip];
        end
        imshow(visualStrip);
    end
    title("6. Split Characters");

    % Tile 7 & 8: Final Result (Span 2 columns)
    nexttile([1 2]); 
    axis off;
    
    if strcmp(finalText,"N/A") || strcmp(finalText,"UNREADABLE")
        msgColor = 'red'; 
        displayStr = "DETECTION FAILED";
    else
        msgColor = [0 0.6 0]; % Dark Green
        displayStr = {
            sprintf('\\bf\\fontsize{25}%s', finalText);
            ' ';
            sprintf('\\rm\\fontsize{14}State: %s', finalState);
            sprintf('\\rm\\fontsize{10}Conf: %.1f%%', ocrConf*100)
        };
    end
    
    text(0.5, 0.5, displayStr, ...
         'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'middle', ...
         'Interpreter', 'tex', ...
         'Color', 'k', ...
         'EdgeColor', msgColor, ...
         'LineWidth', 3, ...
         'BackgroundColor', [0.95 0.95 0.95], ...
         'Margin', 10);
     
    title("7. Final Output", 'FontWeight', 'bold');

    drawnow;
    pause;      % Wait for spacebar
    close(f);
end
fprintf("Done.\n");