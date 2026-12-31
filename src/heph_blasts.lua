local cooldown_patch = {
    [_PLUGIN.guid .. "HephPomScaling"] = true,
    [_PLUGIN.guid .. "SoftCapScaling"] = -0.03,
    [_PLUGIN.guid .. "MinimumSourceValue"] = 2,
}

local decimal_patch = {
    DecimalPlaces = 2
}

local heph_edits = {
    ["TraitData.HephaestusWeaponBoon.OnEnemyDamagedAction.Args.Cooldown"] = cooldown_patch,
    ["TraitData.HephaestusSpecialBoon.OnEnemyDamagedAction.Args.Cooldown"] = cooldown_patch,
    ["TraitData.HephaestusSprintBoon.OnBlinkEndAction.FunctionArgs.Cooldown"] = cooldown_patch,
    [{"TraitData", "HephaestusWeaponBoon", "ExtractValues", 1}] = decimal_patch,
    [{"TraitData", "HephaestusWeaponBoon", "ExtractValues", 2}] = decimal_patch,
    [{"TraitData", "HephaestusSpecialBoon", "ExtractValues", 1}] = decimal_patch,
    [{"TraitData", "HephaestusSpecialBoon", "ExtractValues", 2}] = decimal_patch,
    [{"TraitData", "HephaestusSprintBoon", "ExtractValues", 1}] = decimal_patch,
    [{"TraitData", "HephaestusSprintBoon", "ExtractValues", 2}] = decimal_patch,
}

for path, patch in pairs(heph_edits) do
    local target = type(path) == "string" and modutil.mod.Path.Get(path) or modutil.mod.IndexArray.Get(game, path)
    if target then
        game.OverwriteTableKeys(target, patch)
    end
end

modutil.mod.Path.Wrap("GetProcessedValue", function (base, valueToRamp, args, key)
    if valueToRamp and valueToRamp[_PLUGIN.guid .. "HephPomScaling"] and config.additional_heph_scaling and game.CurrentRun.IsDreamRun then
        valueToRamp = game.DeepCopyTable(valueToRamp)
        valueToRamp.MinimumSourceValue = 0.5
        local stackNum = args.StackNum or 0
	    local rarityMultiplier = args.RarityMultiplier or 1
        local baseValue = valueToRamp.BaseValue
        local value = baseValue
        value = value * rarityMultiplier

        local soft_start = false

        if stackNum and stackNum > 1 then
            local fakeStackNum = stackNum - 1
			for i = 1, fakeStackNum do
                local totalMultiplier = 1
                baseValue = (soft_start and valueToRamp[_PLUGIN.guid .. "SoftCapScaling"]) or valueToRamp.AbsoluteStackValues[ i ] or valueToRamp.AbsoluteStackValues[ #valueToRamp.AbsoluteStackValues ]
                totalMultiplier = 1
                local adjustedValue = baseValue * totalMultiplier
                value = value + adjustedValue
                if value <= valueToRamp[_PLUGIN.guid .. "MinimumSourceValue"] then
                    soft_start = true
                end
                value = game.ProcessValue( value, valueToRamp )
            end
        end
        return game.ProcessValue( value, valueToRamp )
    end
    return base(valueToRamp, args, key)
end)