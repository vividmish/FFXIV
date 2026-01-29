--[[
════════════════════════════════════════════════════════════════════════════════
FFXIV Class Quest & Dungeon Grinding Loop
════════════════════════════════════════════════════════════════════════════════
This script automates the cycle between completing class/job quests via 
Questionable and running leveling dungeons via AutoDuty.

REQUIREMENTS:
- SomethingNeedDoing Plugin
- Questionable Plugin
- AutoDuty Plugin

USAGE:
1. Load this script in SomethingNeedDoing
2. Ensure you're in a safe location before starting
3. Run the script
════════════════════════════════════════════════════════════════════════════════
]]--

-- Configuration
local QUEST_PHASE_TIME = 60  -- Time to let Questionable run (seconds)
local SAFETY_WAIT = 60         -- Wait time after quest phase (seconds)
local ZONE_CHANGE_WAIT = 60   -- Wait for zone change after dungeon (seconds)
local DUNGEON_MAX_TIME = 3600 -- Max time for dungeon (60 minutes)
local BETWEEN_LOOP_WAIT = 30  -- Wait between full loop iterations (seconds)

-- Helper Functions
local function log(message)
    yield("/echo [Quest-Dungeon Loop] " .. message)
end

local function waitSeconds(seconds)
    yield("/wait " .. seconds)
end

-- Main Quest Check Phase
local function runClassQuestPhase()
    log("═══════════════════════════════════════")
    log("Starting Class Quest Phase")
    log("═══════════════════════════════════════")
    
    -- Start Questionable to handle class/job quests
    log("Starting Questionable...")
    yield("/qst start")
    
    -- Let Questionable run for configured time
    log("Running Questionable for " .. QUEST_PHASE_TIME .. " seconds...")
    log("(It will auto-stop if no quests are available)")
    waitSeconds(QUEST_PHASE_TIME)
    
    -- Stop Questionable
    log("Stopping Questionable...")
    yield("/qst stop")
    
    -- Safety wait
    log("Safety wait...")
    waitSeconds(SAFETY_WAIT)
    
    log("Class Quest Phase Complete")
end

-- Main Dungeon Phase
local function runDungeonPhase()
    log("═══════════════════════════════════════")
    log("Starting Dungeon Phase")
    log("═══════════════════════════════════════")
    
    -- Configure AutoDuty for Support duties
    log("Configuring AutoDuty...")
    yield("/autoduty cfg Support true")
    yield("/autoduty cfg Trust false")
    waitSeconds(2)
    
    -- Start AutoDuty in leveling mode
    log("Starting AutoDuty in Leveling Mode...")
    yield("/autoduty run")
    
    -- Wait for dungeon to complete
    log("AutoDuty is running. Waiting up to " .. (DUNGEON_MAX_TIME / 60) .. " minutes...")
    log("(AutoDuty will auto-stop when dungeon is complete)")
    waitSeconds(DUNGEON_MAX_TIME)
    
    -- Stop AutoDuty to be safe
    log("Stopping AutoDuty...")
    yield("/autoduty stop")
    
    -- Wait for zone change
    log("Waiting for zone transition...")
    waitSeconds(ZONE_CHANGE_WAIT)
    
    log("Dungeon Phase Complete")
end

-- Main Loop
local function main()
    log("════════════════════════════════════════════════════")
    log("FFXIV Quest & Dungeon Loop Started")
    log("════════════════════════════════════════════════════")
    log("Configuration:")
    log("  Quest Phase Time: " .. QUEST_PHASE_TIME .. " seconds")
    log("  Max Dungeon Time: " .. (DUNGEON_MAX_TIME / 60) .. " minutes")
    log("")
    log("Press the STOP button in SomethingNeedDoing to end")
    log("════════════════════════════════════════════════════")
    
    local loopCount = 0
    
    while true do
        loopCount = loopCount + 1
        log("")
        log("════════════════════════════════════════════════════")
        log("Starting Loop Iteration #" .. loopCount)
        log("════════════════════════════════════════════════════")
        
        -- Phase 1: Class Quest Check
        runClassQuestPhase()
        
        -- Phase 2: Dungeon Grinding
        runDungeonPhase()
        
        log("")
        log("════════════════════════════════════════════════════")
        log("Loop Iteration #" .. loopCount .. " Complete")
        log("════════════════════════════════════════════════════")
        log("Waiting " .. BETWEEN_LOOP_WAIT .. " seconds before next iteration...")
        waitSeconds(BETWEEN_LOOP_WAIT)
    end
end

-- Start the script
main()
