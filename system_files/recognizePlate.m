% Character-by-Character Recognition Method
function [plateText, stateName, conf] = recognizePlate(binaryMask, stats)

    % safety validation
    if isempty(binaryMask) || isempty(stats)
        plateText = "ERROR"; stateName = "Unknown"; conf = 0; return;
    end

    detectedChars = "";
    totalConf = 0;
    validCharCount = 0;
    
    % loop through all box
    for i = 1:length(stats)
        
        % get box coordinates
        bb = stats(i).BoundingBox; 
        
        % crop mask
        singleCharImg = imcrop(binaryMask, bb);
        
        % invert masking for ocr
        ocrChip = ~singleCharImg; 
        
        % add padding for ocr
        ocrChip = padarray(ocrChip, [5 5], 1); 
        
        % run ocr
        results = ocr(ocrChip, 'LayoutAnalysis', 'Character', ...
                      'CharacterSet', '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        
        % get results
        if ~isempty(results.Text)

            % validate against regexp
            thisChar = regexprep(results.Text, '[^A-Z0-9]', '');
            
            % if found
            if ~isempty(thisChar)
                detectedChars = detectedChars + thisChar(1);
                if ~isempty(results.CharacterConfidences)
                    totalConf = totalConf + results.CharacterConfidences(1);
                    validCharCount = validCharCount + 1;
                end
            end
        end
    end
    
    % final output
    plateText = detectedChars;
    
    if validCharCount > 0
        conf = totalConf / validCharCount;
    else
        plateText = "UNREADABLE";
        conf = 0;
    end

    % detect state
    stateName = "Unknown State"; 
    strPlate = char(plateText); 
    if ~isempty(strPlate)
        firstChar = strPlate(1);
        switch firstChar
            case {'W', 'V'}, stateName = "Kuala Lumpur";
            case 'J', stateName = "Johor";
            case 'B', stateName = "Selangor";
            case 'A', stateName = "Perak";
            case 'C', stateName = "Pahang";
            case 'D', stateName = "Kelantan";
            case 'M', stateName = "Malacca";
            case 'N', stateName = "Negeri Sembilan";
            case 'R', stateName = "Perlis";
            case 'T', stateName = "Terengganu";
            case 'K', stateName = "Kedah";
            case {'Q', 'S'}, stateName = "East Malaysia";
            case 'H', stateName = "Taxi";
            case 'Z', stateName = "Military";
            otherwise, stateName = "Special";
        end
    end
end