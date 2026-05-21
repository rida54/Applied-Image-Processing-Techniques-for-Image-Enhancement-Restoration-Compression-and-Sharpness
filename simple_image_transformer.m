function simple_image_transformer()
    % Clear any existing figures
    close all;
    
    % Create figure with fixed size
    fig = figure('Name', 'Image Transformer', ...
                 'Position', [100 100 1200 700], ...
                 'MenuBar', 'none', ...
                 'NumberTitle', 'off', ...
                 'Resize', 'off');
    
    % Create axes for images
    axOriginal = axes('Parent', fig, ...
                     'Position', [0.05 0.15 0.4 0.8]);
    title(axOriginal, 'Original Image');
    imshow(zeros(300,400,3)); axis off;
    
    axResult = axes('Parent', fig, ...
                   'Position', [0.55 0.15 0.4 0.8]);
    title(axResult, 'Transformed Image');
    imshow(zeros(300,400,3)); axis off;
    
    % Global variables stored in figure UserData
    data.original = [];
    data.current = [];
    data.axOrig = axOriginal;
    data.axRes = axResult;
    set(fig, 'UserData', data);
    
    % === CONTROL PANEL ===
    panel = uipanel('Parent', fig, ...
                   'Title', 'Controls', ...
                   'Position', [0.05 0.02 0.9 0.12], ...
                   'BackgroundColor', [0.9 0.9 0.9]);
    
    % Row 1: Load and Reset buttons
    uicontrol('Parent', panel, ...
             'Style', 'pushbutton', ...
             'String', 'LOAD IMAGE', ...
             'Position', [20 20 150 50], ...
             'FontSize', 12, ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [0.3 0.6 1], ...
             'ForegroundColor', 'white', ...
             'Callback', @loadImageCallback);
    
    uicontrol('Parent', panel, ...
             'Style', 'pushbutton', ...
             'String', 'Reset', ...
             'Position', [190 20 100 50], ...
             'FontSize', 11, ...
             'Callback', @resetCallback);
    
    % Translation controls
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Translate X:', ...
             'Position', [320 45 80 20], ...
             'HorizontalAlignment', 'right');
    txBox = uicontrol('Parent', panel, 'Style', 'edit', ...
                     'String', '50', ...
                     'Position', [410 45 60 25]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Y:', ...
             'Position', [480 45 30 20], ...
             'HorizontalAlignment', 'right');
    tyBox = uicontrol('Parent', panel, 'Style', 'edit', ...
                     'String', '30', ...
                     'Position', [520 45 60 25]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Translate', ...
             'Position', [600 40 100 35], ...
             'Callback', @(~,~) translateCallback(txBox, tyBox));
    
    % Scale controls
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Scale X:', ...
             'Position', [320 15 80 20], ...
             'HorizontalAlignment', 'right');
    sxBox = uicontrol('Parent', panel, 'Style', 'edit', ...
                     'String', '1.5', ...
                     'Position', [410 15 60 25]);
    
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Y:', ...
             'Position', [480 15 30 20], ...
             'HorizontalAlignment', 'right');
    syBox = uicontrol('Parent', panel, 'Style', 'edit', ...
                     'String', '1.5', ...
                     'Position', [520 15 60 25]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Scale', ...
             'Position', [600 10 100 35], ...
             'Callback', @(~,~) scaleCallback(sxBox, syBox));
    
    % Rotation controls
    uicontrol('Parent', panel, 'Style', 'text', ...
             'String', 'Rotate (deg):', ...
             'Position', [720 30 90 20], ...
             'HorizontalAlignment', 'right');
    rotBox = uicontrol('Parent', panel, 'Style', 'edit', ...
                      'String', '45', ...
                      'Position', [820 30 60 25]);
    
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'Rotate', ...
             'Position', [900 25 100 35], ...
             'Callback', @(~,~) rotateCallback(rotBox));
    
    % Combined button - applies all transformations at once to original
    uicontrol('Parent', panel, 'Style', 'pushbutton', ...
             'String', 'APPLY ALL', ...
             'Position', [1020 20 120 50], ...
             'FontWeight', 'bold', ...
             'BackgroundColor', [1 0.4 0.4], ...
             'ForegroundColor', 'white', ...
             'Callback', @(~,~) combinedCallback(txBox, tyBox, sxBox, syBox, rotBox));

    % --- CALLBACK FUNCTIONS ---
    
    function loadImageCallback(~, ~)
        [f, p] = uigetfile({'*.jpg;*.png;*.bmp;*.gif', 'Images (*.jpg,*.png,*.bmp,*.gif)'});
        if f == 0, return; end
        
        try
            img = imread(fullfile(p, f));
            data = get(fig, 'UserData');
            data.original = img;
            data.current = img;  % Start with original
            set(fig, 'UserData', data);
            
            axes(data.axOrig);
            imshow(img);
            title(data.axOrig, ['Original: ' f]);
            
            axes(data.axRes);
            imshow(img);
            title(data.axRes, 'Transformed Image');
        catch
            msgbox('Error loading image!', 'Error', 'error');
        end
    end

    function resetCallback(~, ~)
        data = get(fig, 'UserData');
        if ~isempty(data.original)
            data.current = data.original;
            set(fig, 'UserData', data);
            axes(data.axRes);
            imshow(data.current);
            title(data.axRes, 'Reset to Original');
        end
    end

    function translateCallback(txBox, tyBox)
        data = get(fig, 'UserData');
        if isempty(data.current)
            msgbox('Load an image first!', 'Error', 'error');
            return;
        end
        
        tx = str2double(get(txBox, 'String'));
        ty = str2double(get(tyBox, 'String'));
        
        if isnan(tx) || isnan(ty)
            msgbox('Invalid translation values!', 'Error', 'error');
            return;
        end
        
        % Apply to CURRENT image (chaining)
        result = manualTranslate(data.current, tx, ty);
        
        % UPDATE current image for next operation
        data.current = result;
        set(fig, 'UserData', data);
        
        % Display result
        axes(data.axRes);
        imshow(result);
        title(data.axRes, sprintf('Translated (%d,%d)', tx, ty));
    end

    function scaleCallback(sxBox, syBox)
        data = get(fig, 'UserData');
        if isempty(data.current)
            msgbox('Load an image first!', 'Error', 'error');
            return;
        end
        
        sx = str2double(get(sxBox, 'String'));
        sy = str2double(get(syBox, 'String'));
        
        if isnan(sx) || isnan(sy)
            msgbox('Invalid scale values!', 'Error', 'error');
            return;
        end
        
        [h, w, ~] = size(data.current);
        
        % Apply to CURRENT image (chaining)
        result = manualScale(data.current, sx, sy, w/2, h/2);
        
        % UPDATE current image
        data.current = result;
        set(fig, 'UserData', data);
        
        axes(data.axRes);
        imshow(result);
        title(data.axRes, sprintf('Scaled (%.2f,%.2f)', sx, sy));
    end

    function rotateCallback(rotBox)
        data = get(fig, 'UserData');
        if isempty(data.current)
            msgbox('Load an image first!', 'Error', 'error');
            return;
        end
        
        angle = str2double(get(rotBox, 'String'));
        
        if isnan(angle)
            msgbox('Invalid angle!', 'Error', 'error');
            return;
        end
        
        [h, w, ~] = size(data.current);
        
        % Apply to CURRENT image (chaining)
        result = manualRotate(data.current, angle, w/2, h/2);
        
        % UPDATE current image
        data.current = result;
        set(fig, 'UserData', data);
        
        axes(data.axRes);
        imshow(result);
        title(data.axRes, sprintf('Rotated %.1f°', angle));
    end

    function combinedCallback(txBox, tyBox, sxBox, syBox, rotBox)
        data = get(fig, 'UserData');
        if isempty(data.original)
            msgbox('Load an image first!', 'Error', 'error');
            return;
        end
        
        tx = str2double(get(txBox, 'String'));
        ty = str2double(get(tyBox, 'String'));
        sx = str2double(get(sxBox, 'String'));
        sy = str2double(get(syBox, 'String'));
        angle = str2double(get(rotBox, 'String'));
        
        [h, w, ~] = size(data.original);
        
        % Apply ALL
        result = manualTranslate(data.original, tx, ty);
        result = manualScale(result, sx, sy, w/2, h/2);
        result = manualRotate(result, angle, w/2, h/2);
        
        % Update current
        data.current = result;
        set(fig, 'UserData', data);
        
        axes(data.axRes);
        imshow(result);
        title(data.axRes, 'Combined Transformation');
    end
end

% === TRANSFORMATION FUNCTIONS (Unchanged) ===
function output = manualTranslate(img, tx, ty)
    [rows, cols, ch] = size(img);
    newRows = rows + abs(round(ty));
    newCols = cols + abs(round(tx));
    
    if isfloat(img)
        output = zeros(newRows, newCols, ch, class(img));
    else
        output = zeros(newRows, newCols, ch, 'uint8');
    end
    
    offsetX = max(0, round(tx)) + 1;
    offsetY = max(0, round(ty)) + 1;
    
    for y = 1:rows
        for x = 1:cols
            newX = x + offsetX - 1;
            newY = y + offsetY - 1;
            if newX <= newCols && newY <= newRows
                output(newY, newX, :) = img(y, x, :);
            end
        end
    end
end

function output = manualScale(img, sx, sy, cx, cy)
    [rows, cols, ch] = size(img);
    newRows = round(rows * abs(sy));
    newCols = round(cols * abs(sx));
    
    if isfloat(img)
        output = zeros(newRows, newCols, ch, class(img));
    else
        output = zeros(newRows, newCols, ch, 'uint8');
    end
    
    for y = 1:newRows
        for x = 1:newCols
            srcX = (x - 1 - cx) / sx + cx;
            srcY = (y - 1 - cy) / sy + cy;
            output(y, x, :) = bilinearInterpolate(img, srcX, srcY);
        end
    end
end

function output = manualRotate(img, angle, cx, cy)
    [rows, cols, ch] = size(img);
    theta = deg2rad(angle);
    cosT = cos(theta); sinT = sin(theta);
    
    corners = [1-cx, 1-cy; cols-cx, 1-cy; cols-cx, rows-cy; 1-cx, rows-cy];
    rotMatrix = [cosT, -sinT; sinT, cosT];
    rotCorners = (rotMatrix * corners')';
    
    minX = min(rotCorners(:,1)); maxX = max(rotCorners(:,1));
    minY = min(rotCorners(:,2)); maxY = max(rotCorners(:,2));
    
    newCols = round(maxX - minX);
    newRows = round(maxY - minY);
    newCx = newCols / 2; newCy = newRows / 2;
    
    if isfloat(img)
        output = zeros(newRows, newCols, ch, class(img));
    else
        output = zeros(newRows, newCols, ch, 'uint8');
    end
    
    invCos = cos(-theta); invSin = sin(-theta);
    
    for y = 1:newRows
        for x = 1:newCols
            dx = x - newCx; dy = y - newCy;
            srcX = dx * invCos - dy * invSin + cx;
            srcY = dx * invSin + dy * invCos + cy;
            output(y, x, :) = bilinearInterpolate(img, srcX, srcY);
        end
    end
end

function val = bilinearInterpolate(img, x, y)
    [rows, cols, ch] = size(img);
    x1 = floor(x); x2 = ceil(x); y1 = floor(y); y2 = ceil(y);
    
    if x1 < 1 || x2 > cols || y1 < 1 || y2 > rows
        val = zeros(1, 1, ch, class(img));
        return;
    end
    
    wx = x - x1; wy = y - y1;
    Q11 = double(img(y1, x1, :));
    Q21 = double(img(y1, x2, :));
    Q12 = double(img(y2, x1, :));
    Q22 = double(img(y2, x2, :));
    
    val = (1-wx)*(1-wy)*Q11 + wx*(1-wy)*Q21 + (1-wx)*wy*Q12 + wx*wy*Q22;
    if ~isfloat(img), val = uint8(round(val)); end
end

function rad = deg2rad(deg), rad = deg * pi / 180; end