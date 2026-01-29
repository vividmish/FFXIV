-- Configuration
local loops_to_run = 50           -- Total dungeons to run
local quest_wait_timeout = 10     -- How long to wait to see if Questionable starts moving
local dungeon_timeout = 120       -- Max wait time to enter a dungeon (seconds)

-- Helper: Check if in Duty (Conditions 34: BoundByDuty, 56: BoundByDuty95)
function IsInDuty()
    return GetCharacterCondition(34) or GetCharacterCondition(56)
end

-- Helper: Check if Busy (Cutscene, Quest Event, Trading, Crafting)
function IsBusy()
    return GetCharacterCondition(35) or GetCharacterCondition(32) or GetCharacterCondition(27)
end

-- Helper: Check if Moving (Indicates Questionable is pathing)
function IsMovingCheck()
    return GetCharacterCondition(4) -- Condition 4 is "Moving" (sometimes unreliable in cutscenes, so we check Busy too)
end

for i = 1, loops_to_run do
    yield("/echo [SND] --- Starting Loop " .. i .. " ---")

    -------------------------------------------------------
    -- PHASE 1: ATTEMPT CLASS QUESTS (Questionable)
    -------------------------------------------------------
    if not IsInDuty() then
        yield("/echo [SND] checking for quests...")
        
        -- Trigger Questionable (Standard command for "Do Next Quest")
        -- Ensure Questionable is installed and "Auto" is enabled or use this command:
        yield("/quest next") 
        yield("/wait 1")
        yield("/quest auto") -- Some versions use this to toggle auto-pilot
        
        -- Wait to see if the character starts doing something
        yield("/wait " .. quest_wait_timeout)

        -- Monitor Activity
        local doing_quest = false
        if IsMovingCheck() or IsBusy() then
            doing_quest = true
            yield("/echo [SND] Quest detected! Waiting for completion...")
        else
            yield("/echo [SND] No active movement/quest detected. Proceeding to Dungeon.")
        end

        -- Loop while "Questing" (Busy or Moving)
        -- We use a "debounce" timer: if you stop moving for 15s, we assume quest is done.
        local idle_timer = 0
        while doing_quest do
            if IsMovingCheck() or IsBusy() then
                idle_timer = 0 -- Reset timer if active
            else
                idle_timer = idle_timer + 1
            end

            if idle_timer > 15 then
                doing_quest = false -- We have been idle for 15s, assume quest finished
                yield("/echo [SND] Quest finished (Idle detected).")
            end

            yield("/wait 1")
        end
    end

    -------------------------------------------------------
    -- PHASE 2: QUEUE DUNGEON (AutoDuty)
    -------------------------------------------------------
    -- Double check we are not in duty and not busy before queuing
    if not IsInDuty() and not IsBusy() then
        yield("/echo [SND] Queuing for AutoDuty (Leveling Mode)...")
        
        -- Ensure "Leveling Mode" is checked in AutoDuty Config Window manually!
        yield("/autoduty run") 
        
        -- Wait for Duty Entry
        local entry_timer = 0
        while not IsInDuty() and entry_timer < dungeon_timeout do
            yield("/wait 5")
            entry_timer = entry_timer + 5
            if entry_timer % 30 == 0 then
                yield("/echo [SND] Waiting for Duty Entry... (" .. entry_timer .. "s)")
            end
        end

        if not IsInDuty() then
            yield("/echo [SND] ERROR: Timed out waiting for duty. Stopping script.")
            return
        end
    end

    -------------------------------------------------------
    -- PHASE 3: WAIT FOR DUNGEON END
    -------------------------------------------------------
    if IsInDuty() then
        yield("/echo [SND] Inside Duty. Monitoring for completion...")
        
        while IsInDuty() do
            yield("/wait 10")
        end

        yield("/echo [SND] Duty Complete. Waiting for zone change...")
        yield("/wait 15") -- Allow loading screen time

        -- Wait if we are stuck in a post-dungeon cutscene
        while IsBusy() do
            yield("/wait 2")
        end
    end

    yield("/wait 3")
end

yield("/echo [SND] All loops complete.")
