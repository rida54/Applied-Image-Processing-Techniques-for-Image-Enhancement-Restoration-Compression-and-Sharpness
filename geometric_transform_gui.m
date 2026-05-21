function geometric_transform_gui()
    close all;
    fig = figure('Name', 'Geometric Transform (Affine) & Inverse', ...
        'Position', [50 50 1480 850], ...
        'MenuBar', 'none', ...
        'NumberTitle', 'off', ...
        'Color', [0.94 0.94 0.94]);

    % === AXES ===
    axOrig = axes('Parent', fig, 'Position', [0.03 0.52 0.42 0.45]);
    title(axOrig, 'Original Image', 'FontSize', 12);
    
    axTrans = axes('Parent', fig, 'Position', [0.55 0.52 0.42 0.45]);
    title(axTrans, 'Transformed Image', 'FontSize', 12);

    % === DATA ===
    data.original = [];
    data.transformed = [];
    data.axOrig = axOrig;
    data.axTrans = axTrans;
    data.srcPoints = [];
    data.dstPoints = [];
    data.tformMatrix = eye(3);

    % === CONTROL PANEL ===
    panel = uipanel('Parent', fig, ...
        'Title', 'Controls - Affine Geometric Transform', ...
        'Position', [0.02 0.03 0.96 0.45], ...
        'BackgroundColor', [0.92 0.92 0.92]);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'LOAD IMAGE', ...
        'Position', [30 240 160 45], 'FontSize', 11, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.2 0.5 1], 'ForegroundColor', 'white', ...
        'Callback', @loadImage);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'Select 3 Source Points', ...
        'Position', [210 240 190 45], 'FontWeight', 'bold', ...
        'Callback', @selectSourcePoints);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'Select 3 Destination Points', ...
        'Position', [420 240 190 45], 'FontWeight', 'bold', ...
        'Callback', @selectDestPoints);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'APPLY FORWARD', ...
        'Position', [30 170 200 45], 'BackgroundColor', [0.2 0.7 0.2], ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Callback', @applyForwardTransform);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'APPLY INVERSE', ...
        'Position', [250 170 200 45], 'BackgroundColor', [0.8 0.1 0.1], ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Callback', @applyInverseTransform);

    uicontrol('Parent', panel, 'Style', 'pushbutton', 'String', 'Reset', ...
        'Position', [480 170 100 45], 'Callback', @resetTransform);

    data.statusText = uicontrol('Parent', panel, 'Style', 'text', ...
        'String', 'Step 1: Load an image', ...
        'Position', [30 100 800 60], 'HorizontalAlignment', 'left', ...
        'FontSize', 11, 'FontWeight', 'bold');

    set(fig, 'UserData', data);
end

%% ====================== CALLBACKS ======================
function loadImage(~,~)
    fig = gcf; data = get(fig,'UserData');
    [f,p] = uigetfile({'*.jpg;*.png;*.bmp;*.tif','Image Files'});
    if f==0, return; end
    
    img = imread(fullfile(p,f));
    if size(img,3)==3
        data.original = rgb2grayManual(img);
    else
        data.original = img;
    end
    data.transformed = data.original;
    data.srcPoints = [];
    data.dstPoints = [];
    
    set(fig,'UserData',data);
    updateDisplays();
    set(data.statusText, 'String', 'Image loaded. Now click "Select 3 Source Points"');
end

function selectSourcePoints(~,~)
    fig = gcf; data = get(fig,'UserData');
    if isempty(data.original)
        msgbox('Please load an image first!', 'Warning'); return; 
    end
    set(data.statusText, 'String', 'Click exactly 3 points on the ORIGINAL image...');
    axes(data.axOrig);
    [x,y] = ginput(3);
    data.srcPoints = [x y];
    set(fig,'UserData',data);
    updateDisplays();
    set(data.statusText, 'String', 'Source points selected. Now select 3 Destination points.');
end

function selectDestPoints(~,~)
    fig = gcf; data = get(fig,'UserData');
    if size(data.srcPoints,1) ~= 3
        msgbox('Please select Source points first!', 'Warning'); return;
    end
    set(data.statusText, 'String', 'Click exactly 3 corresponding points (Destination)...');
    axes(data.axOrig);   % You can change this later to a blank axes if desired
    [x,y] = ginput(3);
    data.dstPoints = [x y];
    set(fig,'UserData',data);
    updateDisplays();
    set(data.statusText, 'String', 'Points ready! Click APPLY FORWARD or APPLY INVERSE');
end

function applyForwardTransform(~,~)
    fig = gcf; data = get(fig,'UserData');
    if size(data.srcPoints,1) ~= 3 || size(data.dstPoints,1) ~= 3
        msgbox('Select 3 Source and 3 Destination points first!', 'Error');
        return;
    end
    try
        data.tformMatrix = computeAffineMatrix(data.srcPoints, data.dstPoints);
        data.transformed = applyAffineForward(data.original, data.tformMatrix);
        set(fig,'UserData',data);
        updateDisplays();
        set(data.statusText, 'String', '✓ Forward Transform Applied Successfully');
    catch ME
        msgbox(['Error: ' ME.message], 'Error', 'error');
    end
end

function applyInverseTransform(~,~)
    fig = gcf; data = get(fig,'UserData');
    if size(data.srcPoints,1) ~= 3 || size(data.dstPoints,1) ~= 3
        msgbox('Select 3 Source and 3 Destination points first!', 'Error');
        return;
    end
    try
        fwd = computeAffineMatrix(data.srcPoints, data.dstPoints);
        invMat = manualInv3x3(fwd);
        data.transformed = applyAffineInverse(data.original, invMat);
        set(fig,'UserData',data);
        updateDisplays();
        set(data.statusText, 'String', '✓ Inverse Transform Applied Successfully');
    catch ME
        msgbox(['Error: ' ME.message], 'Error', 'error');
    end
end

function resetTransform(~,~)
    fig = gcf; data = get(fig,'UserData');
    if ~isempty(data.original)
        data.transformed = data.original;
        data.srcPoints = []; 
        data.dstPoints = [];
        set(fig,'UserData',data);
        updateDisplays();
        set(data.statusText, 'String', 'Reset done. Ready for new points.');
    end
end

function updateDisplays()
    fig = gcf; data = get(fig,'UserData');
    
    axes(data.axOrig); cla;
    displayImage(data.original);
    title('Original Image');
    hold on;
    if ~isempty(data.srcPoints)
        plot(data.srcPoints(:,1), data.srcPoints(:,2),'ro','MarkerSize',10,'LineWidth',2);
        text(data.srcPoints(:,1)+8, data.srcPoints(:,2)+8, {'1','2','3'},'Color','r','FontWeight','bold');
    end

    axes(data.axTrans); cla;
    displayImage(data.transformed);
    title('Transformed Image');
    hold on;
    if ~isempty(data.dstPoints)
        plot(data.dstPoints(:,1), data.dstPoints(:,2),'go','MarkerSize',10,'LineWidth',2);
        text(data.dstPoints(:,1)+8, data.dstPoints(:,2)+8, {'1','2','3'},'Color','g','FontWeight','bold');
    end
end

%% ====================== CORE FUNCTIONS (unchanged) ======================
function displayImage(img)
    if isempty(img), return; end
    if size(img,3) == 1
        [r,c] = size(img);
        rgb = zeros(r, c, 3);
        for i = 1:r
            for j = 1:c
                v = double(img(i,j)) / 255;
                rgb(i,j,:) = [v v v];
            end
        end
        image(rgb);
    else
        image(double(img)/255);
    end
    axis image off;
end

function gray = rgb2grayManual(rgb)
    [r,c,~] = size(rgb);
    gray = uint8(zeros(r,c));
    for i=1:r
        for j=1:c
            gray(i,j) = uint8(0.299*double(rgb(i,j,1)) + 0.587*double(rgb(i,j,2)) + 0.114*double(rgb(i,j,3)));
        end
    end
end

function T = computeAffineMatrix(src, dst)
    if size(src,1) ~= 3 || size(dst,1) ~= 3
        error('Must have exactly 3 points each.');
    end
    A = [src(1,1) src(1,2) 1  0 0 0;
         0 0 0 src(1,1) src(1,2) 1;
         src(2,1) src(2,2) 1  0 0 0;
         0 0 0 src(2,1) src(2,2) 1;
         src(3,1) src(3,2) 1  0 0 0;
         0 0 0 src(3,1) src(3,2) 1];
    b = [dst(1,1); dst(1,2); dst(2,1); dst(2,2); dst(3,1); dst(3,2)];
    params = A \ b;
    T = [params(1) params(2) params(3); params(4) params(5) params(6); 0 0 1];
end

function imgOut = applyAffineForward(img, T)
    [rows, cols] = size(img);
    imgOut = zeros(rows, cols, 'uint8');
    for i = 1:rows
        for j = 1:cols
            p = [j; i; 1];
            p2 = T * p;
            x2 = round(p2(1)); y2 = round(p2(2));
            if x2>=1 && x2<=cols && y2>=1 && y2<=rows
                imgOut(y2, x2) = img(i,j);
            end
        end
    end
end

function imgOut = applyAffineInverse(img, invT)
    [rows, cols] = size(img);
    imgOut = zeros(rows, cols, 'uint8');
    for i = 1:rows
        for j = 1:cols
            p = [j; i; 1];
            pSrc = invT * p;
            xSrc = round(pSrc(1));
            ySrc = round(pSrc(2));
            if xSrc>=1 && xSrc<=cols && ySrc>=1 && ySrc<=rows
                imgOut(i,j) = img(ySrc, xSrc);
            end
        end
    end
end

function Ainv = manualInv3x3(A)
    det = A(1,1)*(A(2,2)*A(3,3)-A(2,3)*A(3,2)) - A(1,2)*(A(2,1)*A(3,3)-A(2,3)*A(3,1)) + ...
          A(1,3)*(A(2,1)*A(3,2)-A(2,2)*A(3,1));
    if abs(det) < 1e-12
        Ainv = eye(3); return;
    end
    id = 1/det;
    Ainv = id * [A(2,2)*A(3,3)-A(2,3)*A(3,2), A(1,3)*A(3,2)-A(1,2)*A(3,3), A(1,2)*A(2,3)-A(1,3)*A(2,2);
                 A(2,3)*A(3,1)-A(2,1)*A(3,3), A(1,1)*A(3,3)-A(1,3)*A(3,1), A(1,3)*A(2,1)-A(1,1)*A(2,3);
                 A(2,1)*A(3,2)-A(2,2)*A(3,1), A(1,2)*A(3,1)-A(1,1)*A(3,2), A(1,1)*A(2,2)-A(1,2)*A(2,1)];
end