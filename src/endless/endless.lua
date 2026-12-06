local fullRunBiomeCountProxy = game.GameData.FullRunBiomeCount

game.GameData.FullRunBiomeCount = nil

setmetatable(game.GameData, {
    __index = function(t, k)
        if k == "FullRunBiomeCount" then
            if not game.CurrentHubRoom and game.CurrentRun and game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
                return 999
            end
            if not game.CurrentHubRoom and game.CurrentRun and game.CurrentRun.IsDreamRun then
                return config.biome_count
            end
            return fullRunBiomeCountProxy
        end
    end,

    __newindex = function(t, k, v)
        if k == "FullRunBiomeCount" then
            fullRunBiomeCountProxy = v
        else
            rawset(t, k, v)
        end
    end
})

setmetatable(game.RoomSets.Dream, {
    __index = function(t, k)
        if type(k) == "number" and not rawget(t, k) then
            return rawget(t, (k - 2) % 3 + 2)
        end
    end,
})

-- endless is always in second half
modutil.mod.Path.Wrap(_PLUGIN.guid .. "." .. "DreamFirstHalf", function(base, source, args)
    args = args or {}
    if game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
        return args.Invert
    end
    return base(source, args)
end)

-- VoR is only active in Endless if BossDifficultyShrineUpgrade is maxed out
modutil.mod.Path.Wrap("IsBossDifficultyShrineUpgradeActive", function(base, source, args)
    if game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
        if game.GameState.ShrineUpgrades.BossDifficultyShrineUpgrade == #game.MetaUpgradeData.BossDifficultyShrineUpgrade.Ranks then
            return true
        end
        return false
    end
    return base(source, args)
end)

local function copyDataFromPathArray(path_array, table1, table2)
    for index, value in ipairs(path_array) do
        modutil.mod.IndexArray.Set(table1, value, modutil.mod.IndexArray.Get(table2, value))
    end
end

function mod.CleanupBiomeVisits()
    local paths_not_to_be_cleared = {
        { "CurrentRun", "RoomCountCache", "C_Boss01" }
    }

    local persistent_data_copy = {}
    copyDataFromPathArray(paths_not_to_be_cleared, persistent_data_copy, game)

    game.CurrentRun.EncountersOccurredCache = {}
    game.CurrentRun.EncountersCompletedCache = {}
    game.CurrentRun.RoomsEntered = {}
    game.CurrentRun.SpawnRecord.SoulPylon = 0
    game.CurrentRun.ClosedDoors = {}
    game.CurrentRun.RoomCreations = {}
    game.CurrentRun.RoomCountCache = {}
    game.CurrentRun.BiomeRoomCountCache = {}
    game.CurrentRun.EncountersOccurredBiomeCache = {}
    game.CurrentRun.EncountersDepthCache = {}

    game.CurrentRun.FieldsMaxDoorsRolled = 0

    if npcRando and npcRando.config and npcRando.config.enabled then
        game.CurrentRun[NPCRando_guid .. "SwappedStoryMap"] = {}
        game.CurrentRun[NPCRando_guid .. "StoryRoomsCreated"] = {}
    end

    game.CurrentRun.RoomHistory = {}
    game.CurrentRun.BiomesReached = {}
    game.CurrentRun.MusicRecord = {}

    local use_record_clears =
    {
        "NPC_Artemis_Field_01",
        "NPC_Athena_01",
        "NPC_Icarus_01",
    }

    for _, name in pairs(use_record_clears) do
        game.CurrentRun.UseRecord[name] = nil
    end

    -- ZJ
    if mod.IsZagAvailable then
        game.CurrentRun.CompletedStyxWings = 0
        game.CurrentRun.ThanatosSpawns = 0
        game.CurrentRun.SupportAINames = {}
    end
    copyDataFromPathArray(paths_not_to_be_cleared, game, persistent_data_copy)
end

local scalingCache = {}

modutil.mod.Path.Wrap("SelectNextDreamBiome", function(base, source, args)
    if game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
        if game.IsEmpty(game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"]) then
            game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"] = game.CombineTablesIPairs(
                game.CurrentRun[_PLUGIN.guid .. "GeneratedRoute"],
                game.CurrentRun[_PLUGIN.guid .. "UnusedBiomes"] or {}
            )
            game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"] = game.GetAllKeys(game.ToLookup(game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"]))
            game.FYShuffle(game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"])
            print("New shuffled biome order", dump(game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"]))
            mod.CleanupBiomeVisits()
        end
        local nextRoomSet = table.remove(game.CurrentRun[_PLUGIN.guid .. "EndlessBiomePool"])
        game.CurrentRun.CurrentRoom.NextRoomSet = { nextRoomSet }
        game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] = game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] or config.endless.dodge_cap
        game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] = game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] - 0.01
        if game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] <= 0 then
            game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] = 0.01
        end
        scalingCache = {}
        return
    end
    return base(source, args)
end)

local function scaleItem(orig, ramp, exp)
    if config.endless.gain_type == "exp" then
        return orig * (1 + ramp) ^ exp
    end
    return orig * (1 + ramp * exp)
end

function  mod.GetScaledDreamBiomeData(dreamBiomeData, depth)
    local entry = dreamBiomeData[12]
    local new_entry = game.DeepCopyTable(entry)
    if entry.AddOutgoingDamageModifier and entry.AddOutgoingDamageModifier.PlayerMultiplier then
        new_entry.AddOutgoingDamageModifier.PlayerMultiplier = scaleItem(entry.AddOutgoingDamageModifier.PlayerMultiplier, config.endless.damage_gain, depth - 12)
        print("Damage", entry.AddOutgoingDamageModifier.PlayerMultiplier, "to", new_entry.AddOutgoingDamageModifier.PlayerMultiplier)
    end
    if entry.DataOverrides and entry.DataOverrides.HealthMultiplier then
        new_entry.DataOverrides.HealthMultiplier = scaleItem(entry.DataOverrides.HealthMultiplier, config.endless.health_gain, depth - 12)
        print("HealthMultiplier", entry.DataOverrides.HealthMultiplier, "to", new_entry.DataOverrides.HealthMultiplier)
    end
    if entry.DataOverrides and entry.DataOverrides.HealingMultiplier then
        new_entry.DataOverrides.HealingMultiplier = scaleItem(entry.DataOverrides.HealingMultiplier, config.endless.health_gain, depth - 12)
        print("HealingMultiplier", entry.DataOverrides.HealingMultiplier, "to", new_entry.DataOverrides.HealingMultiplier)
    end
    if entry.DataOverrides and entry.DataOverrides.OutgoingDamageModifiers then
        for index, modifier in ipairs(entry.DataOverrides.OutgoingDamageModifiers) do
            if modifier.PlayerMultiplier ~= nil then
                new_entry.DataOverrides.OutgoingDamageModifiers[index].PlayerMultiplier = scaleItem(modifier.PlayerMultiplier, config.endless.damage_gain, depth - 12)
            end
            if modifier.NonPlayerMultiplier ~= nil then
                new_entry.DataOverrides.OutgoingDamageModifiers[index].NonPlayerMultiplier = scaleItem(modifier.NonPlayerMultiplier, config.endless.health_gain, depth - 12)
            end
        end
    end
    return new_entry
end

local ignoreNextBiomeEnemyShrineUpgradeLookup = game.ToLookup({
    "I",
    "Q",
    "Styx"
})

modutil.mod.Path.Wrap("SetupUnit", function (base, unit, currentRun, args)
    currentRun = currentRun or game.CurrentRun
	args = args or {}

    --#region Vow of Menace fix for final biomes
    if (
        unit and unit.IsFromNextBiomeEnemyShrineUpgrade and
        currentRun and currentRun.CurrentRoom and currentRun.CurrentRoom.RoomSetName and
        ignoreNextBiomeEnemyShrineUpgradeLookup[currentRun.CurrentRoom.RoomSetName]
    ) then
        print("resetting IsFromNextBiomeEnemyShrineUpgrade for", unit.Name)
        unit.IsFromNextBiomeEnemyShrineUpgrade = nil
    end
    --#endregion

    if unit and unit.DreamBiomeData and unit.DreamBiomeData[12] and currentRun and currentRun.IsDreamRun and currentRun.EnteredBiomes > 12 then
        print("scaling unit ", unit.Name, "for depth ", currentRun.EnteredBiomes)
        scalingCache[unit.Name] = scalingCache[unit.Name] or {}
        scalingCache[unit.Name].DreamBiomeData = scalingCache[unit.Name].DreamBiomeData or {}
        scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes] = scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes] or mod.GetScaledDreamBiomeData(unit.DreamBiomeData, currentRun.EnteredBiomes)
        scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes + 1] = scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes + 1] or mod.GetScaledDreamBiomeData(unit.DreamBiomeData, currentRun.EnteredBiomes + 1)
        unit.DreamBiomeData[currentRun.EnteredBiomes] = scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes]
        unit.DreamBiomeData[currentRun.EnteredBiomes + 1] = scalingCache[unit.Name].DreamBiomeData[currentRun.EnteredBiomes + 1]
        if VorBossSetupEventIndex[unit.Name] then
            local setupEvents = unit.SetupEvents or {}
            for _, event in ipairs(setupEvents) do
                if event.FunctionName == "OverwriteSelf" and event.Args and event.Args.DreamBiomeData then
                    event.Args.DreamBiomeData[currentRun.EnteredBiomes] = unit.DreamBiomeData[currentRun.EnteredBiomes]
                end
            end
        end
    end
    return base(unit, currentRun, args)
end)

modutil.mod.Path.Wrap("SetupEncounter", function (base, encounterData, room)
    if encounterData and encounterData.DreamBiomeData and encounterData.DreamBiomeData[12] and game.CurrentRun and game.CurrentRun.IsDreamRun and (game.CurrentRun.EnteredBiomes or 1) > 12 then
        encounterData.DreamBiomeData[game.CurrentRun.EnteredBiomes or 1] = encounterData.DreamBiomeData[game.CurrentRun.EnteredBiomes or 1] or encounterData.DreamBiomeData[12]
    end
    return base(encounterData, room)
end)

local locales = {
    "de",
    "el",
    "en",
    "es",
    "fr",
    "it",
    "ja",
    "ko",
    "pl",
    "pt-BR",
    "ru",
    "tr",
    "uk",
    "zh-CN",
    "zh-TW",
}

for _, locale in pairs(locales) do
    local filePath = rom.path.combine(rom.paths.Content(), "Game\\Text\\" .. locale .."\\HelpText." .. locale .. ".sjson")
    sjson.hook(filePath, function (data)
        for _, value in pairs(data.Texts) do
            if value.Id == "Dodge" then
                value.Description = value.Description .. " {$zerpDreamDiveTweaksEndlessDodgeMessage}"
            end
        end
        return data
    end)
end

local totalDodge = 0
local totalCappedDodge = 0

game.OnAnyLoad
{
    function ()
        if not game.CurrentHubRoom and game.CurrentRun and game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
            game.CurrentRun.Cleared = nil
            game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] = game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] or config.endless.dodge_cap
            game.zerpDreamDiveTweaksEndlessDodgeMessage = "Capped to " .. game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] * 100 .. "% in Endless."
        else
            game.zerpDreamDiveTweaksEndlessDodgeMessage = ""
        end
    end
}

modutil.mod.Path.Wrap("SetLifeProperty", function (base, args)
    if args.DestinationId == game.CurrentRun.Hero.ObjectId and args.Property == "DodgeChance" and game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
        print(args.ValueChangeType, args.Value)
        local dodgeCap = game.CurrentRun[_PLUGIN.guid .. "EndlessDodgeCap"] or config.endless.dodge_cap
        if args.ValueChangeType == "Add" then
            local value = args.Value
            if totalDodge < dodgeCap then
                if totalDodge + args.Value > dodgeCap then
                    args.Value = dodgeCap - totalDodge
                else

                end
            else
                if totalDodge + args.Value < dodgeCap then
                    args.Value = (totalDodge + args.Value) - dodgeCap
                else
                    args.Value = 0
                end
            end

            totalDodge = totalDodge + value
            totalCappedDodge = totalCappedDodge + args.Value
            print("totalDodge", totalDodge)
            print("totalCappedDodge", totalCappedDodge)
        end
    end
    return base(args)
end)

modutil.mod.Path.Wrap("LeaveRoom", function (base, currentRun, door)
    totalDodge = 0
    totalCappedDodge = 0
    if game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] then
        currentRun.CurrentRoom.SkipLoadNextMap = nil
    end
    return base(currentRun, door)
end)

modutil.mod.Path.Wrap("DeathAreaSwitchRoom", function (base, ...)
    totalDodge = 0
    totalCappedDodge = 0
    return base(...)
end)

local NPC_fucntions = {
    "EchoChoice",
    "ArachneCostumeChoice",
    "NarcissusBenefitChoice",
    "MedeaCurseChoice",
    "CirceBlessingChoice",
    "IcarusBenefitChoice",
}

if mod.IsZagAvailable then
    table.insert(NPC_fucntions, ZJ_guid .. "." .. "ModsNikkelMHadesBiomesBenefitChoice")
end

for _, functionName in ipairs(NPC_fucntions) do
    modutil.mod.Path.Wrap(functionName, function (base, source, args, screen)
        local options = {}
        args = game.ShallowCopyTable(args)
        for key, value in pairs(args.UpgradeOptions) do
            if not game.HeroHasTrait(value.ItemName) then
                table.insert(options, value)
            end
        end
        args.UpgradeOptions = options
        return base(source, args, screen)
    end)
end

game.OnControlPressed{ "Gift",
    function (triggerArgs)
        if game.CurrentRun and game.CurrentRun.IsDreamRun and game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] and game.IsEmpty(game.ActiveScreens) then
            game.wait(0.2)
            if game.IsControlDown({ Name = "Gift" }) and game.IsControlDown({Name = "SpecialInteract"}) then
                local notifyName = _PLUGIN.guid .. "KillReleased"
                local threshold  = 1.0
                game.NotifyOnControlReleased({
                    Names   = { "Gift" },
                    Notify  = notifyName,
                    Timeout = threshold,
                })
                game.NotifyOnControlReleased({
                    Names   = { "SpecialInteract" },
                    Notify  = notifyName,
                    Timeout = threshold,
                })
                game.waitUntil( notifyName )
                if game._eventTimeoutRecord[ notifyName ] then
                    game._eventTimeoutRecord[ notifyName ] = nil
                    game.CurrentRun.Hero.IsDead = false
                    game.Kill(game.CurrentRun.Hero)
                end
            end
        end
    end
}