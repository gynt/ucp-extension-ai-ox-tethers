local aiRequiresOxTethers = require("dynamic")
local parameters = require("dynamic.parameters")
local getAICValue = parameters.getAICValue

local registerAICValues = function(dynamicReady, initialReady)
    for k in pairs(parameters.aicFields) do
        local initialField = k == "AIOxTethers_DisableInitialOxTether"
        if (initialField and initialReady) or (not initialField and dynamicReady) then
            -- every AI holds the launcher value when this runs; a reset restores it
            local v = getAICValue(1, k)
            modules.aicloader:setAdditionalAICValue(
                k,
                -- set
                function(aiType, aicValue)
                    if aicValue == nil then return getAICValue(aiType, k) end
                    if type(aicValue) ~= "number" then
                        log(ERROR,
                            string.format("Cannot set AIC '%s', invalid value: %s", k,
                                tostring(aicValue)))
                    else
                        log(VERBOSE,
                            string.format("Setting %s for ai #%s to value '%s'", k, aiType,
                                tostring(aicValue)))
                        aiRequiresOxTethers.setOxTetherParameter(aiType, k, aicValue)
                    end
                end,
                -- reset
                function(aiType)
                    log(VERBOSE,
                        string.format("Resetting %s for ai #%s to value '%s'", k, aiType,
                            tostring(v)))
                    aiRequiresOxTethers.setOxTetherParameter(aiType, k, v)
                end
            )
        end
    end
end

return {
  registerAICValues = registerAICValues,
}