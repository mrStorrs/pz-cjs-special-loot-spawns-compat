SpecialLootSpawns = SpecialLootSpawns or {}

local FIRST_AID_KIT_ITEMS = {
    "Base.Bandage",
    "Base.Bandage",
    "Base.AlcoholWipes",
    "Base.Pills",
}

local FIRST_AID_KIT_PRO_ITEMS = {
    "Base.Bandage",
    "Base.Bandage",
    "Base.AlcoholWipes",
    "Base.Disinfectant",
    "Base.SutureNeedle",
    "Base.Tweezers",
}

local function callItemCodeOnCreate(handlerName, item)
    local handler = ItemCodeOnCreate and ItemCodeOnCreate[handlerName]
    if type(handler) == "function" then
        return handler(item)
    end
    return nil
end

local function defineLegacyCallback(callbackName, handlerName)
    if type(SpecialLootSpawns[callbackName]) == "function" then
        return
    end

    SpecialLootSpawns[callbackName] = function(item)
        if handlerName then
            return callItemCodeOnCreate(handlerName, item)
        end
        return nil
    end
end

local function getContainedItemContainer(item)
    if item and item.getItemContainer then
        return item:getItemContainer()
    end
    return nil
end

local function addFallbackItems(container, itemTypes)
    if not container or not container.AddItem then
        return nil
    end

    for _, itemType in ipairs(itemTypes) do
        pcall(function()
            container:AddItem(itemType)
        end)
    end

    return true
end

local function fillFirstAidKit(item, itemTypes)
    return addFallbackItems(getContainedItemContainer(item), itemTypes)
end

local function defineFirstAidCallback(callbackName, itemTypes)
    if type(SpecialLootSpawns[callbackName]) == "function" then
        return
    end

    SpecialLootSpawns[callbackName] = function(item)
        return fillFirstAidKit(item, itemTypes)
    end
end

local function defineLegacyAlias(callbackName, targetName, mode)
    if type(SpecialLootSpawns[callbackName]) == "function" then
        return
    end

    SpecialLootSpawns[callbackName] = function(item)
        local target = SpecialLootSpawns[targetName]
        if type(target) == "function" then
            return target(item, mode)
        end
        return nil
    end
end

defineLegacyCallback("OnCreateGasMask", "onCreateGasMask")
defineLegacyCallback("OnCreateSodaCan", "onCreateSodaCan")
defineLegacyCallback("OnCreateWaterBottle", "onCreateWaterBottle")
defineLegacyCallback("OnCreateHobbyMagazine", "onCreateHobbyMagazine")
defineLegacyCallback("OnCreateRecipeMagazine", "onCreateRecipeMagazine")

defineFirstAidCallback("FirstAidKit_New", FIRST_AID_KIT_ITEMS)
defineFirstAidCallback("FirstAidKit_NewPro", FIRST_AID_KIT_PRO_ITEMS)
defineLegacyAlias("FirstAidKit_New;AlwaysHasStuff", "FirstAidKit_New", "AlwaysHasStuff")
