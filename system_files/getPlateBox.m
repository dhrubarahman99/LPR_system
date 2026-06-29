function [bbox, dbg] = getPlateBox(originalImage, plateMask)
% getPlateBox
% Finds the best license plate bounding box from a binary mask.

    % load original image
    if ischar(originalImage) || isstring(originalImage)
        Iorig = imread(originalImage);
    else
        Iorig = originalImage;
    end

    if isempty(plateMask) || ~islogical(plateMask) || nnz(plateMask) == 0
        bbox = [];
        dbg = struct("reason","empty_mask");
        return;
    end

    % sizes
    [H0, W0, ~] = size(Iorig);
    [Hm, Wm] = size(plateMask);

    % clean mask
    bw = plateMask;

    % Remove tiny dust
    bw = bwareaopen(bw, max(50, round(0.00005 * Hm * Wm)));

    % Connect horizontal components
    bw = imclose(bw, strel('rectangle', [3, 25]));

    % Fill small holes
    bw = imfill(bw, 'holes');

    % cleanup final 
    bw = bwareaopen(bw, max(80, round(0.00008 * Hm * Wm)));

    if nnz(bw) == 0
        bbox = [];
        dbg = struct("reason","mask_cleaned_to_empty");
        return;
    end

    % connected components
    cc = bwconncomp(bw);
    stats = regionprops(cc, ...
        'Area','BoundingBox','Solidity','Extent','Eccentricity','Centroid');

    n = numel(stats);
    scores = -inf(n,1);

    % heuristics for Malaysian plates 
    for i = 1:n
        bb = stats(i).BoundingBox;
        w  = bb(3);
        h  = bb(4);
        if h <= 0 || w <= 0
            continue;
        end

        ar = w / h;                          % aspect ratio
        areaFrac = stats(i).Area / (Hm*Wm);  % relative size
        ext = stats(i).Extent;               % fill ratio inside bbox
        sol = stats(i).Solidity;             % solidity
        cx = stats(i).Centroid(1);
        cy = stats(i).Centroid(2);

        % reject non plates
        if ar < 1.2 || ar > 10
            continue;
        end
        if areaFrac < 0.00005 || areaFrac > 0.25
            continue;
        end

        % scoring
        arScore = exp(-((ar - 4.0).^2) / (2*(1.6^2)));

        % makes plates solid
        extScore = clamp01((ext - 0.20) / 0.60);
        solScore = clamp01((sol - 0.35) / 0.60);

        % focus on the lower section of image
        bottomScore = clamp01((cy / Hm - 0.35) / 0.65);

        % focus on centre of image
        centerDist = abs(cx - Wm/2) / (Wm/2);
        centerScore = 1 - clamp01(centerDist);

        % focus on size of mask
        sizeScore = exp(-((areaFrac - 0.004).^2) / (2*(0.01^2)));

        % Combine all weights
        scores(i) = ...
            2.2*arScore + ...
            1.4*extScore + ...
            1.4*solScore + ...
            1.2*bottomScore + ...
            0.8*centerScore + ...
            0.6*sizeScore;
    end

    [bestScore, bestIdx] = max(scores);

    if ~isfinite(bestScore)
        bbox = [];
        dbg = struct("reason","no_valid_component", "scores", scores);
        return;
    end

    bestBB = stats(bestIdx).BoundingBox; % mask coords

    % add padding for OCR
    padX = 0.08 * bestBB(3);
    padY = 0.20 * bestBB(4);

    x = bestBB(1) - padX;
    y = bestBB(2) - padY;
    w = bestBB(3) + 2*padX;
    h = bestBB(4) + 2*padY;

    % clamp mask
    x = max(1, x); y = max(1, y);
    w = min(Wm - x, w);
    h = min(Hm - y, h);

    bbMask = [x y w h];

    % ---------- scale bbox to ORIGINAL image coords if needed ----------
    sx = W0 / Wm;
    sy = H0 / Hm;

    bbOrig = [bbMask(1)*sx, bbMask(2)*sy, bbMask(3)*sx, bbMask(4)*sy];

    % place in original coords
    bbOrig(1) = max(1, bbOrig(1));
    bbOrig(2) = max(1, bbOrig(2));
    bbOrig(3) = min(W0 - bbOrig(1), bbOrig(3));
    bbOrig(4) = min(H0 - bbOrig(2), bbOrig(4));

    bbox = double(bbOrig);

    dbg = struct();
    dbg.bestIdx = bestIdx;
    dbg.bestScore = bestScore;
    dbg.scores = scores;
    dbg.bbMask = bbMask;
    dbg.bbOrig = bbox;
    dbg.maskSize = [Hm Wm];
    dbg.origSize = [H0 W0];
end

% helper function
function v = clamp01(v)
    v = max(0, min(1, v));
end
