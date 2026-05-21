function histogram_gs_shrink_stretch()
    
    close all;
    
    fig = figure('Name', 'Histogram Transformations', ...
                 'Position', [100 100 1200 750], ...
                 'MenuBar', 'none', 'NumberTitle', 'off');
    
    % === IMAGES ===
    % Original Image
    axOrig = axes('Parent', fig, 'Position', [0.03 0.55 0.45 0.40]);
    title(axOrig, 'Original Image');
    
    % Result Image  
    axResult = axes('Parent', fig, 'Position', [0.52 0.55 0.45 0.40]);
    title(axResult, 'Result Image');
    
    % === HISTOGRAMS ===
    % Original Histogram
    axHistOrig = axes('Parent', fig, 'Position', [0.03 0.22 0.45 0.20]);
    title(axHistOrig, 'Original Histogram');
    
    % Result Histogram
    axHistResult = axes('Parent', fig, 'Position', [0.52 0.22 0.45 0.20]);
    title(axHistResult, 'Result Histogram');
    
    % === CONTROLS ===
    panel = uipanel('Parent', fig, ...
                   'Title', 'Transformation Controls', ...
                   'Position', [0.02 0.02 0.96 0.18], ...
                   'BackgroundColor', [0.9 0.9 0.9]);
    
    % Data storage
    data.original = [];
    data.current = [];
    data.isColor = false;
    data.axOrig = axOrig;
    data.axResult = axResult;
    data.axHistOrig = axHistOrig;
    data.axHistResult = axHistResult;
    set(fig, 'UserData', data);
    
    % === CONTROLS (adjusted for smaller panel) ===
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'LOAD IMAGE', ...
             'Position', [20 70 140 40], ...
             'FontSize', 12, 'FontWeight', 'bold', ...
             'BackgroundColor', [0.2 0.6 1], ...
             'ForegroundColor', 'white', ...
             'Callback', @loadImage);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Reset to Original', ...
             'Position', [180 70 110 40], ...
             'Callback', @resetImage);
    
    % Linear Grayscale
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', '1. LINEAR GRAYSCALE', ...
             'Position', [310 70 160 40], ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [0.3 0.9 1], ...
             'Callback', @linearGray);
    
    % Piece-wise
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', '2. PIECE-WISE wR,wG,wB:', ...
             'Position', [490 75 140 20], ...
             'FontWeight', 'bold');
    
    pwEdit = uicontrol('Parent', panel, 'Style', 'edit', ...
                      'String', '0.33,0.33,0.34', ...
                      'Position', [640 70 100 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Apply', ...
             'Position', [750 70 90 40], ...
             'BackgroundColor', [0.4 0.8 1], ...
             'Callback', @(~,~) piecewiseGray(pwEdit));
    
    % Stretch/Shrink
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', '3. Range:', ...
             'Position', [20 30 60 20], ...
             'FontWeight', 'bold');
    
    nMin = uicontrol('Parent', panel, 'Style', 'edit', ...
                    'String', '0', 'Position', [90 25 50 30]);
    
    nMax = uicontrol('Parent', panel, 'Style', 'edit', ...
                    'String', '255', 'Position', [150 25 50 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'STRETCH', ...
             'Position', [220 20 90 35], ...
             'BackgroundColor', [0.4 1 0.4], ...
             'Callback', @(~,~) stretch(nMin, nMax));
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'SHRINK', ...
             'Position', [320 20 90 35], ...
             'BackgroundColor', [1 0.6 0.4], ...
             'Callback', @(~,~) shrink(nMin, nMax));
    
    % Specification
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', '4. Target:', ...
             'Position', [430 30 50 20], ...
             'FontWeight', 'bold');
    
    tPop = uicontrol('Parent', panel, 'Style', 'popupmenu', ...
                    'String', {'Uniform','Gaussian','Exponential'}, ...
                    'Position', [490 25 120 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'SPECIFY', ...
             'Position', [630 20 100 35], ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [1 0.4 0.4], ...
             'ForegroundColor', 'white', ...
             'Callback', @(~,~) specify(tPop));

    % === CALLBACKS ===
    function loadImage(~, ~)
        [f, p] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', 'Image Files'});
        if f == 0, return; end
        
        try
            img = imread(fullfile(p, f));
            data = get(fig, 'UserData');
            data.original = img;
            data.current = img;
            data.isColor = (size(img, 3) == 3);
            set(fig, 'UserData', data);
            updateAll();
        catch ME
            msgbox(['Error: ' ME.message], 'Error', 'error');
        end
    end

    function resetImage(~, ~)
        data = get(fig, 'UserData');
        if ~isempty(data.original)
            data.current = data.original;
            set(fig, 'UserData', data);
            updateAll();
        end
    end

    function linearGray(~, ~)
        data = get(fig, 'UserData');
        if isempty(data.current), msgbox('Load image first!'); return; end
        if size(data.current, 3) ~= 3
            msgbox('Image is already grayscale!');
            return;
        end
        
        data.current = rgb2grayManual(data.current, [0.299 0.587 0.114]);
        set(fig, 'UserData', data);
        updateAll();
        msgbox('Applied: 0.299R + 0.587G + 0.114B', 'Linear Grayscale');
    end

    function piecewiseGray(pwEdit)
        data = get(fig, 'UserData');
        if isempty(data.current), msgbox('Load image first!'); return; end
        if size(data.current, 3) ~= 3
            msgbox('Image is already grayscale!');
            return;
        end
        
        w = str2num(get(pwEdit, 'String')); %#ok<ST2NM>
        if length(w) ~= 3, msgbox('Enter 3 weights!'); return; end
        
        w = w / sum(w);
        data.current = rgb2grayManual(data.current, w);
        set(fig, 'UserData', data);
        updateAll();
        msgbox(sprintf('Applied: %.3fR + %.3fG + %.3fB', w(1), w(2), w(3)), 'Piece-wise');
    end

    function stretch(nMin, nMax)
        data = get(fig, 'UserData');
        if isempty(data.current), msgbox('Load image first!'); return; end
        
        newMin = str2double(get(nMin, 'String'));
        newMax = str2double(get(nMax, 'String'));
        
        if size(data.current, 3) == 3
            result = double(data.current);
            for ch = 1:3
                img = result(:,:,ch);
                oldMin = findMin(img(:));
                oldMax = findMax(img(:));
                
                if oldMax > oldMin
                    [r, c] = size(img);
                    for i = 1:r
                        for j = 1:c
                            val = (img(i,j) - oldMin) * ((newMax-newMin)/(oldMax-oldMin)) + newMin;
                            if val < 0, val = 0; elseif val > 255, val = 255; end
                            img(i,j) = val;
                        end
                    end
                end
                result(:,:,ch) = img;
            end
            data.current = uint8(result);
        else
            img = double(data.current);
            oldMin = findMin(img(:));
            oldMax = findMax(img(:));
            
            if oldMax == oldMin, msgbox('No contrast!'); return; end
            
            [r, c] = size(img);
            for i = 1:r
                for j = 1:c
                    val = (img(i,j) - oldMin) * ((newMax-newMin)/(oldMax-oldMin)) + newMin;
                    if val < 0, val = 0; elseif val > 255, val = 255; end
                    img(i,j) = val;
                end
            end
            data.current = uint8(img);
        end
        
        set(fig, 'UserData', data);
        updateAll();
    end

    function shrink(nMin, nMax)
        data = get(fig, 'UserData');
        if isempty(data.current), msgbox('Load image first!'); return; end
        
        newMin = str2double(get(nMin, 'String'));
        newMax = str2double(get(nMax, 'String'));
        
        if size(data.current, 3) == 3
            result = double(data.current);
            for ch = 1:3
                img = result(:,:,ch);
                [r, c] = size(img);
                for i = 1:r
                    for j = 1:c
                        val = img(i,j) * ((newMax-newMin)/255) + newMin;
                        if val < 0, val = 0; elseif val > 255, val = 255; end
                        img(i,j) = val;
                    end
                end
                result(:,:,ch) = img;
            end
            data.current = uint8(result);
        else
            img = double(data.current);
            [r, c] = size(img);
            for i = 1:r
                for j = 1:c
                    val = img(i,j) * ((newMax-newMin)/255) + newMin;
                    if val < 0, val = 0; elseif val > 255, val = 255; end
                    img(i,j) = val;
                end
            end
            data.current = uint8(img);
        end
        
        set(fig, 'UserData', data);
        updateAll();
    end

    function specify(tPop)
        data = get(fig, 'UserData');
        if isempty(data.current), msgbox('Load image first!'); return; end
        
        if size(data.current, 3) == 3
            msgbox('Converting to grayscale first...');
            workImg = rgb2grayManual(data.current, [0.299 0.587 0.114]);
        else
            workImg = data.current;
        end
        
        type = get(tPop, 'Value');
        h = computeHistogram(workImg);
        cdf = computeCDF(h, numel(workImg));
        target = targetPDF(type);
        targetCDF = computeCDF(target, 1);
        
        map = zeros(1, 256);
        for i = 1:256
            map(i) = findClosest(cdf(i), targetCDF);
        end
        
        [r, c] = size(workImg);
        result = zeros(r, c, 'uint8');
        for i = 1:r
            for j = 1:c
                result(i,j) = map(double(workImg(i,j)) + 1);
            end
        end
        
        data.current = result;
        set(fig, 'UserData', data);
        updateAll();
    end

    function updateAll()
        data = get(fig, 'UserData');
        
        axes(data.axOrig);
        displayImage(data.original);
        title(data.axOrig, 'Original');
        
        axes(data.axResult);
        displayImage(data.current);
        if size(data.current, 3) == 3
            title(data.axResult, 'Current (Color)');
        else
            title(data.axResult, 'Current (Grayscale)');
        end
        
        % Histograms (convert to gray for display if color)
        if size(data.original, 3) == 3
            h1 = computeHistogram(rgb2grayManual(data.original, [0.299 0.587 0.114]));
        else
            h1 = computeHistogram(data.original);
        end
        
        if size(data.current, 3) == 3
            h2 = computeHistogram(rgb2grayManual(data.current, [0.299 0.587 0.114]));
        else
            h2 = computeHistogram(data.current);
        end
        
        axes(data.axHistOrig);
        drawHistogram(h1);
        title(data.axHistOrig, 'Original Histogram');
        
        axes(data.axHistResult);
        drawHistogram(h2);
        title(data.axHistResult, 'Current Histogram');
    end
end

% === MANUAL FUNCTIONS ===
function gray = rgb2grayManual(rgb, weights)
    [rows, cols, ~] = size(rgb);
    gray = zeros(rows, cols, 'uint8');
    sumW = weights(1) + weights(2) + weights(3);
    wR = weights(1)/sumW; wG = weights(2)/sumW; wB = weights(3)/sumW;
    
    for i = 1:rows
        for j = 1:cols
            val = wR*double(rgb(i,j,1)) + wG*double(rgb(i,j,2)) + wB*double(rgb(i,j,3));
            gray(i,j) = uint8(val);
        end
    end
end

function h = computeHistogram(img)
    h = zeros(1, 256);
    [rows, cols] = size(img);
    for i = 1:rows
        for j = 1:cols
            idx = double(img(i,j)) + 1;
            if idx >= 1 && idx <= 256
                h(idx) = h(idx) + 1;
            end
        end
    end
end

function cdf = computeCDF(hist, total)
    n = length(hist);
    cdf = zeros(1, n);
    s = 0;
    for i = 1:n
        s = s + hist(i);
        cdf(i) = s / total;
    end
end

function m = findMin(vec)
    m = vec(1);
    for i = 2:length(vec)
        if vec(i) < m, m = vec(i); end
    end
end

function m = findMax(vec)
    m = vec(1);
    for i = 2:length(vec)
        if vec(i) > m, m = vec(i); end
    end
end

function idx = findClosest(val, vec)
    bestIdx = 0;
    bestDiff = abs(vec(1) - val);
    for i = 2:length(vec)
        diff = abs(vec(i) - val);
        if diff < bestDiff
            bestDiff = diff;
            bestIdx = i - 1;
        end
    end
    idx = bestIdx;
end

function pdf = targetPDF(type)
    pdf = zeros(1, 256);
    switch type
        case 1
            for i = 1:256, pdf(i) = 1/256; end
        case 2
            sumVal = 0;
            for i = 1:256
                x = i - 1;
                pdf(i) = exp(-0.5 * ((x-128)/50)^2);
                sumVal = sumVal + pdf(i);
            end
            for i = 1:256, pdf(i) = pdf(i) / sumVal; end
        case 3
            lambda = 1/50; sumVal = 0;
            for i = 1:256
                x = i - 1;
                pdf(i) = lambda * exp(-lambda * x);
                sumVal = sumVal + pdf(i);
            end
            for i = 1:256, pdf(i) = pdf(i) / sumVal; end
    end
end

function displayImage(img)
    [r, c, ch] = size(img);
    if ch == 1
        rgb = zeros(r, c, 3);
        for i = 1:r
            for j = 1:c
                v = double(img(i,j))/255;
                rgb(i,j,1) = v; rgb(i,j,2) = v; rgb(i,j,3) = v;
            end
        end
        image(rgb);
    else
        image(double(img)/255);
    end
    axis image off;
end

function drawHistogram(counts)
    cla; hold on;
    maxC = findMax(counts);
    if maxC == 0, maxC = 1; end
    for i = 1:256
        if counts(i) > 0
            x = [i-1, i-1, i, i];
            h = (counts(i) / maxC) * 0.9;
            y = [0, h, h, 0];
            fill(x, y, [0.3 0.5 0.8], 'EdgeColor', 'none');
        end
    end
    xlim([0 255]); ylim([0 1]);
    set(gca, 'YTickLabel', []);
    xlabel('Intensity (0-255)');
end