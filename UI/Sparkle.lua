-- Salve/UI/Sparkle.lua
local _, ns = ...

-- The gold border and sparkles for crowd control you can dispel. Live cells
-- and previews both build their art here.
--
-- Live art sits on Blizzard's aura button, which Salve can't touch once it's
-- built, so everything is a looping animation the game runs by itself. Nothing
-- here may use OnUpdate or read whether the button is showing.
local Sparkle = {}
ns.Sparkle = Sparkle

local STAR = "Interface\\AddOns\\Salve\\Textures\\Sparkle.tga"
local LOOP = 0.9
local CORNERS = { "TOPLEFT", "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMLEFT" }

-- Small twinkles: across and down the cell, size, loop length and when in the
-- loop it lights. The uneven loops stop the pattern visibly repeating.
local GLITTER = {
    { 0.50, 0.03, 0.72, 0.90, 0.00 }, { 0.98, 0.45, 0.76, 1.00, 0.35 },
    { 0.30, 0.98, 0.72, 0.95, 0.20 }, { 0.02, 0.58, 0.76, 1.05, 0.50 },
    { 0.72, 0.27, 0.66, 1.10, 0.10 }, { 0.26, 0.34, 0.62, 1.15, 0.55 },
    { 0.64, 0.74, 0.68, 0.98, 0.42 }, { 0.74, 0.99, 0.70, 1.12, 0.05 },
    { 0.20, 0.02, 0.68, 1.08, 0.30 }, { 0.42, 0.56, 0.60, 1.20, 0.65 },
    { 0.86, 0.60, 0.60, 1.18, 0.25 }, { 0.14, 0.78, 0.62, 1.02, 0.15 },
}

local function animate(group, kind, order, duration, delay, from, to)
    local anim = group:CreateAnimation(kind)
    anim:SetOrder(order)
    anim:SetDuration(duration)
    if delay > 0 then anim:SetStartDelay(delay) end
    if kind == "Alpha" then
        anim:SetFromAlpha(from)
        anim:SetToAlpha(to)
    else
        anim:SetScaleFrom(from, from)
        anim:SetScaleTo(to, to)
    end
    return anim
end

local function star(frame, size, r, g, b)
    local texture = frame:CreateTexture(nil, "OVERLAY", nil, 2)
    texture:SetTexture(STAR)
    texture:SetBlendMode("ADD")
    texture:SetVertexColor(r, g, b)
    texture:SetSize(size, size)
    -- Hidden until its turn: a delayed animation shows the resting alpha.
    texture:SetAlpha(0)
    return texture
end

-- One twinkle: spring open, then fade while closing. `period` makes it loop.
local function twinkle(texture, delay, period)
    local group = texture:CreateAnimationGroup()
    animate(group, "Alpha", 1, 0.14, delay, 0, 1)
    animate(group, "Scale", 1, 0.14, delay, 0.2, 1)
    local fade = animate(group, "Alpha", 2, 0.34, 0, 1, 0)
    animate(group, "Scale", 2, 0.34, 0, 1, 0.35)
    if period then
        group:SetLooping("REPEAT")
        fade:SetEndDelay(math.max(0, period - delay - 0.48))
    end
    return group
end

local function border(frame)
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local edge = frame:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(1, 0.79, 0.15, 1)
        if side == "TOP" or side == "BOTTOM" then
            edge:SetPoint(side .. "LEFT", frame, side .. "LEFT")
            edge:SetPoint(side .. "RIGHT", frame, side .. "RIGHT")
            edge:SetHeight(2)
        else
            edge:SetPoint("TOP" .. side, frame, "TOP" .. side)
            edge:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side)
            edge:SetWidth(2)
        end
    end
end

-- Returns the art for Layout, plus the animations to start each time the
-- effect appears. Sizes follow the cell's shorter side.
function Sparkle.Create(frame, width, height, sparkles)
    border(frame)
    local art = { frame = frame, stars = {}, groups = {} }
    if not sparkles then return art end

    local function add(texture, info, delay, period)
        info.texture = texture
        art.stars[#art.stars + 1] = info
        art.groups[#art.groups + 1] = twinkle(texture, delay, period)
    end

    -- Arrival: the cell flashes and all four corners burst once.
    local flash = frame:CreateTexture(nil, "OVERLAY", nil, 1)
    flash:SetAllPoints(frame)
    flash:SetColorTexture(1, 0.93, 0.65, 1)
    flash:SetBlendMode("ADD")
    flash:SetAlpha(0)
    art.flash = flash
    local arrive = flash:CreateAnimationGroup()
    animate(arrive, "Alpha", 1, 0.4, 0, 0.45, 0)
    art.groups[1] = arrive
    for _, corner in ipairs(CORNERS) do
        add(star(frame, 1, 1, 0.9, 0.55), { corner = corner, size = 1.7 }, 0)
    end

    -- Then the corners glint in opposite pairs while the glitter runs.
    for index, corner in ipairs(CORNERS) do
        add(star(frame, 1, 1, 0.95, 0.75), { corner = corner, size = 1.2 },
            index <= 2 and 0 or LOOP / 2, LOOP)
    end
    for _, spot in ipairs(GLITTER) do
        add(star(frame, 1, 1, 0.97, 0.85), { x = spot[1], y = spot[2], size = spot[3] }, spot[5], spot[4])
    end
    Sparkle.Layout(art, width, height)
    return art
end

function Sparkle.Layout(art, width, height)
    if art.width == width and art.height == height then return end
    art.width, art.height = width, height
    local short = math.max(12, math.min(32, width, height))
    for _, info in ipairs(art.stars) do
        local size = short * info.size
        info.texture:SetSize(size, size)
        info.texture:ClearAllPoints()
        if info.corner then
            info.texture:SetPoint("CENTER", art.frame, info.corner)
        else
            info.texture:SetPoint("CENTER", art.frame, "TOPLEFT", width * info.x, -height * info.y)
        end
    end
end

-- Live cells: the game restarts these whenever the debuff appears and stops
-- them when it goes, so idle cells cost nothing.
function Sparkle.BindToAura(art, button)
    for _, group in ipairs(art.groups) do
        if button.AddAuraShownAnimation then
            button:AddAuraShownAnimation(group)
        elseif group ~= art.groups[1] then
            group:Play()
        end
    end
end

-- Previews: ordinary frames, so follow their own visibility.
function Sparkle.BindToFrame(art, frame)
    frame:SetScript("OnShow", function() if art.sparkling then Sparkle.Play(art) end end)
    frame:SetScript("OnHide", function()
        for _, group in ipairs(art.groups) do group:Stop() end
    end)
end

function Sparkle.Play(art)
    for _, group in ipairs(art.groups) do
        group:Stop()
        group:Play()
    end
end

function Sparkle.SetShown(art, shown)
    if art.sparkling == shown then return end
    art.sparkling = shown
    art.flash:SetShown(shown)
    for _, info in ipairs(art.stars) do info.texture:SetShown(shown) end
    if shown then Sparkle.Play(art) end
end
