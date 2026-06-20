local UltraHardStreak = RegisterMod("Ultra Hard Streak", 1)
local json = require("json")
local game = Game()
local streakNote = Sprite()
local streakFont = Font()

streakNote:Load("gfx/ui/streak_note.anm2", true)
streakNote:Play("Idle", true)
streakFont:Load("font/teammeatfont10.fnt")

local DEFAULT_DATA = {
    currentStreak = 0,
    bestStreak = 0,
    wins = 0,
    attempts = 0,
    activeRun = false,
    activeSeed = 0,
}

local data = {}
local dataLoaded = false
local pauseAnimationFrame = 0
local wasPauseVisible = false
local closingAnimationFrame = 0
local lastPauseNotePosition = nil
local lastPauseTextAlpha = 0
local closingStartPosition = nil

local NOTE_SLIDE_FRAMES = 16
local TEXT_START_FRAME = 12
local TEXT_BOUNCE_FRAMES = 10
local NOTE_EXIT_FRAMES = 12

local function copyDefaults()
    local result = {}

    for key, value in pairs(DEFAULT_DATA) do
        result[key] = value
    end

    return result
end

local function loadData()
    if dataLoaded then
        return
    end

    data = copyDefaults()

    if UltraHardStreak:HasData() then
        local success, saved = pcall(json.decode, UltraHardStreak:LoadData())

        if success and type(saved) == "table" then
            for key, defaultValue in pairs(DEFAULT_DATA) do
                if type(saved[key]) == type(defaultValue) then
                    data[key] = saved[key]
                end
            end
        end
    end

    dataLoaded = true
end

local function saveData()
    loadData()
    UltraHardStreak:SaveData(json.encode(data))
end

local function isUltraHard()
    return game.Challenge == Challenge.CHALLENGE_ULTRA_HARD
end

local function resetStreak()
    data.currentStreak = 0
end

local function abandonActiveRun()
    if not data.activeRun then
        return
    end

    if data.currentStreak > 0 then
        resetStreak()
    end

    data.activeRun = false
    data.activeSeed = 0
end

function UltraHardStreak:OnGameStarted(isContinued)
    loadData()

    if not isUltraHard() then
        abandonActiveRun()
        saveData()
        return
    end

    local startSeed = game:GetSeeds():GetStartSeed()

    if isContinued and data.activeRun and data.activeSeed == startSeed then
        return
    end

    abandonActiveRun()
    data.activeRun = true
    data.activeSeed = startSeed
    data.attempts = data.attempts + 1
    saveData()
end

function UltraHardStreak:OnGameEnd(isGameOver)
    loadData()

    if not isUltraHard() or not data.activeRun then
        return
    end

    if isGameOver then
        if data.currentStreak < 0 then
            data.currentStreak = data.currentStreak - 1
        else
            data.currentStreak = -1
        end
    else
        if data.currentStreak > 0 then
            data.currentStreak = data.currentStreak + 1
        else
            data.currentStreak = 1
        end

        data.bestStreak = math.max(data.bestStreak, data.currentStreak)
        data.wins = data.wins + 1
    end

    data.activeRun = false
    data.activeSeed = 0
    saveData()
end

function UltraHardStreak:OnUpdate()
    if not isUltraHard() or not data.activeRun then
        return
    end

    if Input.IsActionTriggered(ButtonAction.ACTION_RESTART, 0) then
        if data.currentStreak > 0 then
            resetStreak()
        end

        data.activeRun = false
        data.activeSeed = 0
        saveData()
    end
end

function UltraHardStreak:OnGameExit()
    if dataLoaded then
        saveData()
    end
end

local function easeOutBack(progress)
    local c1 = 1.25
    local c3 = c1 + 1
    local shifted = progress - 1

    return 1 + c3 * shifted * shifted * shifted + c1 * shifted * shifted
end

local function renderStreakNote(notePosition, textAlpha)
    loadData()

    local ink = KColor(0.22, 0.20, 0.20, textAlpha or 1)
    local top = notePosition.Y - 13

    streakNote:Render(notePosition)

    streakFont:DrawString("CRT: " .. data.currentStreak, notePosition.X - 41, top, ink, 82, true)
    streakFont:DrawString("BEST: " .. data.bestStreak, notePosition.X - 41, top + 13, ink, 82, true)
end

function UltraHardStreak:OnRender()
    if not isUltraHard() then
        pauseAnimationFrame = 0
        wasPauseVisible = false
        closingAnimationFrame = 0
        lastPauseNotePosition = nil
        lastPauseTextAlpha = 0
        closingStartPosition = nil
        return
    end

    local player = Isaac.GetPlayer(0)
    local pauseVisible = game:IsPaused() and not player:IsDead() and player.ControlsEnabled

    if not pauseVisible and not wasPauseVisible and closingAnimationFrame == 0 then
        return
    end

    local screenWidth = Isaac.GetScreenWidth()
    local screenHeight = Isaac.GetScreenHeight()
    local targetPosition = Vector(screenWidth - 61, screenHeight * 0.82 + 18)
    local startPosition = Vector(screenWidth + 70, targetPosition.Y)

    if not pauseVisible then
        if wasPauseVisible then
            closingAnimationFrame = 1
            closingStartPosition = lastPauseNotePosition or targetPosition
            wasPauseVisible = false
        end

        local exitProgress = math.min(closingAnimationFrame / NOTE_EXIT_FRAMES, 1)
        local notePosition = closingStartPosition + (startPosition - closingStartPosition) * exitProgress * exitProgress
        local textAlpha = lastPauseTextAlpha * (1 - exitProgress)

        renderStreakNote(notePosition, textAlpha)

        if closingAnimationFrame >= NOTE_EXIT_FRAMES then
            closingAnimationFrame = 0
            pauseAnimationFrame = 0
            lastPauseNotePosition = nil
            lastPauseTextAlpha = 0
            closingStartPosition = nil
        else
            closingAnimationFrame = closingAnimationFrame + 1
        end

        return
    end

    if not wasPauseVisible then
        pauseAnimationFrame = 0
        closingAnimationFrame = 0
        wasPauseVisible = true
        closingStartPosition = nil
    end

    local slideProgress = math.min(pauseAnimationFrame / NOTE_SLIDE_FRAMES, 1)
    local notePosition = startPosition + (targetPosition - startPosition) * easeOutBack(slideProgress)

    streakNote:Render(notePosition)
    lastPauseNotePosition = notePosition
    lastPauseTextAlpha = 0

    if pauseAnimationFrame >= TEXT_START_FRAME then
        local textProgress = math.min((pauseAnimationFrame - TEXT_START_FRAME) / TEXT_BOUNCE_FRAMES, 1)
        local textBounce = 5 * (1 - easeOutBack(textProgress))
        local textAlpha = math.min(textProgress * 2, 1)
        local textOffset = Vector(0, textBounce)

        loadData()

        local ink = KColor(0.22, 0.20, 0.20, textAlpha)
        local top = notePosition.Y - 13 + textOffset.Y
        streakFont:DrawString("CRT: " .. data.currentStreak, notePosition.X - 41, top, ink, 82, true)
        streakFont:DrawString("BEST: " .. data.bestStreak, notePosition.X - 41, top + 13, ink, 82, true)
        lastPauseTextAlpha = textAlpha
    end

    pauseAnimationFrame = math.min(pauseAnimationFrame + 1, TEXT_START_FRAME + TEXT_BOUNCE_FRAMES)
end

UltraHardStreak:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, UltraHardStreak.OnGameStarted)
UltraHardStreak:AddCallback(ModCallbacks.MC_POST_GAME_END, UltraHardStreak.OnGameEnd)
UltraHardStreak:AddCallback(ModCallbacks.MC_POST_UPDATE, UltraHardStreak.OnUpdate)
UltraHardStreak:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, UltraHardStreak.OnGameExit)
UltraHardStreak:AddCallback(ModCallbacks.MC_POST_RENDER, UltraHardStreak.OnRender)
