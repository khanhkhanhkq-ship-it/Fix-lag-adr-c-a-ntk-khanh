local Settings = {
    BrightMap = true,        -- Bản đồ sáng rõ tươi tắn như ảnh
    RemoveSky = true,        -- Xóa sạch bầu trời & mây
    SmoothPlastic = true,    -- Biến mặt đất & khối chiêu thành nhựa bóng mịn
    NoMapTextures = true,    -- Xóa vân cỏ, đá, gạch trên bản đồ
    RemoveAllEffects = true, -- Xóa sạch hạt lửa, khói, tia sáng (giữ nguyên hình khối chiêu)
    RemoveDebris = true      -- Xóa mảnh đá vụn nhỏ văng ra khi nổ chiêu
}

local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

-- 1. Chỉnh ánh sáng bản đồ tươi sáng và xóa bầu trời
if Settings.BrightMap then
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 100000
    Lighting.FogStart = 100000
    Lighting.Brightness = 2.4
    Lighting.ClockTime = 14
    Lighting.Ambient = Color3.fromRGB(165, 165, 165)
    Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
    Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
    Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)

    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("BlurEffect") or effect:IsA("DepthOfFieldEffect") or effect:IsA("Atmosphere") or effect:IsA("Clouds") or effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect") then
            effect.Enabled = false
        end
    end
end

-- Xóa bầu trời trong Lighting
if Settings.RemoveSky then
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") or obj:IsA("Clouds") then
            obj:Destroy()
        end
    end
end

-- 2. Làm phẳng mặt nước thành màu xanh trơn mịn
local terrain = workspace:FindFirstChildOfClass("Terrain")
if terrain then
    terrain.WaterWaveSize = 0
    terrain.WaterWaveSpeed = 0
    terrain.WaterReflectance = 0
    terrain.WaterTransparency = 0.2
end

-- Hàm kiểm tra đối tượng thuộc nhân vật, trang phục hoặc vũ khí cầm tay
local function IsCharacterOrTool(obj)
    if obj:IsA("Accessory") or obj:FindFirstAncestorOfClass("Accessory") or obj:FindFirstAncestorOfClass("Tool") then
        return true
    end
    local model = obj:FindFirstAncestorOfClass("Model")
    return model and model:FindFirstChildOfClass("Humanoid") ~= nil
end

-- Hàm nhận diện các khối 3D cấu thành hình dạng chiêu thức
local function IsSkillShape(obj)
    local basePart = obj:IsA("BasePart") and obj or obj:FindFirstAncestorOfClass("BasePart")
    if basePart and not basePart.Anchored and not IsCharacterOrTool(obj) then
        return true
    end
    local current = obj
    for _ = 1, 4 do
        if not current or current == workspace then break end
        local name = string.lower(current.Name)
        if string.find(name, "effect") or string.find(name, "fx") or string.find(name, "skill") 
            or string.find(name, "godhuman") or string.find(name, "trident") or string.find(name, "dragon") 
            or string.find(name, "hit") or string.find(name, "slash") or string.find(name, "wave") or string.find(name, "beam") then
            return true
        end
        current = current.Parent
    end
    return false
end

-- Danh sách các hiệu ứng hạt & tia sáng gây lag cần xóa sạch
local EffectsToDestroy = {
    ["ParticleEmitter"] = true, -- Hạt lửa, khói, bụi, năng lượng
    ["Beam"] = true,            -- Tia sáng, tia laser nối dài
    ["Trail"] = true,           -- Vệt mờ kéo dài
    ["Fire"] = true,            -- Lửa 2D
    ["Smoke"] = true,           -- Khói 2D
    ["Sparkles"] = true,        -- Tia lửa lấp lánh
    ["Explosion"] = true,       -- Vụ nổ mặc định
    ["Highlight"] = true,       -- Viền phát sáng
    ["PointLight"] = true,      -- Đèn phát sáng theo chiêu
    ["SpotLight"] = true,
    ["SurfaceLight"] = true
}

-- 3. Hàm xử lý tối ưu từng đối tượng
local function OptimizeObject(obj)
    pcall(function()
        -- Xóa bầu trời nếu xuất hiện thêm
        if Settings.RemoveSky and (obj:IsA("Sky") or obj:IsA("Clouds")) then
            obj:Destroy()
            return
        end

        -- XÓA SẠCH hạt hiệu ứng, tia sáng, lửa, khói (giữ lại khối 3D của chiêu)
        if Settings.RemoveAllEffects and EffectsToDestroy[obj.ClassName] then
            if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Highlight") or obj:IsA("Light") then
                obj.Enabled = false
            end
            obj:Destroy()
            return
        end

        local isWearable = IsCharacterOrTool(obj)
        local isSkill = IsSkillShape(obj)

        -- Xóa vân cỏ/gạch/đá trên bản đồ (chừa lại trang phục và hình khối chiêu)
        if Settings.NoMapTextures and not isWearable and not isSkill then
            if obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
                obj:Destroy()
                return
            end
            if obj:IsA("Decal") and not obj:FindFirstAncestorOfClass("SurfaceGui") then
                obj:Destroy()
                return
            end
        end

        -- Xử lý khối vật thể (Mặt đất + Hình khối 3D của chiêu thức)
        if obj:IsA("BasePart") then
            -- Xóa mảnh đá vụn quá nhỏ văng ra khi nổ chiêu, giữ lại khối chính của chiêu
            if Settings.RemoveDebris and not isWearable then
                if obj.Size.Magnitude < 1.2 and not obj.Anchored then
                    obj:Destroy()
                    return
                end
            end

            -- Biến cả bản đồ lẫn khối hình dạng chiêu thức thành nhựa bóng (SmoothPlastic)
            if Settings.SmoothPlastic then
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
                obj.Reflectance = 0
            end

            -- Giữ nguyên hình dạng 3D của chiêu thức (MeshPart) và trang phục, chỉ xóa vân trên bản đồ
            if Settings.NoMapTextures and not isWearable and not isSkill and obj:IsA("MeshPart") then
                obj.TextureID = ""
            end
        elseif Settings.NoMapTextures and not isWearable and not isSkill and obj:IsA("SpecialMesh") then
            obj.TextureID = ""
        end
    end)
end

-- 4. Quét toàn bộ bản đồ (chia nhỏ nhịp xử lý để Arceus X không bị đơ máy)
local descendants = workspace:GetDescendants()
for i, obj in ipairs(descendants) do
    OptimizeObject(obj)
    if i % 500 == 0 then
        task.wait()
    end
end

-- 5. Tự động áp dụng ngay lập tức khi tung chiêu mới
workspace.DescendantAdded:Connect(function(obj)
    OptimizeObject(obj)
end)

Lighting.ChildAdded:Connect(function(obj)
    if Settings.RemoveSky and (obj:IsA("Sky") or obj:IsA("Clouds")) then
        obj:Destroy()
    end
end)

-- 6. Thông báo kích hoạt thành công
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Clean Skill Shapes FPS",
        Text = "Đã xóa hạt/tia sáng & giữ khung chiêu nhựa bóng!",
        Duration = 5
    })
end)

print("✓ Clean Skill Shapes + No Particles/Beams + No Sky Enabled")
