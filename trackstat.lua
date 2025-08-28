-- ⚡ Script gửi Webhook Discord cho Blox Fruits
-- Made by bduy2002

--// Services
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local data = plr:WaitForChild("Data")

--// Config (GIỮ WEBHOOK CỦA BẠN)
local webhookUrl = "your webhook"
local delay = 30 -- nên >= 5s để tránh rate-limit
local avatarImg = "https://i.imgur.com/7t5xF87.jpeg"  -- thumbnail & avatar
local bannerImg = "https://i.imgur.com/qE2a2dJ.png"   -- banner to (có thể đổi)

-- ========== Helpers ==========
local function FormatNumber(n)
    local s = tostring(n)
    local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
    return left .. (num:reverse():gsub("(%d%d%d)","%1."):reverse()):gsub("^%.","") .. right
end

local function GetTimeHCM()
    local localNow = os.time()
    local offsetLocalVsUTC = os.difftime(localNow, os.time(os.date("!*t")))
    local utc = localNow - offsetLocalVsUTC
    local hcm = utc + 7 * 60 * 60
    return os.date("!%H:%M:%S %d/%m/%Y", hcm)
end

local function HttpRequest(payload)
    local body = HttpService:JSONEncode(payload)
    local req = (syn and syn.request) or request or http_request
    if req then
        req({
            Url = webhookUrl,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
    else
        warn("❌ Executor không hỗ trợ HTTP request")
    end
end

-- ========== Game info fetchers ==========
local function HasItem(item)
    for _, v in pairs(game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getInventory")) do
        if v.Name == item then
            return true
        end
    end
    return false
end

local function GetMeleeList()
    local all = {"Superhuman","DeathStep","SharkmanKarate","ElectricClaw","DragonTalon","GodHuman","SanguineArt"}
    local owned = {}
    for _, name in pairs(all) do
        if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Buy" .. name, true) == 1 then
            table.insert(owned, name)
        end
    end
    if #owned > 0 then
        return table.concat(owned, ", ")
    else
        return "Không có"
    end
end

local function GetRaceVersion()
    local race = data.Race.Value
    local skillsV3 = {
        Human = "Last Resort",
        Mink = "Agility",
        Fishman = "Water Body",
        Skypiea = "Heavenly Blood",
        Ghoul = "Heightened Senses",
        Cyborg = "Energy Core"
    }
    if skillsV3[race] and (plr.Backpack:FindFirstChild(skillsV3[race]) or plr.Character:FindFirstChild(skillsV3[race])) then
        return race .. " V3"
    elseif data.Race:FindFirstChild("Evolved") then
        return race .. " V2"
    else
        return race .. " V1"
    end
end

local function GetFruit()
    if data.DevilFruit.Value ~= "" then
        return data.DevilFruit.Value
    else
        return "Không có"
    end
end

local function GetAwakenedSkills()
    local fruit = data.DevilFruit.Value
    local valid = {
        ["Buddha-Buddha"]=true, ["Magma-Magma"]=true, ["Dark-Dark"]=true, ["Dough-Dough"]=true,
        ["Phoenix-Phoenix"]=true, ["Flame-Flame"]=true, ["Quake-Quake"]=true, ["Ice-Ice"]=true,
        ["Rumble-Rumble"]=true, ["Light-Light"]=true, ["Sand-Sand"]=true, ["Spider-Spider"]=true
    }
    if not valid[fruit] then
        return "Không hỗ trợ"
    end
    local skills = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getAwakenedAbilities")
    local result = {}
    for _, s in pairs(skills) do
        if s.Awakened then
            table.insert(result, s.Key)
        end
    end
    if #result > 0 then
        return table.concat(result, ", ")
    else
        return "Chưa awaken"
    end
end

local function FormatItemList(list)
    local out = {}
    for _, item in ipairs(list) do
        table.insert(out, (HasItem(item) and "✅" or "❌") .. " " .. item)
    end
    return table.concat(out, "\n")
end

-- ========== Lists to check ==========
local accessories = {"Dark Coat", "Ghoul Mask", "Swan Glasses", "Pale Scarf", "Valkyrie Helm"}
local swords      = {"Cursed Dual Katana", "Tushita", "Yama", "Shisui", "Saber"}
local guns        = {"Soul Guitar", "Kabucha", "Bizarre Rifle"}
local fruits      = {"Leopard-Leopard", "Dough-Dough", "Dragon-Dragon", "Venom-Venom"}
local mats        = {"Mirror Fractal", "Dragon Scale", "Bones", "Dark Fragment"}

-- ========== Loop send ==========
while task.wait(delay) do
    local embed = {
        title = "✨ TRACKSTAT USER : " .. plr.Name,
        color = tonumber("0xFFD700"),
        fields = {
            { name = "Level",        value = tostring(data.Level.Value),              inline = true  },
            { name = "Beli",         value = FormatNumber(data.Beli.Value),           inline = true  },
            { name = "Fragments",    value = FormatNumber(data.Fragments.Value),      inline = true  },
            { name = "Race",         value = GetRaceVersion(),                        inline = true  },
            { name = "Melee",        value = GetMeleeList(),                          inline = false },
            { name = "Trái",         value = GetFruit(),                              inline = true  },
            { name = "Awakened",     value = GetAwakenedSkills(),                     inline = false },
            { name = "Phụ kiện",     value = FormatItemList(accessories),             inline = true  },
            { name = "Kiếm",         value = FormatItemList(swords),                  inline = true  },
            { name = "Súng",         value = FormatItemList(guns),                    inline = true  },
            { name = "Trái hiếm",    value = FormatItemList(fruits),                  inline = true  },
            { name = "Nguyên liệu",  value = FormatItemList(mats),                    inline = true  }
        },
        footer = { text = "⏰ " .. GetTimeHCM() },
        thumbnail = { url = avatarImg },
        image = { url = bannerImg }
    }

    local payload = {
        username = "TRACKSTAT DISCORD WEBHOOK",
        avatar_url = avatarImg,
        embeds = { embed }
    }

    HttpRequest(payload)
end