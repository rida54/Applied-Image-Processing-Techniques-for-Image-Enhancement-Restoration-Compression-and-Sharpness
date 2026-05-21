function noise_filter_gui_fixed()
    
    close all;
    
    fig = figure('Name', 'Noise Filtering (MMSE & Adaptive Median)', ...
                 'Position', [50 50 1400 800], ...
                 'MenuBar', 'none', ...
                 'NumberTitle', 'off');
    
    % === DISPLAY AREA ===
    axOrig = axes('Parent', fig, 'Position', [0.03 0.58 0.30 0.38]);
    title(axOrig, 'Original Image');
    
    axNoisy = axes('Parent', fig, 'Position', [0.35 0.58 0.30 0.38]);
    title(axNoisy, 'Noisy Image');
    
    axFiltered = axes('Parent', fig, 'Position', [0.67 0.58 0.30 0.38]);
    title(axFiltered, 'Filtered Result');
    
    axHistOrig = axes('Parent', fig, 'Position', [0.03 0.32 0.30 0.22]);
    title(axHistOrig, 'Original Histogram');
    
    axHistNoisy = axes('Parent', fig, 'Position', [0.35 0.32 0.30 0.22]);
    title(axHistNoisy, 'Noisy Histogram');
    
    axHistFilt = axes('Parent', fig, 'Position', [0.67 0.32 0.30 0.22]);
    title(axHistFilt, 'Filtered Histogram');
    
    % === CONTROL PANEL ===
    panel = uipanel('Parent', fig, ...
                   'Title', 'Controls', ...
                   'Position', [0.02 0.02 0.96 0.28], ...
                   'BackgroundColor', [0.92 0.92 0.92]);
    
    data.original = [];
    data.noisy = [];
    data.filtered = [];
    data.axOrig = axOrig;
    data.axNoisy = axNoisy;
    data.axFiltered = axFiltered;
    data.axHistOrig = axHistOrig;
    data.axHistNoisy = axHistNoisy;
    data.axHistFilt = axHistFilt;
    set(fig, 'UserData', data);
    
    % === CONTROLS ===
    
    % --- ROW 1: LOAD & RESET (Left side) ---
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'LOAD IMAGE', ...
             'Position', [20 140 130 40], ...
             'FontSize', 11, 'FontWeight', 'bold', ...
             'BackgroundColor', [0.2 0.5 1], ...
             'ForegroundColor', 'white', ...
             'Callback', @loadImage);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Reset', ...
             'Position', [170 140 80 40], ...
             'Callback', @resetImage);
    
    % --- ROW 1: NOISE CONTROLS (Right side) ---
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'ADD NOISE:', ...
             'Position', [280 145 80 20], ...
             'FontWeight', 'bold');
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Var:', ...
             'Position', [370 145 35 20], ...
             'HorizontalAlignment', 'right');
    
    varEdit = uicontrol('Parent', panel, 'Style', 'edit', ...
                       'String', '400', ...
                       'Position', [410 140 50 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Gaussian', ...
             'Position', [470 135 90 40], ...
             'BackgroundColor', [1 0.7 0.3], ...
             'Callback', @(~,~) addGaussianNoise(varEdit));
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Salt & Pepper', ...
             'Position', [570 135 110 40], ...
             'BackgroundColor', [1 0.7 0.3], ...
             'Callback', @(~,~) addSaltPepper(varEdit));
    
    % --- ROW 2: MMSE FILTER (Full width, evenly spaced) ---
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', '1. MMSE FILTER:', ...
             'Position', [20 95 110 20], ...
             'FontWeight', 'bold', ...
             'ForegroundColor', [0.1 0.4 0.8]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Win:', ...
             'Position', [140 95 35 20], ...
             'HorizontalAlignment', 'right');
    
    mmseWinEdit = uicontrol('Parent', panel, 'Style', 'edit', ...
                           'String', '3', ...
                           'Position', [180 90 40 30]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Noise Var:', ...
             'Position', [230 95 60 20], ...
             'HorizontalAlignment', 'right');
    
    mmseVarEdit = uicontrol('Parent', panel, 'Style', 'edit', ...
                           'String', '400', ...
                           'Position', [295 90 50 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'APPLY MMSE', ...
             'Position', [360 85 130 40], ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [0.3 0.7 1], ...
             'ForegroundColor', 'white', ...
             'Callback', @(~,~) applyMMSE(mmseWinEdit, mmseVarEdit));
    
    % --- ROW 3: ADAPTIVE MEDIAN (Full width, evenly spaced) ---
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', '2. ADAPTIVE MEDIAN:', ...
             'Position', [20 45 130 20], ...
             'FontWeight', 'bold', ...
             'ForegroundColor', [0.8 0.2 0.2]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Max Win:', ...
             'Position', [160 45 60 20], ...
             'HorizontalAlignment', 'right');
    
    adaptMaxEdit = uicontrol('Parent', panel, 'Style', 'edit', ...
                            'String', '7', ...
                            'Position', [230 40 40 30]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'APPLY ADAPTIVE MEDIAN', ...
             'Position', [290 35 180 40], ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [1 0.3 0.3], ...
             'ForegroundColor', 'white', ...
             'Callback', @(~,~) applyAdaptiveMedian(adaptMaxEdit));
    
    % --- MSE DISPLAY (Right side, aligned) ---
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'MSE Noisy:', ...
             'Position', [720 145 70 20], ...
             'HorizontalAlignment', 'left');
    
    mseNoisyText = uicontrol('Parent', panel, 'Style', 'text', ...
                            'String', '-', ...
                            'Position', [800 145 70 20], ...
                            'ForegroundColor', [0.8 0 0]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'MSE Filtered:', ...
             'Position', [720 115 80 20], ...
             'HorizontalAlignment', 'left');
    
    mseFiltText = uicontrol('Parent', panel, 'Style', 'text', ...
                           'String', '-', ...
                           'Position', [810 115 70 20], ...
                           'ForegroundColor', [0 0.6 0]);
    
    setappdata(fig, 'mseNoisyText', mseNoisyText);
    setappdata(fig, 'mseFiltText', mseFiltText);

    % === CALLBACKS ===
    function loadImage(~, ~)
        [f, p] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', 'Image Files'});
        if f == 0, return; end
        
        try
            img = imread(fullfile(p, f));
            data = get(fig, 'UserData');
            
            if size(img, 3) == 3
                data.original = rgb2grayManual(img, [0.299 0.587 0.114]);
            else
                data.original = img;
            end
            
            data.noisy = data.original;
            data.filtered = data.original;
            set(fig, 'UserData', data);
            updateAll();
            
        catch ME
            msgbox(['Error: ' ME.message], 'Error', 'error');
        end
    end

    function resetImage(~, ~)
        data = get(fig, 'UserData');
        if ~isempty(data.original)
            data.noisy = data.original;
            data.filtered = data.original;
            set(fig, 'UserData', data);
            updateAll();
        end
    end

    function addGaussianNoise(varEdit)
        data = get(fig, 'UserData');
        if isempty(data.original)
            msgbox('Load image first!');
            return;
        end
        
        noiseVar = str2double(get(varEdit, 'String'));
        if isnan(noiseVar) || noiseVar < 0
            msgbox('Invalid variance!');
            return;
        end
        
        [rows, cols] = size(data.original);
        noise = generateGaussianNoise(rows, cols, 0, sqrt(noiseVar));
        
        imgDouble = double(data.original);
        noisyDouble = imgDouble + noise;
        noisyDouble = manualClip(noisyDouble, 0, 255);
        
        data.noisy = uint8(noisyDouble);
        data.filtered = data.noisy;
        set(fig, 'UserData', data);
        updateAll();
    end

    function addSaltPepper(varEdit)
        data = get(fig, 'UserData');
        if isempty(data.original)
            msgbox('Load image first!');
            return;
        end
        
        density = str2double(get(varEdit, 'String')) / 1000;
        if isnan(density) || density < 0 || density > 1
            density = 0.05;
        end
        
        [rows, cols] = size(data.original);
        noisy = double(data.original);
        
        for i = 1:rows
            for j = 1:cols
                randVal = manualRand();
                if randVal < density / 2
                    noisy(i,j) = 0;
                elseif randVal < density
                    noisy(i,j) = 255;
                end
            end
        end
        
        data.noisy = uint8(noisy);
        data.filtered = data.noisy;
        set(fig, 'UserData', data);
        updateAll();
    end

    function applyMMSE(winEdit, varEdit)
        data = get(fig, 'UserData');
        if isempty(data.noisy)
            msgbox('Add noise first!');
            return;
        end
        
        winSize = str2double(get(winEdit, 'String'));
        noiseVar = str2double(get(varEdit, 'String'));
        
        if isnan(winSize) || winSize < 3 || mod(winSize, 2) == 0
            msgbox('Window size must be odd and >= 3');
            return;
        end
        
        img = double(data.noisy);
        [rows, cols] = size(img);
        result = zeros(rows, cols);
        pad = floor(winSize / 2);
        
        for i = 1:rows
            for j = 1:cols
                window = extractWindow(img, i, j, pad, rows, cols);
                localMean = manualMean(window);
                localVar = manualVar(window, localMean);
                
                if localVar < 0.0001
                    localVar = noiseVar;
                end
                
                g = img(i, j);
                if localVar > noiseVar
                    result(i,j) = g - (noiseVar / localVar) * (g - localMean);
                else
                    result(i,j) = localMean;
                end
            end
        end
        
        result = manualClip(result, 0, 255);
        data.filtered = uint8(result);
        set(fig, 'UserData', data);
        updateAll();
    end

    function applyAdaptiveMedian(maxWinEdit)
        data = get(fig, 'UserData');
        if isempty(data.noisy)
            msgbox('Add noise first!');
            return;
        end
        
        maxWin = str2double(get(maxWinEdit, 'String'));
        if isnan(maxWin) || maxWin < 3 || mod(maxWin, 2) == 0
            msgbox('Max window must be odd and >= 3');
            return;
        end
        
        img = double(data.noisy);
        [rows, cols] = size(img);
        result = zeros(rows, cols);
        
        for i = 1:rows
            for j = 1:cols
                result(i,j) = adaptiveMedianPixel(img, i, j, 3, maxWin, rows, cols);
            end
        end
        
        data.filtered = uint8(result);
        set(fig, 'UserData', data);
        updateAll();
    end

    function val = adaptiveMedianPixel(img, row, col, winSize, maxWin, rows, cols)
        pad = floor(winSize / 2);
        window = extractWindow(img, row, col, pad, rows, cols);
        windowVec = window(:);
        sorted = manualSort(windowVec);
        n = length(sorted);
        
        zmin = sorted(1);
        zmax = sorted(n);
        zmed = sorted(floor((n+1)/2));
        zxy = img(row, col);
        
        a1 = zmed - zmin;
        a2 = zmed - zmax;
        
        if a1 > 0 && a2 < 0
            b1 = zxy - zmin;
            b2 = zxy - zmax;
            
            if b1 > 0 && b2 < 0
                val = zxy;
            else
                val = zmed;
            end
        else
            if winSize < maxWin
                val = adaptiveMedianPixel(img, row, col, winSize + 2, maxWin, rows, cols);
            else
                val = zmed;
            end
        end
    end

    function updateAll()
        data = get(fig, 'UserData');
        
        axes(data.axOrig);
        displayImage(data.original);
        title(data.axOrig, 'Original Image');
        
        axes(data.axNoisy);
        displayImage(data.noisy);
        title(data.axNoisy, 'Noisy Image');
        
        axes(data.axFiltered);
        displayImage(data.filtered);
        title(data.axFiltered, 'Filtered Result');
        
        h1 = computeHistogram(data.original);
        h2 = computeHistogram(data.noisy);
        h3 = computeHistogram(data.filtered);
        
        axes(data.axHistOrig);
        drawHistogram(h1);
        title(data.axHistOrig, 'Original Histogram');
        
        axes(data.axHistNoisy);
        drawHistogram(h2);
        title(data.axHistNoisy, 'Noisy Histogram');
        
        axes(data.axHistFilt);
        drawHistogram(h3);
        title(data.axHistFilt, 'Filtered Histogram');
        
        mseNoisyText = getappdata(fig, 'mseNoisyText');
        mseFiltText = getappdata(fig, 'mseFiltText');
        
        if ~isempty(data.original) && ~isempty(data.noisy)
            mseNoisy = computeMSE(double(data.original), double(data.noisy));
            set(mseNoisyText, 'String', sprintf('%.2f', mseNoisy));
        end
        
        if ~isempty(data.original) && ~isempty(data.filtered)
            mseFilt = computeMSE(double(data.original), double(data.filtered));
            set(mseFiltText, 'String', sprintf('%.2f', mseFilt));
        end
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

function noise = generateGaussianNoise(rows, cols, mu, sigma)
    noise = zeros(rows, cols);
    for i = 1:2:rows
        for j = 1:2:cols
            u1 = manualRand();
            u2 = manualRand();
            z1 = sigma * sqrt(-2 * log(u1 + 0.0001)) * cos(2 * pi * u2) + mu;
            z2 = sigma * sqrt(-2 * log(u1 + 0.0001)) * sin(2 * pi * u2) + mu;
            noise(i, j) = z1;
            if i+1 <= rows
                noise(i+1, j) = z2;
            end
        end
    end
end

function r = manualRand()
    persistent seed;
    if isempty(seed)
        seed = mod(floor(now * 100000), 2^31);
    end
    seed = mod(1103515245 * seed + 12345, 2^31);
    r = seed / 2^31;
end

function window = extractWindow(img, row, col, pad, rows, cols)
    rStart = max(1, row - pad);
    rEnd = min(rows, row + pad);
    cStart = max(1, col - pad);
    cEnd = min(cols, col + pad);
    window = img(rStart:rEnd, cStart:cEnd);
end

function m = manualMean(vec)
    sumVal = 0;
    n = length(vec);
    for i = 1:n
        sumVal = sumVal + vec(i);
    end
    m = sumVal / n;
end

function v = manualVar(vec, meanVal)
    sumSq = 0;
    n = length(vec);
    for i = 1:n
        diff = vec(i) - meanVal;
        sumSq = sumSq + diff * diff;
    end
    v = sumSq / n;
end

function sorted = manualSort(vec)
    sorted = vec;
    n = length(sorted);
    for i = 1:n-1
        for j = 1:n-i
            if sorted(j) > sorted(j+1)
                temp = sorted(j);
                sorted(j) = sorted(j+1);
                sorted(j+1) = temp;
            end
        end
    end
end

function clipped = manualClip(img, lo, hi)
    clipped = img;
    [r, c] = size(img);
    for i = 1:r
        for j = 1:c
            if clipped(i,j) < lo
                clipped(i,j) = lo;
            elseif clipped(i,j) > hi
                clipped(i,j) = hi;
            end
        end
    end
end

function mse = computeMSE(img1, img2)
    [r, c] = size(img1);
    diffSum = 0;
    for i = 1:r
        for j = 1:c
            diff = img1(i,j) - img2(i,j);
            diffSum = diffSum + diff * diff;
        end
    end
    mse = diffSum / (r * c);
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

function drawHistogram(counts)
    cla; hold on;
    maxC = findMax(counts);
    if maxC == 0, maxC = 1; end
    for i = 1:256
        if counts(i) > 0
            x = [i-1, i-1, i, i];
            height = (counts(i) / maxC) * 0.9;
            y = [0, height, height, 0];
            fill(x, y, [0.3 0.5 0.8], 'EdgeColor', 'none');
        end
    end
    xlim([0 255]); ylim([0 1]);
    set(gca, 'YTickLabel', []);
    xlabel('Intensity');
end

function m = findMax(vec)
    m = vec(1);
    for i = 2:length(vec)
        if vec(i) > m, m = vec(i); end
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