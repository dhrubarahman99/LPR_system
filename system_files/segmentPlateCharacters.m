function [finalMask, sortedStats] = segmentPlateCharacters(plateCrop)

    if size(plateCrop,3) == 3
        g = rgb2gray(plateCrop);
    else
        g = plateCrop;
    end

    % normalize contrast
    g = imadjust(g, [0.02 0.98], []);

    % binarize images
    bwDark  = imbinarize(g,'adaptive','Sensitivity',0.4,'ForegroundPolarity','dark');
    bwBright= imbinarize(g,'adaptive','Sensitivity',0.4,'ForegroundPolarity','bright');

    
    % pick mask with fewer pixel count
    if nnz(bwBright) < nnz(bwDark)
        bw = bwBright;
    else
        bw = bwDark;
    end

    % clean borders
    bw = imclearborder(bw);

    % remove noise
    bw = bwareaopen(bw, 30);

    % remove bounding lines around plates
    cc0 = bwconncomp(bw);
    rp0 = regionprops(cc0, 'BoundingBox', 'Area');
    
    H = size(bw,1); W = size(bw,2);
    kill = false(cc0.NumObjects,1);
    
    for k = 1:cc0.NumObjects
        bb = rp0(k).BoundingBox;
        w = bb(3); h = bb(4);
    
        
        isThin = h < 0.18*H;                 
        isVeryWide = w > 0.60*W;            
    
        % plate frame rectangles
        isFrameLike = (w > 0.80*W) && (h > 0.50*H);
    
        if (isThin && isVeryWide) || isFrameLike
            kill(k) = true;
        end
    end

    bwClean = false(size(bw));
    bwClean(cat(1, cc0.PixelIdxList{~kill})) = true;
    bw = bwClean;

    
    bw = imopen(bw, strel('rectangle',[2 1]));

    % connect components
    cc = bwconncomp(bw);
    stats = regionprops(cc,'BoundingBox','Area','Centroid','Solidity');

    if isempty(stats)
        finalMask = bw;
        sortedStats = [];
        return;
    end

    % filter character using geometry
    H = size(bw,1); W = size(bw,2);
    keep = false(numel(stats),1);

    for i=1:numel(stats)
        bb = stats(i).BoundingBox;
        w = bb(3); h = bb(4);
        ar = w / max(h,1);

        areaOK = stats(i).Area > 50 && stats(i).Area < 0.15*(H*W);
        sizeOK = h > 0.30*H && h < 0.95*H && w > 0.02*W && w < 0.35*W;
        arOK   = ar > 0.15 && ar < 1.2; 
        solOK  = stats(i).Solidity > 0.15;

        keep(i) = areaOK && sizeOK && arOK && solOK;
    end

    stats = stats(keep);

    % sort left to right
    if isempty(stats)
        finalMask = bw;
        sortedStats = [];
        return;
    end

    centroids = cat(1, stats.Centroid);
    [~, idx] = sort(centroids(:,1));
    sortedStats = stats(idx);

    finalMask = bw;
end
