local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- Xóa menu cũ nếu lỡ bấm chạy nhiều lần
pcall(function()
    if CoreGui:FindFirstChild("MenuFixLagVN") then
        CoreGui.MenuFixLagVN:Destroy()
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg and pg:FindFirstChild("MenuFixLagVN") then
        pg.MenuFixLagVN:Destroy()
    end
end)

-- ==========================================
-- TRẠNG THÁI CÁC CHẾ ĐỘ
-- ==========================================
local TrangThai = {
    TuDongDon = false,
    BanDoSang = false,
    XoaBauTroi = false,
    NhuaBong = false,
    XoaHieuUng = false
}

local DangChay = true

-- ==========================================
-- NHẬN BIẾT TRANG PHỤC (KHÔNG ĐỘNG VÀO)
-- ==========================================
local TenBoPhan = {
    ["Head"] = true, ["Torso"] = true, ["HumanoidRootPart"] = true,
    ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
    ["UpperTorso"] = true, ["LowerTorso"] = true,
    ["LeftUpperArm"] = true, ["LeftLowerArm"] = true, ["LeftHand"] = true,
    ["RightUpperArm"] = true, ["RightLowerArm"] = true, ["RightHand"] = true,
    ["LeftUpperLeg"] = true, ["LeftLowerLeg"] = true, ["LeftFoot"] = true,
    ["RightUpperLeg"] = true, ["RightLowerLeg"] = true, ["RightFoot"] = true
}

-- Trang phục = phụ kiện, quần áo, màu da, vũ khí cầm tay, và các bộ phận cơ thể của nhân vật.
-- Các phần khác gắn vào nhân vật (aura, kiếm khí, chiêu...) KHÔNG tính là trang phục.
local function LaTrangPhuc(obj)
    if obj:IsA("Accessory") or obj:IsA("Clothing") or obj:IsA("ShirtGraphic")
        or obj:IsA("CharacterMesh") or obj:IsA("BodyColors") or obj:IsA("Humanoid") then
        return true
    end
    if obj:FindFirstAncestorOfClass("Accessory") or obj:FindFirstAncestorOfClass("Tool") then
        return true
    end
    local model = obj:FindFirstAncestorOfClass("Model")
    if not model or not model:FindFirstChildOfClass("Humanoid") then
        return false
    end
    local node = obj
    while node and node.Parent ~= model do
        node = node.Parent
    end
    return node ~= nil and TenBoPhan[node.Name] == true
end

-- ==========================================
-- HÀM XỬ LÝ TỐI ƯU ĐỒ HỌA
-- ==========================================
local HieuUngCanXoa = {
    ["ParticleEmitter"] = true, ["Beam"] = true, ["Trail"] = true,
    ["Fire"] = true, ["Smoke"] = true, ["Sparkles"] = true,
    ["Explosion"] = true, ["Highlight"] = true,
    ["PointLight"] = true, ["SpotLight"] = true, ["SurfaceLight"] = true
}

local function ToMauDiaHinh()
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if not terrain then return end
    pcall(function()
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 0.2
    end)
    pcall(function() terrain.Decoration = false end)
    pcall(function() sethiddenproperty(terrain, "Decoration", false) end)
    -- Màu địa hình tươi sáng như trong ảnh
    local mau = {
        [Enum.Material.Grass] = Color3.fromRGB(86, 196, 110),
        [Enum.Material.LeafyGrass] = Color3.fromRGB(86, 196, 110),
        [Enum.Material.Ground] = Color3.fromRGB(205, 150, 90),
        [Enum.Material.Sand] = Color3.fromRGB(225, 185, 120),
        [Enum.Material.Mud] = Color3.fromRGB(190, 140, 90),
        [Enum.Material.Rock] = Color3.fromRGB(170, 170, 175),
        [Enum.Material.Slate] = Color3.fromRGB(150, 155, 165),
        [Enum.Material.Water] = Color3.fromRGB(70, 170, 235)
    }
    for vatLieu, mauSac in pairs(mau) do
        pcall(function() terrain:SetMaterialColor(vatLieu, mauSac) end)
    end
end

local function BatBanDoSang()
    if not TrangThai.BanDoSang then return end
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 100000
    Lighting.FogStart = 100000
    Lighting.Brightness = 2.6
    Lighting.ClockTime = 14
    Lighting.Ambient = Color3.fromRGB(170, 170, 170)
    Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
    Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
    Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
    pcall(function() Lighting.ExposureCompensation = 0.2 end)
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("BlurEffect") or effect:IsA("DepthOfFieldEffect") or effect:IsA("Atmosphere")
            or effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect") or effect:IsA("ColorCorrectionEffect") then
            effect.Enabled = false
        end
    end
    ToMauDiaHinh()
end

local function BatXoaBauTroi()
    if not TrangThai.XoaBauTroi then return end
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") or obj:IsA("Clouds") then
            obj:Destroy()
        end
    end
end

local function XuLyVatThe(obj)
    pcall(function()
        if obj:IsA("Terrain") then return end

        if TrangThai.XoaBauTroi and (obj:IsA("Sky") or obj:IsA("Clouds")) then
            obj:Destroy()
            return
        end

        -- Trang phục người chơi: không xóa, không đổi
        if LaTrangPhuc(obj) then return end

        -- Xóa hiệu ứng chi tiết của chiêu (hạt, tia, vệt, lửa, khói, sáng...)
        if TrangThai.XoaHieuUng and HieuUngCanXoa[obj.ClassName] then
            obj:Destroy()
            return
        end

        -- Biến mọi thứ còn lại (địa hình + thân 3D của chiêu) thành nhựa bóng
        if TrangThai.NhuaBong then
            if obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
                obj:Destroy()
                return
            end
            if obj:IsA("Decal") and not obj:FindFirstAncestorOfClass("SurfaceGui") then
                obj:Destroy()
                return
            end
        end

        if obj:IsA("BasePart") then
            -- Xóa các mảnh vụn nhỏ (hạt rơi, tia lửa dạng part), giữ thân chiêu
            if TrangThai.XoaHieuUng and not obj.Anchored and obj.Size.Magnitude < 0.8 and not obj.CanCollide then
                obj:Destroy()
                return
            end

            if TrangThai.NhuaBong then
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
                obj.Reflectance = 0
                if obj:IsA("MeshPart") then
                    obj.TextureID = ""
                end
            end
        elseif TrangThai.NhuaBong and obj:IsA("SpecialMesh") then
            obj.TextureID = ""
        end
    end)
end

local DangQuet = false
local function QuetToanBoBanDo()
    BatBanDoSang()
    BatXoaBauTroi()

    if TrangThai.NhuaBong then
        ToMauDiaHinh()
    end

    if DangQuet then return end
    DangQuet = true
    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for i, obj in ipairs(descendants) do
            XuLyVatThe(obj)
            if i % 500 == 0 then
                task.wait()
            end
        end
        DangQuet = false
    end)
end

local KetNoi1 = workspace.DescendantAdded:Connect(function(obj)
    if TrangThai.TuDongDon or TrangThai.XoaHieuUng or TrangThai.NhuaBong then
        task.defer(XuLyVatThe, obj) -- đợi vật thể gắn xong cha rồi mới xử lý
    end
end)

local KetNoi2 = Lighting.ChildAdded:Connect(function(obj)
    if TrangThai.XoaBauTroi and (obj:IsA("Sky") or obj:IsA("Clouds")) then
        obj:Destroy()
    end
end)

-- Giữ ánh sáng sáng liên tục (game hay tự đổi ngày/đêm), tự động dọn mỗi 15 giây
task.spawn(function()
    local dem = 0
    while DangChay do
        task.wait(1)
        if not DangChay then break end
        if TrangThai.BanDoSang then
            BatBanDoSang()
        end
        dem = dem + 1
        if dem >= 15 then
            dem = 0
            if TrangThai.TuDongDon then
                QuetToanBoBanDo()
            end
        end
    end
end)

-- ==========================================
-- TẠO GIAO DIỆN MENU TIẾNG VIỆT
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MenuFixLagVN"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ok = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ok then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local KhungChinh = Instance.new("Frame")
KhungChinh.Name = "KhungChinh"
KhungChinh.Size = UDim2.new(0, 230, 0, 310)
KhungChinh.Position = UDim2.new(0.5, -115, 0.25, 0)
KhungChinh.BackgroundColor3 = Color3.fromRGB(24, 26, 33)
KhungChinh.BorderSizePixel = 0
KhungChinh.Active = true
KhungChinh.Draggable = true
KhungChinh.Parent = ScreenGui

local BoGocChinh = Instance.new("UICorner")
BoGocChinh.CornerRadius = UDim.new(0, 10)
BoGocChinh.Parent = KhungChinh

local ThanhTieuDe = Instance.new("Frame")
ThanhTieuDe.Size = UDim2.new(1, 0, 0, 36)
ThanhTieuDe.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
ThanhTieuDe.BorderSizePixel = 0
ThanhTieuDe.Parent = KhungChinh

local BoGocTieuDe = Instance.new("UICorner")
BoGocTieuDe.CornerRadius = UDim.new(0, 10)
BoGocTieuDe.Parent = ThanhTieuDe

local TieuDe = Instance.new("TextLabel")
TieuDe.Size = UDim2.new(1, -80, 1, 0)
TieuDe.Position = UDim2.new(0, 10, 0, 0)
TieuDe.BackgroundTransparency = 1
TieuDe.Text = "⚡ GIẢM LAG NHỰA BÓNG"
TieuDe.TextColor3 = Color3.fromRGB(255, 255, 255)
TieuDe.TextSize = 13
TieuDe.Font = Enum.Font.GothamBold
TieuDe.TextXAlignment = Enum.TextXAlignment.Left
TieuDe.Parent = ThanhTieuDe

local NutThuGon = Instance.new("TextButton")
NutThuGon.Size = UDim2.new(0, 28, 0, 24)
NutThuGon.Position = UDim2.new(1, -64, 0, 6)
NutThuGon.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
NutThuGon.Text = "—"
NutThuGon.TextColor3 = Color3.fromRGB(255, 255, 255)
NutThuGon.TextSize = 14
NutThuGon.Font = Enum.Font.GothamBold
NutThuGon.Parent = ThanhTieuDe

local BoGocThuGon = Instance.new("UICorner")
BoGocThuGon.CornerRadius = UDim.new(0, 6)
BoGocThuGon.Parent = NutThuGon

local NutDong = Instance.new("TextButton")
NutDong.Size = UDim2.new(0, 28, 0, 24)
NutDong.Position = UDim2.new(1, -32, 0, 6)
NutDong.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
NutDong.Text = "X"
NutDong.TextColor3 = Color3.fromRGB(255, 255, 255)
NutDong.TextSize = 13
NutDong.Font = Enum.Font.GothamBold
NutDong.Parent = ThanhTieuDe

local BoGocDong = Instance.new("UICorner")
BoGocDong.CornerRadius = UDim.new(0, 6)
BoGocDong.Parent = NutDong

local NutMoMenu = Instance.new("TextButton")
NutMoMenu.Size = UDim2.new(0, 48, 0, 48)
NutMoMenu.Position = UDim2.new(0, 15, 0.3, 0)
NutMoMenu.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
NutMoMenu.Text = "MỞ"
NutMoMenu.TextColor3 = Color3.fromRGB(255, 255, 255)
NutMoMenu.TextSize = 13
NutMoMenu.Font = Enum.Font.GothamBold
NutMoMenu.Visible = false
NutMoMenu.Active = true
NutMoMenu.Draggable = true
NutMoMenu.Parent = ScreenGui

local BoGocNutMo = Instance.new("UICorner")
BoGocNutMo.CornerRadius = UDim.new(1, 0)
BoGocNutMo.Parent = NutMoMenu

NutThuGon.MouseButton1Click:Connect(function()
    KhungChinh.Visible = false
    NutMoMenu.Visible = true
end)

NutMoMenu.MouseButton1Click:Connect(function()
    NutMoMenu.Visible = false
    KhungChinh.Visible = true
end)

NutDong.MouseButton1Click:Connect(function()
    DangChay = false
    for khoa in pairs(TrangThai) do
        TrangThai[khoa] = false
    end
    KetNoi1:Disconnect()
    KetNoi2:Disconnect()
    ScreenGui:Destroy()
end)

local DanhSachNut = Instance.new("Frame")
DanhSachNut.Size = UDim2.new(1, -16, 1, -72)
DanhSachNut.Position = UDim2.new(0, 8, 0, 42)
DanhSachNut.BackgroundTransparency = 1
DanhSachNut.Parent = KhungChinh

local BoCucDanhSach = Instance.new("UIListLayout")
BoCucDanhSach.Padding = UDim.new(0, 6)
BoCucDanhSach.SortOrder = Enum.SortOrder.LayoutOrder
BoCucDanhSach.Parent = DanhSachNut

local CacHamCapNhat = {}
local ThuTu = 0

local function TaoNutCongTac(tenNut, nhanHienThi, khoaTrangThai, hamKhiBam)
    ThuTu = ThuTu + 1

    local Nut = Instance.new("TextButton")
    Nut.Name = tenNut
    Nut.LayoutOrder = ThuTu
    Nut.Size = UDim2.new(1, 0, 0, 34)
    Nut.BackgroundColor3 = Color3.fromRGB(42, 46, 58)
    Nut.Text = nhanHienThi .. ": TẮT"
    Nut.TextColor3 = Color3.fromRGB(210, 210, 210)
    Nut.TextSize = 12
    Nut.Font = Enum.Font.GothamSemibold
    Nut.Parent = DanhSachNut

    local BoGocNut = Instance.new("UICorner")
    BoGocNut.CornerRadius = UDim.new(0, 7)
    BoGocNut.Parent = Nut

    local function CapNhatGiaoDien()
        if TrangThai[khoaTrangThai] then
            Nut.BackgroundColor3 = Color3.fromRGB(34, 166, 95)
            Nut.TextColor3 = Color3.fromRGB(255, 255, 255)
            Nut.Text = nhanHienThi .. ": BẬT"
        else
            Nut.BackgroundColor3 = Color3.fromRGB(42, 46, 58)
            Nut.TextColor3 = Color3.fromRGB(210, 210, 210)
            Nut.Text = nhanHienThi .. ": TẮT"
        end
    end

    CacHamCapNhat[khoaTrangThai] = CapNhatGiaoDien

    Nut.MouseButton1Click:Connect(function()
        TrangThai[khoaTrangThai] = not TrangThai[khoaTrangThai]
        CapNhatGiaoDien()
        if hamKhiBam then
            hamKhiBam(TrangThai[khoaTrangThai])
        end
    end)

    return Nut
end

local function Quet(bat)
    if bat then QuetToanBoBanDo() end
end

TaoNutCongTac("TuDongDon", "Tự động dọn", "TuDongDon", Quet)
TaoNutCongTac("BanDoSang", "Bản đồ sáng", "BanDoSang", Quet)
TaoNutCongTac("XoaBauTroi", "Xóa bầu trời", "XoaBauTroi", Quet)
TaoNutCongTac("NhuaBong", "Nhựa bóng", "NhuaBong", Quet)
TaoNutCongTac("XoaHieuUng", "Xóa hiệu ứng", "XoaHieuUng", Quet)

-- Nút chế độ nhanh: địa hình + chiêu nhựa bóng, bỏ hiệu ứng chi tiết, bản đồ sáng, giữ bầu trời
local NutNhua3D = Instance.new("TextButton")
NutNhua3D.LayoutOrder = 100
NutNhua3D.Size = UDim2.new(1, 0, 0, 34)
NutNhua3D.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
NutNhua3D.Text = "CHẾ ĐỘ NHỰA 3D"
NutNhua3D.TextColor3 = Color3.fromRGB(255, 255, 255)
NutNhua3D.TextSize = 12
NutNhua3D.Font = Enum.Font.GothamBold
NutNhua3D.Parent = DanhSachNut

local BoGocNhua3D = Instance.new("UICorner")
BoGocNhua3D.CornerRadius = UDim.new(0, 7)
BoGocNhua3D.Parent = NutNhua3D

NutNhua3D.MouseButton1Click:Connect(function()
    TrangThai.TuDongDon = true
    TrangThai.BanDoSang = true
    TrangThai.NhuaBong = true
    TrangThai.XoaHieuUng = true
    for _, capNhat in pairs(CacHamCapNhat) do
        capNhat()
    end
    QuetToanBoBanDo()
end)

-- Đồng hồ FPS
local NhanFPS = Instance.new("TextLabel")
NhanFPS.Size = UDim2.new(1, -16, 0, 22)
NhanFPS.Position = UDim2.new(0, 8, 1, -26)
NhanFPS.BackgroundTransparency = 1
NhanFPS.Text = "FPS: ..."
NhanFPS.TextColor3 = Color3.fromRGB(150, 220, 170)
NhanFPS.TextSize = 12
NhanFPS.Font = Enum.Font.GothamSemibold
NhanFPS.TextXAlignment = Enum.TextXAlignment.Left
NhanFPS.Parent = KhungChinh

do
    local soKhung = 0
    local moc = os.clock()
    local ketNoi
    ketNoi = RunService.RenderStepped:Connect(function()
        if not DangChay then
            ketNoi:Disconnect()
            return
        end
        soKhung = soKhung + 1
        local bayGio = os.clock()
        if bayGio - moc >= 1 then
            NhanFPS.Text = "FPS: " .. math.floor(soKhung / (bayGio - moc))
            soKhung = 0
            moc = bayGio
        end
    end)
end
