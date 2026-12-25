--#region Run result subtitle

modutil.mod.Path.Context.Env("ShowRunHistory", function ( screen, button )
    modutil.mod.Path.Wrap("ModifyTextBox", function (base, args)
        args = args or {}
        if args.Text == "RunHistoryScreen_DreamBiomeVisitOrder" and type(args.LuaValue) == "table" and #args.LuaValue > 4 then
            local iconTemplate = "{!TooltipData[{{index}}]}"
            args.Text = string.gsub(iconTemplate, "{{index}}", 1)
            for i = 2, #args.LuaValue do
                args.Text = args.Text .. " " .. string.gsub(iconTemplate, "{{index}}", i)
            end
            args.Text = "- " .. args.Text .. " -"
        end
        return base(args)
    end)
end)

--#endregion

--#region NPC scaling
function NPCRarityHelper(item, range_start, range_end, rarity, rarity_fallback)
    if game.CurrentRun.EnteredBiomes > range_start and game.CurrentRun.EnteredBiomes <= range_end then
        if (game.TraitData[item.ItemName].RarityLevels or {})[rarity] then
            item.Rarity = rarity
        else
            item.Rarity = rarity_fallback or "Heroic"
        end
    end
end

function mod.CirceAdvancedFamiliarSurgery(option)
    local familiarTrait = nil
    for _, traitData in ipairs( game.CurrentRun.Hero.Traits ) do
        if traitData.FamiliarTrait then
            familiarTrait = traitData
        end
    end
    if not familiarTrait then
        return
    end
    local multiplier = game.TraitData.DoubleFamiliarTrait.RarityLevels[option.Rarity].Multiplier
    multiplier = multiplier + 1

    local bonusStacks = game.TraitData[familiarTrait.Name].CirceBonusStacks or 0
    local newFamiliarTrait = game.GetProcessedTraitData({ Unit = game.CurrentRun.Hero, TraitName = familiarTrait.Name, StackNum = ( familiarTrait.StackNum or 1 ) * multiplier + bonusStacks * (multiplier - 1) })
    game.SetTraitTextData( newFamiliarTrait )
    game._G.SessionMapState.NewFamiliarTrait = newFamiliarTrait

    if familiarTrait.FamiliarLastStandHealAmount ~= nil then
        game.SessionMapState.NewFamiliarTrait.ExtractData.TooltipLastStandAmount = multiplier
    end
    if game.TraitData[familiarTrait.Name] then
        if game.TraitData[familiarTrait.Name].CirceStatLine then
            game.SessionMapState.StatLine = game.TraitData[familiarTrait.Name].CirceStatLine
        end
    end
end

function mod.OpenUpgradeChoiceMenu_NPC(base, source, args)
    for _, option in pairs(source.UpgradeOptions) do
        NPCRarityHelper(option, 4, 6, "Heroic")
        NPCRarityHelper(option, 6, 10, _PLUGIN.guid .. "RarityBiome1", "Heroic")
        NPCRarityHelper(option, 10, 999, _PLUGIN.guid .. "RarityBiome2", "Heroic")
        -- Second advanced surgery to try and get the correct statlines from across the world :3
        if option.ItemName == "DoubleFamiliarTrait" then
            mod.CirceAdvancedFamiliarSurgery(option)
        end
    end
    return base(source, args)
end

local NPC_fucntions = {
    "EchoChoice",
    "ArachneCostumeChoice",
    "NarcissusBenefitChoice",
    "MedeaCurseChoice",
    "CirceBlessingChoice",
    "IcarusBenefitChoice",
}

for _, functionName in ipairs(NPC_fucntions) do
    modutil.mod.Path.Context.Env(functionName, function ()
        modutil.mod.Path.Wrap("OpenUpgradeChoiceMenu", function (base, source, args)
            return mod.OpenUpgradeChoiceMenu_NPC(base, source, args)
        end)
        modutil.mod.Path.Wrap("RandomSynchronize", function (base, offset, rngId)
            if game.CurrentRun[_PLUGIN.guid .. "EndlessStarted"] or game.CurrentRun[_PLUGIN.guid .. "DuplicateBiomes"] then
                return base(math.random(1,9), rngId)
            end
            return base(offset, rngId)
        end)
    end)
end

--#endregion