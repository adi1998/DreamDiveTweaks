local shouldDraw
rom.gui.add_imgui(function()
    shouldDraw = rom.ImGui.Begin("Dream Dive Tweaks")
    if shouldDraw then
        DrawMenu()
        rom.ImGui.End()
    end
end)

rom.gui.add_to_menu_bar(function()
    if rom.ImGui.BeginMenu("Dream Dive Tweaks") then
        DrawMenu()
        rom.ImGui.EndMenu()
    end
end)

local scaling_applied = nil

local curve_display_name = {
    exp = "Exponential",
    linear = "Linear"
}

function DrawMenu()

    local value, selected, checked
    if rom.ImGui.CollapsingHeader("Biome pool options", rom.ImGuiTreeNodeFlags.DefaultOpen) then
        if game.CurrentHubRoom then
            rom.ImGui.Text(string.gsub("Set a longer/shorter number of Regions (2-MaxBiomeCount)", "MaxBiomeCount", mod.MaxAllowedBiomeCount))
            value, selected = rom.ImGui.SliderInt("Regions", config.biome_count, 2, mod.MaxAllowedBiomeCount, '%d%')
            if selected and value ~= config.biome_count then
                config.biome_count = value
            end

            if mod.IsZagAvailable then
                value, checked = rom.ImGui.Checkbox("Disable Zagreus' Journey (Hades 1) biomes in Dream Dives", config.biome_pool.disable_zag_biomes)
                if checked then
                    config.biome_pool.disable_zag_biomes = value
                    mod.IsZag = not value
                    mod.MaxAllowedBiomeCount = ((mod.IsZag or config.biome_pool.custom_order) and 12) or 8
                    config.biome_count = math.min(config.biome_count, mod.MaxAllowedBiomeCount)

                    if not mod.IsZag then
                        ClearIllegalEntries()
                    end

                    PurgeZagBiomeSets()
                    if mod.IsZag then
                        UpdateZagBiomeSets()
                    end

                    PurgeEasyBiome()
                    if config.biome_pool.larger_starting_pool then
                        UpdateEasyBiome()
                    end

                    PurgeEasyBiomeZag()
                    if config.biome_pool.larger_starting_pool and mod.IsZag then
                        UpdateEasyBiomeZag()
                    end
                end
            end

            DrawCustomOrderOptions()

            if not config.biome_pool.custom_order then
                value, checked = rom.ImGui.Checkbox("Deterministic biome order (Undo Night will preserve the current biome order)", config.biome_pool.deterministic_biome_order)
                if checked then
                    config.biome_pool.deterministic_biome_order = value
                end

                value, checked = rom.ImGui.Checkbox("Allow Erebus, Ephyra and Tartarus (H1) as the first random biome", config.biome_pool.larger_starting_pool)
                if checked then
                    config.biome_pool.larger_starting_pool = value
                end

                value, checked = rom.ImGui.Checkbox("Easy first biome (no Tartarus, Summit, Elysium, Styx or Olympus)", config.biome_pool.easy_first_biome)
                if checked then
                    config.biome_pool.easy_first_biome = value
                end

                value, checked = rom.ImGui.Checkbox("Hard final biome (one of Tartarus, Summit, Elysium, Styx or Olympus)", config.biome_pool.hard_last_biome)
                if checked then
                    config.biome_pool.hard_last_biome = value
                end
            end
        else
            rom.ImGui.Text("Current Biome Pool configuration")
            rom.ImGui.Text("  Number of Regions: " .. config.biome_count)
            if mod.IsZagAvailable then
                rom.ImGui.Text("  Zagreus' Journey biomes: " .. tostring(not config.biome_pool.disable_zag_biomes))
            end
            rom.ImGui.Text("  Deterministic biome order: "..tostring(config.biome_pool.deterministic_biome_order))
            rom.ImGui.Text("  Allow Erebus and Ephyra as the 1st biome: "..tostring(config.biome_pool.larger_starting_pool))
            rom.ImGui.Text("  Easy first biome: "..tostring(config.biome_pool.easy_first_biome))
            rom.ImGui.Text("  Hard last biome: "..tostring(config.biome_pool.hard_last_biome))
            rom.ImGui.Text("  Custom order: "..tostring(config.biome_pool.custom_order))
            rom.ImGui.Text("These settings can only be configured at the Crossroads")
        end
    end

    rom.ImGui.Separator()

    if rom.ImGui.CollapsingHeader("Gameplay tweaks") then
        value, checked = rom.ImGui.Checkbox("Enable softcaps for Hasty Retreat and Wispy Wiles", config.biome_pool.dodge_softcap)
        if checked then
            config.biome_pool.dodge_softcap = value
        end

        value, checked = rom.ImGui.Checkbox("Increase Scorch cap to 9999999", config.increase_scorch_cap)
        if checked then
            config.increase_scorch_cap = value
        end

        value, checked = rom.ImGui.Checkbox("Increase plasma cap to +300%", config.disable_plasma_cap)
        if checked then
            config.disable_plasma_cap = value
        end

        value, checked = rom.ImGui.Checkbox("Allow Hephaestus' blast cooldowns to go below 2 sec.", config.additional_heph_scaling)
        if checked then
            config.additional_heph_scaling = value
        end

        value, checked = rom.ImGui.Checkbox("Allow Blood Triad to be boosted by global damage bonuses", config.morrigan_dmg_boost)
        if checked then
            config.morrigan_dmg_boost = value
        end

        if config.morrigan_dmg_boost then
            rom.ImGui.Text("Region where it starts being boosted:")
            value, selected = rom.ImGui.SliderInt("###morrigan", config.morrigan_dmg_boost_start, 5, 12, '%d%')
            if selected and value ~= config.morrigan_dmg_boost_start then
                config.morrigan_dmg_boost_start = value
                scaling_applied = nil
            end
        end

        rom.ImGui.Separator()
        rom.ImGui.Text("Late biome scaling ramp up adjustment")
        rom.ImGui.Text("This adjustment is in addition to the scaling data present in the mod")
        rom.ImGui.Text("It will have a compounding effect after the starting depth")
        value, selected = rom.ImGui.SliderInt("###latebiome", config.late_biome_start, 5, 12, '%d%')
        if selected and value ~= config.late_biome_start then
            config.late_biome_start = value
            scaling_applied = nil
        end
        rom.ImGui.SameLine()
        rom.ImGui.Text("Starting late biome depth")

        value, selected = rom.ImGui.SliderInt("###dmgramp", config.late_biome_damage_ramp, 90, 115, '%d%%')
        if selected and value ~= config.late_biome_damage_ramp then
            config.late_biome_damage_ramp = value
            scaling_applied = nil
        end
        rom.ImGui.SameLine()
        rom.ImGui.Text("Damage ramp up")

        value, selected = rom.ImGui.SliderInt("###hpramp", config.late_biome_health_ramp, 90, 115, '%d%%')
        if selected and value ~= config.late_biome_health_ramp then
            config.late_biome_health_ramp = value
            scaling_applied = nil
        end
        rom.ImGui.SameLine()
        rom.ImGui.Text("Health ramp up")

        if rom.ImGui.Button("Apply scaling") then
            mod.ApplyLateBiomeScaling()
            scaling_applied = true
        end

        rom.ImGui.SameLine()

        if rom.ImGui.Button("Reset scaling") then
            config.late_biome_health_ramp = 100
            config.late_biome_damage_ramp = 100
            config.late_biome_start = 5
            mod.ApplyLateBiomeScaling()
            scaling_applied = true
        end

        if scaling_applied then
            rom.ImGui.SameLine()
            rom.ImGui.Text("Scaling updated")
        end

        rom.ImGui.Separator()
        rom.ImGui.Text("Number of regions before the max god limit is increased.\nFirst limit increase always happens after 4 regions.")
        value, selected = rom.ImGui.SliderInt("###maxgods", config.max_gods_increase_interval, 1, 6, "%d")
        if selected then
            config.max_gods_increase_interval = value
        end

        rom.ImGui.Separator()
        rom.ImGui.Text("Number of regions before Hermes/hammer limit is increased.\nFirst limit increase always happens after 4 regions.")
        value, selected = rom.ImGui.SliderInt("###maxhamherm", config.hammer_hermes_interval, 1, 6, "%d")
        if selected then
            config.hammer_hermes_interval = value
        end
    end

    rom.ImGui.Separator()

    if rom.ImGui.CollapsingHeader("Misc tweaks") then
        value, checked = rom.ImGui.Checkbox("Disable Visage Form Texture/Models", config.disable_visage_forms.model)
        if checked then
            config.disable_visage_forms.model = value
        end

        value, checked = rom.ImGui.Checkbox("Disable Visage Form Voice Modulation", config.disable_visage_forms.voice)
        if checked then
            config.disable_visage_forms.voice = value
        end

        value, checked = rom.ImGui.Checkbox("Allow harvestable resources to spawn in Dream Dives", config.dream_resources)
        if checked then
            config.dream_resources = value
        end

        value, checked = rom.ImGui.Checkbox("Unlock Dream Dives earlier than intended. Requires\nboth Chronos and Typhon to be fought at least once", config.early_unlock)
        if checked then
            config.early_unlock = value
        end

        value, checked = rom.ImGui.Checkbox("Fix shop music being absent in Dream Dives", config.shop_music_fix)
        if checked then
            config.shop_music_fix = value
        end

        rom.ImGui.Separator()

        value, checked = rom.ImGui.Checkbox("Fix final biomes having too many meta rewards", config.meta_reward_fix)
        if checked then
            config.meta_reward_fix = value
        end
        if config.meta_reward_fix then
            value, selected = rom.ImGui.SliderInt("###metacap", config.meta_reward_fix_chance_cap, 30, 90, '%d%%')
            if selected and value ~= config.meta_reward_fix_chance_cap then
                config.meta_reward_fix_chance_cap = value
            end
            rom.ImGui.Text("meta reward spawn chance cap")
        end

        rom.ImGui.Separator()

        rom.ImGui.Text("Chance for a Hermes Shrine to appear in post boss room")

        value, selected = rom.ImGui.SliderInt("###hermeschance", config.hermes_shrine_chance, 0, 100, '%d%%')
        if selected and value ~= config.hermes_shrine_chance then
            config.hermes_shrine_chance = value
        end

        rom.ImGui.Separator()

        value, checked = rom.ImGui.Checkbox("Add purging wells to post boss rooms. Only shows up alongside Charon's well.", config.purging_well)
        if checked then
            config.purging_well = value
        end
    end

    rom.ImGui.Separator()

    if rom.ImGui.CollapsingHeader("Endless") then
        rom.ImGui.Text("Configure scaling parameters beyond 12 biomes.")
        if rom.ImGui.BeginCombo("Scaling curve", curve_display_name[config.endless.gain_type]) then
            for _, gain_type in ipairs({"exp", "linear"}) do
                if rom.ImGui.Selectable(curve_display_name[gain_type], gain_type == config.endless.gain_type) then
                    config.endless.gain_type = gain_type
                    rom.ImGui.SetItemDefaultFocus()
                end
            end
            rom.ImGui.EndCombo()
        end

        value, selected = rom.ImGui.SliderFloat("Enemy health gain", config.endless.health_gain * 100, 5, 25, "+%.1f%%", rom.ImGuiSliderFlags.Logarithmic)
        if selected then
            config.endless.health_gain = value / 100
        end

        value, selected = rom.ImGui.SliderFloat("Enemy damage gain", config.endless.damage_gain * 100, 5, 25, "+%.1f%%", rom.ImGuiSliderFlags.Logarithmic)
        if selected then
            config.endless.damage_gain = value / 100
        end

        rom.ImGui.Text("Global dodge hard cap. This gets reduced by 1% after each region.")

        value, selected = rom.ImGui.SliderInt("###globaldcap", config.endless.dodge_cap * 100, 1, 100, "%d%%")
        if selected then
            config.endless.dodge_cap = value / 100
        end
    end

    if not game.IsEmpty(ImguiPluginMap) then
        rom.ImGui.Separator()
        rom.ImGui.Text("Plugins:")
        for pluginKey, drawFunc in pairs(ImguiPluginMap) do
            if rom.ImGui.CollapsingHeader(pluginKey) then
                drawFunc()
            end
        end
    end
end

ImguiPluginMap = ImguiPluginMap or {}

public.RegisterPluginImGui = function (drawFunc, pluginKey)
    ImguiPluginMap[pluginKey] = drawFunc
end