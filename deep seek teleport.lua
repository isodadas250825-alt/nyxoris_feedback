--=====================================================================================
-- MOON ENGINE v3.0 - ULTRA EDITION
-- Creator: destroyerr1558 | Telegram: @destroyerr1558
-- ESP gelistirildi + TÜM abartılı özellikler
-- Syntax Guaranteed | No Bypass | Pure Features
--=====================================================================================

local BRPlayerCharacterBase = {
    ServerRPC = {},
    ClientRPC = {},
    MulticastRPC = {},
    LuaEventContainer = {}
}

BRPlayerCharacterBase.ServerRPC.ServerRPC_NearDeathGiveupRescue = { Reliable = true, Params = {} }
BRPlayerCharacterBase.ServerRPC.ServerRPC_CarryDeadBox = { Reliable = true, Params = { UEnums.EPropertyClass.Object } }
BRPlayerCharacterBase.ServerRPC.RPC_Server_GmPlayAction = { Reliable = true, Params = { UEnums.EPropertyClass.Int } }
BRPlayerCharacterBase.MulticastRPC.MulticastRPC_GmPlayAction = { Reliable = true, Params = { UEnums.EPropertyClass.Int } }
BRPlayerCharacterBase.ClientRPC.RPC_Client_SetShouldCheckPassWall = { Reliable = true, Params = { UEnums.EPropertyClass.Bool } }

local ENetRole = import("ENetRole")
local EPawnState = import("EPawnState")
local ESpecialMovementType = import("ESpecialMovementType")
local ESpiderSwingMoveState = import("ESpiderSwingMoveState")
local ESurviveWeaponPropSlot = import("ESurviveWeaponPropSlot")
local EParachuteState = import("EParachuteState")
local EMovementMode = import("EMovementMode")
local EStateType = import("EStateType")
local ESTEPoseState = import("ESTEPoseState")
local EGameModeType = import("EGameModeType")
local STExtraGameStateBase = import("STExtraGameStateBase")
local UKismetSystemLibrary = import("KismetSystemLibrary")
local USTExtraBlueprintFunctionLibrary = import("STExtraBlueprintFunctionLibrary")
local GameplayData = require("GameLua.GameCore.Data.GameplayData")
local GamePlayTools = require("GameLua.Mod.BaseMod.Common.GamePlayTools")
local MatchModeIds = require("GameLua.Mod.BaseMod.GamePlay.Config.MatchModeIdsConfig")

--=====================================================================================
-- CONFIG
--=====================================================================================
_G.MoonConfig = _G.MoonConfig or {
    ESP_Enable = false, ESP_Box = false, ESP_Name = false, ESP_Distance = false,
    ESP_HP = false, ESP_Team = false, ESP_Weapon = false, ESP_Skeleton = false,
    ESP_Line = false, ESP_Count = false, ESP_Outline = false, ESP_MaxDistance = 400,
    ESP_Item = false, ESP_Vehicle = false, ESP_Bomb = false, ESP_AimWarning = false,

    Aimbot_Enable = false, Aimbot_FOV = 30, Aimbot_Speed = 40, Aimbot_Bone = 1,
    Aimbot_MaxDistance = 300, Aimbot_VisCheck = false, Aimbot_IgnoreKnock = false,
    Aimbot_IgnoreBot = false, Aimbot_Priority = 1, Aimbot_Prediction = 0,
    Aimbot_RecoilComp = 0, Aimbot_AutoFire = false, Aimbot_Shotgun = false,
    Aimbot_Sniper = false, Aimbot_Scope = false, Aimbot_Hipfire = false,
    Aimbot_Mortar = false, AutoHead_Enable = false, FOVCircle_Enable = false, FOVCircle_Color = 7,

    Weapon_HRecoil = false, Weapon_HRecoilValue = 0.25,
    Weapon_VRecoil = false, Weapon_VRecoilValue = 0.25,
    Weapon_LessShake = false, Weapon_Accuracy = false, Weapon_Crosshair = false,
    Weapon_Glow = false, Weapon_GlowColor = 5, Weapon_GlowThickness = 3,
    XEffect_Enable = false, XEffect_Value = 50,
    MagicBullet_Enable = false, MagicBullet_Head = 1.0, MagicBullet_Body = 1.0, MagicBullet_Legs = 1.0,
    NoRecoil_Enable = false, RapidFire_Enable = false, InstantReload_Enable = false,
    InfiniteAmmo_Enable = false, OneShot_Enable = false, GodMode_Enable = false,

    Fly_Enable = false, Fly_Speed = 800, Fly_UpKey = false, Fly_DownKey = false,
    Fly_Joystick = true, Fly_AutoHover = false, Fly_NoClip = false, Fly_ThroughWall = false,
    Fly_SafeMode = false,
    Speed_Enable = false, Speed_Value = 800,
    SuperJump_Enable = false, SuperJump_Value = 2000,
    AirJump_Enable = false, AirJump_Count = 5,
    Teleport_Enable = false, TeleportDistance = 50,
    NoClip_Enable = false, WallClimb_Enable = false, WaterWalk_Enable = false,
    VehicleFly_Enable = false, VehicleFly_Speed = 2000,
    VehicleSpeed_Enable = false, VehicleSpeed_Value = 3000,
    Shrink_Enable = false, Shrink_Value = 0.7,
    Giant_Enable = false, Giant_Value = 1.5,
    FreezeAll_Enable = false, AutoLoot_Enable = false,
    InstantRevive_Enable = false, AntiKnock_Enable = false,
    Invisible_Enable = false, SilentAim_Enable = false,

    Graphics_RemoveGrass = false, Graphics_RemoveTrees = false, Graphics_RemoveFog = false,
    Graphics_BlackSky = false, Graphics_WhiteBody = false, Graphics_NightVision = false,
    Graphics_ThermalVision = false, Graphics_NoShadow = false, Graphics_LowGravity = false,
    Ipad_Enable = false, Ipad_FOV = 120, Ipad_VehicleFOV = 120, FPS_Unlock165 = false,

    Skin_Enable = false, Skin_Emote = false,
    Skin_M416 = 1, Skin_AKM = 1, Skin_SCAR = 1, Skin_M762 = 1, Skin_AUG = 1,
    Skin_UMP = 1, Skin_UZI = 1, Skin_Groza = 1, Skin_S12K = 1, Skin_DBS = 1,
    Skin_ASM = 1, Skin_QBZ = 1, Skin_Honey = 1, Skin_M16A4 = 1, Skin_ACE32 = 1,
    Skin_Kar98k = 1, Skin_M24 = 1, Skin_AWM = 1,
    Skin_Dacia = 1, Skin_UAZ = 1, Skin_Coupe = 1, Skin_Buggy = 1, Skin_Mirado = 1,
}

_G.MoonState = _G.MoonState or {
    EnemyMarks = {}, LoopToken = 0, GraphicsUnlocked = false,
    PrevGraphicsState = {}, AimTouchVisCache = {},
    MenuShown = false, Watermark = nil, TeleportButton = nil,
    FlyOrig = nil, SpeedOrig = nil, WallClimbOrig = nil,
    AirJumpCount = 0, ESPCanvas = nil, ESPActive = false,
}

local function Valid(obj)
    if not obj then return false end
    if slua and slua.isValid then
        local ok, v = pcall(slua.isValid, obj)
        if not ok or not v then return false end
    end
    return true
end

local function Notify(msg)
    pcall(function()
        local sh = import("ScriptHelperClient")
        if sh and sh.AddOnScreenDebugMessage then
            sh.AddOnScreenDebugMessage("[MOON] " .. tostring(msg), -1, 3.0, {R=1, G=1, B=0, A=1}, {X=1.2, Y=1.2})
        end
    end)
end

--=====================================================================================
-- ESP SYSTEM (Dosya 4'ten AYNEN - PlayerMapMarker)
--=====================================================================================

local PlayerMapMarker = {}

PlayerMapMarker.ESPCanvas = nil
PlayerMapMarker.ESPWidgets = {}
PlayerMapMarker.ESPWidgetPtrs = {}
PlayerMapMarker.SnapLineWidgets = {}
PlayerMapMarker.SkeletonWidgets = {}
PlayerMapMarker._CanvasScaleX = 1.0
PlayerMapMarker._CanvasScaleY = 1.0
PlayerMapMarker._CanvasOffsetX = 0.0
PlayerMapMarker._CanvasOffsetY = 0.0

local RedBoxOverlay = {
    bActive = false, MainContainer = nil, WidgetSlot = nil,
    TextBlockPlayer = nil, TextBlockBot = nil,
    Width = 260, Height = 25, PlayerCount = 0, BotCount = 0,
    FontSize = 14, TextScaleValue = 1.0,
    NumLayers = 50, Red = 0.0, Green = 0.0, Blue = 0.0, LayerAlpha = 0.06,
    _CachedTextPlayer = "", _CachedTextBot = "", _CachedPosVec = nil
}

local SBL = nil; pcall(function() SBL = import("SlateBlueprintLibrary") or import("/Script/UMG.SlateBlueprintLibrary") end)
local WLL = nil; pcall(function() WLL = import("WidgetLayoutLibrary") or import("/Script/UMG.WidgetLayoutLibrary") end)
local KML = nil; pcall(function() KML = import("KismetMathLibrary") end)
local KSL = nil; pcall(function() KSL = import("KismetSystemLibrary") end)
local FVector2D = _G.FVector2D or import("Vector2D")
local FLinearColor = _G.FLinearColor or import("LinearColor")
local FVector = _G.FVector or import("Vector")

local function IsValidObj(obj)
    if obj == nil then return false end
    if slua and slua.isValid then return slua.isValid(obj) end
    return obj ~= nil
end

function PlayerMapMarker.GetGameplayData()
    local ok, GDP = pcall(function() return require("GameLua.GameCore.Data.GameplayData") end)
    if ok and GDP then return GDP end
    return nil
end

function PlayerMapMarker.GetMyPlayerController()
    local GDP = PlayerMapMarker.GetGameplayData()
    if not GDP then return nil end
    local PC = nil
    pcall(function() PC = GDP.GetPlayerController and GDP.GetPlayerController() end)
    if PC and IsValidObj(PC) then return PC end
    return nil
end

function PlayerMapMarker.InitESPCanvas()
    if PlayerMapMarker.ESPCanvas and Game:IsValid(PlayerMapMarker.ESPCanvas) then return true end
    local InGameUITools = nil
    pcall(function() InGameUITools = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools") end)
    if not InGameUITools then return false end
    local MainControlBaseUI = nil
    pcall(function() MainControlBaseUI = InGameUITools.GetMainControlBaseUI() end)
    if not MainControlBaseUI or not Game:IsValid(MainControlBaseUI) then return false end

    local ParentCanvas = nil
    pcall(function()
        if MainControlBaseUI.CanvasPanel_0 and Game:IsValid(MainControlBaseUI.CanvasPanel_0) then ParentCanvas = MainControlBaseUI.CanvasPanel_0
        elseif MainControlBaseUI.CanvasPanel_42 and Game:IsValid(MainControlBaseUI.CanvasPanel_42) then ParentCanvas = MainControlBaseUI.CanvasPanel_42 end
    end)

    if not ParentCanvas then return false end
    PlayerMapMarker.ESPCanvas = ParentCanvas
    return true
end

function PlayerMapMarker.UpdateCanvasTransform(PC)
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return end
    local success = false
    pcall(function()
        if SBL and SBL.AbsoluteToLocal and FVector2D then
            local cg = PlayerMapMarker.ESPCanvas:GetCachedGeometry()
            if cg then
                local pt0 = SBL.AbsoluteToLocal(cg, FVector2D(0, 0))
                local pt1 = SBL.AbsoluteToLocal(cg, FVector2D(100, 100))
                if pt0 and pt1 then
                    PlayerMapMarker._CanvasScaleX = (pt1.X - pt0.X) / 100
                    PlayerMapMarker._CanvasScaleY = (pt1.Y - pt0.Y) / 100
                    PlayerMapMarker._CanvasOffsetX = pt0.X
                    PlayerMapMarker._CanvasOffsetY = pt0.Y
                    success = true
                end
            end
        end
    end)
    if not success then
        PlayerMapMarker._CanvasScaleX = 1.0
        PlayerMapMarker._CanvasScaleY = 1.0
        PlayerMapMarker._CanvasOffsetX = 0
        PlayerMapMarker._CanvasOffsetY = 0
    end
end

function PlayerMapMarker.ScreenPixelToCanvasLocal(PC, ScreenPos)
    if not ScreenPos then return FVector2D and FVector2D(0, 0) or {X=0, Y=0} end
    local sx = PlayerMapMarker._CanvasScaleX or 1.0
    local sy = PlayerMapMarker._CanvasScaleY or 1.0
    local ox = PlayerMapMarker._CanvasOffsetX or 0
    local oy = PlayerMapMarker._CanvasOffsetY or 0
    return FVector2D and FVector2D(ScreenPos.X * sx + ox, ScreenPos.Y * sy + oy) or {X = ScreenPos.X * sx + ox, Y = ScreenPos.Y * sy + oy}
end

function PlayerMapMarker.ProjectWorldToCanvasLocal(PC, WorldLoc)
    if not IsValidObj(PC) or not WorldLoc then return false, FVector2D and FVector2D(0, 0) or {X=0, Y=0} end
    local ScreenPos = FVector2D and FVector2D(0, 0) or {X=0, Y=0}
    local bOK = false
    pcall(function()
        local res = PC:ProjectWorldLocationToScreen(WorldLoc, ScreenPos, true)
        if res == true or res == 1 or (ScreenPos and (ScreenPos.X ~= 0 or ScreenPos.Y ~= 0)) then bOK = true end
    end)
    if not bOK or not ScreenPos or (ScreenPos.X == 0 and ScreenPos.Y == 0) then return false, FVector2D and FVector2D(0, 0) or {X=0, Y=0} end
    return true, PlayerMapMarker.ScreenPixelToCanvasLocal(PC, ScreenPos)
end

function PlayerMapMarker.GetCharacterLocation(Character)
    if not IsValidObj(Character) then return nil end
    local Loc = nil
    pcall(function() if Character.K2_GetActorLocation then Loc = Character:K2_GetActorLocation() end end)
    return Loc
end

function PlayerMapMarker.GetESPLocation(Character)
    if not IsValidObj(Character) then return nil end
    local BoneLoc = PlayerMapMarker.GetCharacterLocation(Character)
    if BoneLoc then
        local h = 85
        pcall(function()
            if Character.bIsCrouched then h = 60 end
            if Character.IsProne and Character:IsProne() then h = 30 end
        end)
        pcall(function() BoneLoc.Z = BoneLoc.Z + h end)
    end
    return BoneLoc
end

function PlayerMapMarker.GetTeamID(Character)
    if not IsValidObj(Character) then return nil end
    local T = nil
    pcall(function() if Character.GetTeamID then T = Character:GetTeamID() end end)
    if not T then pcall(function() if Character.TeamID then T = Character.TeamID end end) end
    return T
end

function PlayerMapMarker.GetPlayerName(Character)
    if not IsValidObj(Character) then return "Unknown" end
    local N = nil
    pcall(function() if Character.GetPlayerNameSafety then N = Character:GetPlayerNameSafety() end end)
    if not N then pcall(function() if Character.PlayerName then N = Character.PlayerName end end) end
    return N or "Unknown"
end

function PlayerMapMarker.IsAlive(Character)
    local bAlive = true
    pcall(function() if Character.IsAlive then bAlive = Character:IsAlive() end end)
    return bAlive
end

function PlayerMapMarker.GetCharacterMesh(Character)
    if not IsValidObj(Character) then return nil end
    local Mesh = nil
    pcall(function() if Character.Mesh and Game:IsValid(Character.Mesh) then Mesh = Character.Mesh end end)
    return Mesh
end

function PlayerMapMarker.CreateSnapLine()
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return nil end
    local Border = nil
    pcall(function() Border = CGame:NewObjectFromPath("/Script/UMG.Border", PlayerMapMarker.ESPCanvas) end)
    if not Border or not slua.isValid(Border) then return nil end
    local color = FLinearColor and FLinearColor(0.0, 1.0, 0.0, 0.8) or {R=0, G=255, B=0, A=200}
    pcall(function() Border:SetBrushColor(color) end)
    pcall(function() Border:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
    pcall(function() Border:SetRenderTransformPivot(FVector2D(0.0, 0.5)) end)
    local Slot = nil
    pcall(function()
        Slot = PlayerMapMarker.ESPCanvas:AddChildToCanvas(Border)
        if Slot then Slot:SetAutoSize(false) Slot:SetZOrder(1) end
    end)
    return { Widget = Border, Slot = Slot }
end

function PlayerMapMarker.GetSnapLineStartPos(PC)
    local screenW, screenH = 0, 0
    local scale = 1.0
    pcall(function()
        if PC and PC.GetViewportSize then
            local vs = FVector2D and FVector2D(0, 0) or {X=0,Y=0}
            PC:GetViewportSize(vs)
            if vs and vs.X and vs.X > 200 then screenW = vs.X screenH = vs.Y end
        end
    end)
    pcall(function()
        if WLL and WLL.GetViewportScale then
            local s = WLL.GetViewportScale(PC)
            if s and type(s) == "number" and s > 0 then scale = s end
        end
    end)
    if screenW <= 200 then screenW = 1920 * scale screenH = 1080 * scale end
    local center = FVector2D and FVector2D(screenW / 2.0, 50 * scale) or {X=screenW/2, Y=50*scale}
    local cp = PlayerMapMarker.ScreenPixelToCanvasLocal(PC, center)
    return cp.X, cp.Y
end

function PlayerMapMarker.UpdateSnapLine(KeyStr, CanvasPos, bOnScreen, fromX, fromY)
    if not _G.MoonConfig.ESP_Line then return end
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return end
    local LineData = PlayerMapMarker.SnapLineWidgets[KeyStr]
    if not bOnScreen or not CanvasPos then
        if LineData and LineData.Widget and slua.isValid(LineData.Widget) then
            pcall(function() LineData.Widget:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed) end)
        end
        return
    end
    if not LineData then
        LineData = PlayerMapMarker.CreateSnapLine()
        if not LineData then return end
        PlayerMapMarker.SnapLineWidgets[KeyStr] = LineData
    end
    local W = LineData.Widget
    local S = LineData.Slot
    pcall(function() W:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
    local toX = CanvasPos.X
    local toY = CanvasPos.Y - 14
    local dx = toX - fromX
    local dy = toY - fromY
    local length = math.sqrt(dx * dx + dy * dy)
    local thickness = 1.5
    local angle = math.atan(dy, dx) * 180 / math.pi
    pcall(function()
        S:SetPosition(FVector2D(fromX, fromY - thickness / 2))
        S:SetSize(FVector2D(length, thickness))
        W:SetRenderAngle(angle)
    end)
end

function PlayerMapMarker.CreateSkeletonLine()
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return nil end
    local B = nil
    pcall(function() B = CGame:NewObjectFromPath("/Script/UMG.Border", PlayerMapMarker.ESPCanvas) end)
    if not B or not slua.isValid(B) then return nil end
    pcall(function() B:SetRenderTransformPivot(FVector2D(0.0, 0.5)) end)
    local S = nil
    pcall(function()
        S = PlayerMapMarker.ESPCanvas:AddChildToCanvas(B)
        if S then S:SetAutoSize(false) S:SetZOrder(5) end
    end)
    return { Widget = B, Slot = S }
end

function PlayerMapMarker.UpdateSkeletonLines(KeyStr, Character, PC)
    if not _G.MoonConfig.ESP_Skeleton then return end
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return end
    if not IsValidObj(Character) or not IsValidObj(PC) then return end
    local mesh = PlayerMapMarker.GetCharacterMesh(Character)
    if not mesh then return end

    local bones = {
        {"head", "neck_01"}, {"neck_01", "pelvis"},
        {"neck_01", "upperarm_l"}, {"upperarm_l", "lowerarm_l"}, {"lowerarm_l", "hand_l"},
        {"neck_01", "upperarm_r"}, {"upperarm_r", "lowerarm_r"}, {"lowerarm_r", "hand_r"},
        {"pelvis", "thigh_l"}, {"thigh_l", "calf_l"}, {"calf_l", "foot_l"},
        {"pelvis", "thigh_r"}, {"thigh_r", "calf_r"}, {"calf_r", "foot_r"},
    }
    local PlayerBones = PlayerMapMarker.SkeletonWidgets[KeyStr]
    if not PlayerBones then
        PlayerBones = {}
        PlayerMapMarker.SkeletonWidgets[KeyStr] = PlayerBones
    end
    local lineIndex = 0
    for _, chain in ipairs(bones) do
        local p1, p2 = nil, nil
        pcall(function()
            if type(mesh.GetSocketLocation) == "function" then
                p1 = mesh:GetSocketLocation(chain[1])
                p2 = mesh:GetSocketLocation(chain[2])
            end
        end)
        if p1 and p2 then
            local ok1, c1 = PlayerMapMarker.ProjectWorldToCanvasLocal(PC, p1)
            local ok2, c2 = PlayerMapMarker.ProjectWorldToCanvasLocal(PC, p2)
            if ok1 and ok2 then
                lineIndex = lineIndex + 1
                local L = PlayerBones[lineIndex]
                if not L or not L.Widget or not slua.isValid(L.Widget) then
                    L = PlayerMapMarker.CreateSkeletonLine()
                    if L then PlayerBones[lineIndex] = L end
                end
                if L and L.Widget and L.Slot then
                    local dx = c2.X - c1.X
                    local dy = c2.Y - c1.Y
                    local length = math.sqrt(dx*dx + dy*dy)
                    local angle = math.atan(dy, dx) * 180 / math.pi
                    pcall(function()
                        L.Widget:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                        L.Widget:SetBrushColor(FLinearColor(1.0, 1.0, 1.0, 0.9))
                        L.Slot:SetPosition(FVector2D(c1.X, c1.Y - 0.4))
                        L.Slot:SetSize(FVector2D(length, 0.8))
                        L.Widget:SetRenderAngle(angle)
                    end)
                end
            end
        end
    end
    for i = lineIndex + 1, #PlayerBones do
        local L = PlayerBones[i]
        if L and L.Widget and slua.isValid(L.Widget) then
            pcall(function() L.Widget:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed) end)
        end
    end
end

function PlayerMapMarker.RemoveSkeletonLines(KeyStr)
    local PB = PlayerMapMarker.SkeletonWidgets[KeyStr]
    if PB then
        for _, L in ipairs(PB) do
            if L and L.Widget and slua.isValid(L.Widget) then
                pcall(function() L.Widget:RemoveFromParent() L.Widget:ConditionalBeginDestroy() end)
            end
        end
        PlayerMapMarker.SkeletonWidgets[KeyStr] = nil
    end
end

function RedBoxOverlay.Create()
    if RedBoxOverlay.MainContainer and slua.isValid(RedBoxOverlay.MainContainer) then return true end
    local PC = PlayerMapMarker.ESPCanvas
    if not PC or not slua.isValid(PC) then
        if not PlayerMapMarker.InitESPCanvas() then return false end
        PC = PlayerMapMarker.ESPCanvas
    end
    if not PC or not slua.isValid(PC) then return false end
    local Container = nil
    pcall(function() Container = CGame:NewObjectFromPath("/Script/UMG.CanvasPanel", PC) end)
    if not Container or not slua.isValid(Container) then return false end
    local FC = FLinearColor
    local V2 = FVector2D
    local color = FC and FC(RedBoxOverlay.Red, RedBoxOverlay.Green, RedBoxOverlay.Blue, RedBoxOverlay.LayerAlpha) or {R=0, G=0, B=0, A=15}
    for i = 1, RedBoxOverlay.NumLayers do
        local progress = (i / RedBoxOverlay.NumLayers) ^ 1.15
        local layerWidth = progress * RedBoxOverlay.Width
        local layerX = (RedBoxOverlay.Width - layerWidth) / 2.0
        local B = nil
        pcall(function() B = CGame:NewObjectFromPath("/Script/UMG.Border", Container) end)
        if B and slua.isValid(B) then
            pcall(function() B:SetBrushColor(color) B:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
            local S = Container:AddChildToCanvas(B)
            if S then
                S:SetPosition(V2 and V2(layerX, 0) or {X=layerX, Y=0})
                S:SetSize(V2 and V2(layerWidth, RedBoxOverlay.Height) or {X=layerWidth, Y=RedBoxOverlay.Height})
            end
        end
    end
    local SC = import("SlateColor")
    local txtP = nil
    pcall(function() txtP = CGame:NewObjectFromPath("/Script/UMG.TextBlock", Container) end)
    if txtP and slua.isValid(txtP) then
        pcall(function()
            local s = string.format("OYUNCU: %d", RedBoxOverlay.PlayerCount)
            txtP:SetText(s)
            RedBoxOverlay._CachedTextPlayer = s
            local red = FC and FC(0.8, 0.3, 0.0, 1.0) or {R=204, G=76, B=0, A=255}
            if SC then txtP:SetColorAndOpacity(SC(red)) else txtP:SetColorAndOpacity(red) end
            if txtP.Font then local f = txtP.Font f.Size = RedBoxOverlay.FontSize txtP.Font = f end
            txtP:SetRenderScale(V2 and V2(1.0, 1.0) or {X=1, Y=1})
            txtP:SetRenderTransformPivot(V2 and V2(0.5, 0.5) or {X=0.5, Y=0.5})
            txtP:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
        end)
        local s = Container:AddChildToCanvas(txtP)
        if s then
            pcall(function()
                s:SetAutoSize(true)
                s:SetAlignment(V2 and V2(0.5, 0.5) or {X=0.5, Y=0.5})
                s:SetPosition(V2 and V2(RedBoxOverlay.Width * 0.35, RedBoxOverlay.Height * 0.5) or {X=RedBoxOverlay.Width*0.35, Y=RedBoxOverlay.Height*0.5})
                s:SetZOrder(1000)
            end)
        end
        RedBoxOverlay.TextBlockPlayer = txtP
    end
    local txtB = nil
    pcall(function() txtB = CGame:NewObjectFromPath("/Script/UMG.TextBlock", Container) end)
    if txtB and slua.isValid(txtB) then
        pcall(function()
            local s = string.format("BOT: %d", RedBoxOverlay.BotCount)
            txtB:SetText(s)
            RedBoxOverlay._CachedTextBot = s
            local green = FC and FC(0.5, 0.0, 0.5, 1.0) or {R=127, G=0, B=127, A=255}
            if SC then txtB:SetColorAndOpacity(SC(green)) else txtB:SetColorAndOpacity(green) end
            if txtB.Font then local f = txtB.Font f.Size = RedBoxOverlay.FontSize txtB.Font = f end
            txtB:SetRenderScale(V2 and V2(1.0, 1.0) or {X=1, Y=1})
            txtB:SetRenderTransformPivot(V2 and V2(0.5, 0.5) or {X=0.5, Y=0.5})
            txtB:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
        end)
        local s = Container:AddChildToCanvas(txtB)
        if s then
            pcall(function()
                s:SetAutoSize(true)
                s:SetAlignment(V2 and V2(0.5, 0.5) or {X=0.5, Y=0.5})
                s:SetPosition(V2 and V2(RedBoxOverlay.Width * 0.65, RedBoxOverlay.Height * 0.5) or {X=RedBoxOverlay.Width*0.65, Y=RedBoxOverlay.Height*0.5})
                s:SetZOrder(1000)
            end)
        end
        RedBoxOverlay.TextBlockBot = txtB
    end
    local MS = nil
    pcall(function() MS = PC:AddChildToCanvas(Container) end)
    if not MS then return false end
    RedBoxOverlay.MainContainer = Container
    RedBoxOverlay.WidgetSlot = MS
    pcall(function()
        MS:SetAutoSize(false)
        MS:SetZOrder(999)
        MS:SetAlignment(FVector2D(0.5, 0.0))
        MS:SetSize(FVector2D(RedBoxOverlay.Width, RedBoxOverlay.Height))
    end)
    RedBoxOverlay.UpdatePosition()
    return true
end

function RedBoxOverlay.UpdatePosition()
    local S = RedBoxOverlay.WidgetSlot
    if not S or not slua.isValid(S) then return end
    local PC = PlayerMapMarker.GetMyPlayerController()
    if not IsValidObj(PC) then return end
    local fromX, fromY = PlayerMapMarker.GetSnapLineStartPos(PC)
    pcall(function()
        if not RedBoxOverlay._CachedPosVec then RedBoxOverlay._CachedPosVec = FVector2D(fromX, fromY)
        else RedBoxOverlay._CachedPosVec.X = fromX RedBoxOverlay._CachedPosVec.Y = fromY end
        S:SetPosition(RedBoxOverlay._CachedPosVec)
    end)
end

function RedBoxOverlay.SetCounts(p, b)
    if RedBoxOverlay.PlayerCount == p and RedBoxOverlay.BotCount == b then return end
    RedBoxOverlay.PlayerCount = p or 0
    RedBoxOverlay.BotCount = b or 0
    if RedBoxOverlay.TextBlockPlayer and slua.isValid(RedBoxOverlay.TextBlockPlayer) then
        pcall(function()
            local s = string.format("OYUNCU: %d", RedBoxOverlay.PlayerCount)
            if RedBoxOverlay._CachedTextPlayer ~= s then RedBoxOverlay.TextBlockPlayer:SetText(s) RedBoxOverlay._CachedTextPlayer = s end
        end)
    end
    if RedBoxOverlay.TextBlockBot and slua.isValid(RedBoxOverlay.TextBlockBot) then
        pcall(function()
            local s = string.format("BOT: %d", RedBoxOverlay.BotCount)
            if RedBoxOverlay._CachedTextBot ~= s then RedBoxOverlay.TextBlockBot:SetText(s) RedBoxOverlay._CachedTextBot = s end
        end)
    end
end

function RedBoxOverlay.Start()
    if RedBoxOverlay.bActive and RedBoxOverlay.MainContainer and slua.isValid(RedBoxOverlay.MainContainer) then return end
    if RedBoxOverlay.Create() then
        RedBoxOverlay.bActive = true
        pcall(function() RedBoxOverlay.MainContainer:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
    end
end

function RedBoxOverlay.Stop()
    RedBoxOverlay.bActive = false
    if RedBoxOverlay.MainContainer and slua.isValid(RedBoxOverlay.MainContainer) then
        pcall(function() RedBoxOverlay.MainContainer:RemoveFromParent() RedBoxOverlay.MainContainer:ConditionalBeginDestroy() end)
    end
    RedBoxOverlay.MainContainer = nil
    RedBoxOverlay.WidgetSlot = nil
    RedBoxOverlay.TextBlockPlayer = nil
    RedBoxOverlay.TextBlockBot = nil
    RedBoxOverlay._CachedPosVec = nil
end

local ESPUpdateCache = { LastTime = 0 }

function PlayerMapMarker.CreateESPWidget()
    if not PlayerMapMarker.ESPCanvas or not Game:IsValid(PlayerMapMarker.ESPCanvas) then return nil end
    local widgetClass = nil
    pcall(function()
        widgetClass = slua.loadClass("/Game/BluePrints/UI/OBUI/Item/OB_PlayerHeadHPItem_UIBP.OB_PlayerHeadHPItem_UIBP")
    end)
    if not widgetClass then return nil end
    local W = nil
    pcall(function()
        local lib = import("STExtraBlueprintFunctionLibrary")
        local PC = PlayerMapMarker.GetMyPlayerController()
        local Outer = IsValidObj(PC) and PC.Object or PlayerMapMarker.ESPCanvas
        W = lib.CreateWidgetByClass(widgetClass, Outer)
    end)
    if not W then return nil end
    pcall(function() W:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) W:SetRenderOpacity(1.0) end)
    return { Container = W, IsGameWidget = true }
end

function PlayerMapMarker.RemoveESPWidget(Data, KeyStr)
    if not Data then return end
    local C = Data.Container or Data
    pcall(function() C:RemoveFromParent() C:ConditionalBeginDestroy() end)
    if KeyStr then
        PlayerMapMarker.SnapLineWidgets[KeyStr] = nil
        PlayerMapMarker.RemoveSkeletonLines(KeyStr)
    end
end

function PlayerMapMarker.Run(pc, localPlayer)
    if not _G.MoonConfig.ESP_Enable then
        if PlayerMapMarker.ESPActive then
            PlayerMapMarker.ESPActive = false
            -- Clear
            if PlayerMapMarker.ESPCanvas and Game:IsValid(PlayerMapMarker.ESPCanvas) then
                pcall(function()
                    local n = PlayerMapMarker.ESPCanvas:GetChildrenCount()
                    for i = n - 1, 0, -1 do
                        local c = PlayerMapMarker.ESPCanvas:GetChildAt(i)
                        if c then pcall(function() PlayerMapMarker.ESPCanvas:RemoveChild(c) end) end
                    end
                end)
            end
            RedBoxOverlay.Stop()
            PlayerMapMarker.ESPWidgets = {}
            PlayerMapMarker.SnapLineWidgets = {}
            PlayerMapMarker.SkeletonWidgets = {}
        end
        return
    end
    if not PlayerMapMarker.ESPActive then
        PlayerMapMarker.ESPActive = true
        if not PlayerMapMarker.InitESPCanvas() then return end
    end
    if not IsValidObj(pc) or not IsValidObj(localPlayer) then return end
    if not PlayerMapMarker.InitESPCanvas() then return end
    PlayerMapMarker.UpdateCanvasTransform(pc)

    local curTime = os.clock()
    if curTime - ESPUpdateCache.LastTime < 0.05 then return end
    ESPUpdateCache.LastTime = curTime

    local canvas = PlayerMapMarker.ESPCanvas
    if not canvas or not Game:IsValid(canvas) then return end
    pcall(function()
        local n = canvas:GetChildrenCount()
        for i = n - 1, 0, -1 do
            local c = canvas:GetChildAt(i)
            if c then pcall(function() canvas:RemoveChild(c) end) end
        end
    end)

    local allChars = GameplayData.GetAllPlayerCharacters and GameplayData.GetAllPlayerCharacters() or {}
    local myLoc = PlayerMapMarker.GetCharacterLocation(localPlayer)
    local myTeam = PlayerMapMarker.GetTeamID(localPlayer)
    local fromX, fromY = PlayerMapMarker.GetSnapLineStartPos(pc)

    local playerCount, botCount = 0, 0
    local newWidgets = {}

    for key, char in pairs(allChars) do
        if IsValidObj(char) and char ~= localPlayer then
            local charTeam = PlayerMapMarker.GetTeamID(char)
            if charTeam ~= myTeam and PlayerMapMarker.IsAlive(char) then
                local loc = PlayerMapMarker.GetESPLocation(char)
                if loc and myLoc then
                    local dx = (loc.X or 0) - (myLoc.X or 0)
                    local dy = (loc.Y or 0) - (myLoc.Y or 0)
                    local dz = (loc.Z or 0) - (myLoc.Z or 0)
                    local dist = math.sqrt(dx*dx + dy*dy + dz*dz) / 100
                    if dist <= _G.MoonConfig.ESP_MaxDistance then
                        local isBot = false
                        pcall(function()
                            if char.bIsAI or (char.PlayerState and char.PlayerState.bIsABot) then isBot = true end
                        end)
                        if isBot then botCount = botCount + 1 else playerCount = playerCount + 1 end
                        local keyStr = tostring(key)
                        local ok, canvasPos = PlayerMapMarker.ProjectWorldToCanvasLocal(pc, loc)
                        if ok then
                            -- Box
                            if _G.MoonConfig.ESP_Box then
                                pcall(function()
                                    local B = CGame:NewObjectFromPath("/Script/UMG.Border", canvas)
                                    if B and slua.isValid(B) then
                                        B:SetBrushColor(FLinearColor(1.0, 0.0, 0.0, 0.9))
                                        B:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                                        local S = canvas:AddChildToCanvas(B)
                                        if S then
                                            S:SetPosition(FVector2D(canvasPos.X - 40, canvasPos.Y - 85))
                                            S:SetSize(FVector2D(80, 100))
                                            S:SetZOrder(15)
                                        end
                                    end
                                end)
                            end
                            -- Line
                            if _G.MoonConfig.ESP_Line then
                                PlayerMapMarker.UpdateSnapLine(keyStr, canvasPos, true, fromX, fromY)
                            end
                            -- Skeleton
                            if _G.MoonConfig.ESP_Skeleton then
                                PlayerMapMarker.UpdateSkeletonLines(keyStr, char, pc)
                            else
                                PlayerMapMarker.RemoveSkeletonLines(keyStr)
                            end
                            -- Text
                            local displayText = ""
                            if _G.MoonConfig.ESP_Name then displayText = PlayerMapMarker.GetPlayerName(char) end
                            if _G.MoonConfig.ESP_Distance then
                                if displayText ~= "" then displayText = displayText .. " " end
                                displayText = displayText .. string.format("[%.0fm]", dist)
                            end
                            if _G.MoonConfig.ESP_HP then
                                local hp = char.Health or 100
                                local mhp = char.HealthMax or 100
                                if displayText ~= "" then displayText = displayText .. " " end
                                displayText = displayText .. string.format("(%d%%)", math.floor(hp/mhp*100))
                            end
                            if _G.MoonConfig.ESP_Weapon then
                                local wname = "Unarmed"
                                pcall(function()
                                    local w = char:GetCurrentWeapon()
                                    if Valid(w) and type(w.GetWeaponName) == "function" then wname = w:GetWeaponName() end
                                end)
                                if displayText ~= "" then displayText = displayText .. " " end
                                displayText = displayText .. "[" .. wname .. "]"
                            end
                            if displayText ~= "" then
                                pcall(function()
                                    local T = CGame:NewObjectFromPath("/Script/UMG.TextBlock", canvas)
                                    if T and slua.isValid(T) then
                                        T:SetText(displayText)
                                        local col = isBot and {R=0, G=1, B=1, A=1} or {R=1, G=1, B=0, A=1}
                                        local SC = import("SlateColor")
                                        if SC then T:SetColorAndOpacity(SC(FLinearColor(col.R, col.G, col.B, 1))) end
                                        if T.Font then local f = T.Font f.Size = 14 T.Font = f end
                                        T:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                                        local S = canvas:AddChildToCanvas(T)
                                        if S then
                                            S:SetAutoSize(true)
                                            S:SetAlignment(FVector2D(0.5, 1.0))
                                            S:SetPosition(FVector2D(canvasPos.X, canvasPos.Y - 90))
                                            S:SetZOrder(20)
                                        end
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end
    
 if _G.MoonConfig.ESP_Count then
        if RedBoxOverlay.bActive then RedBoxOverlay.SetCounts(playerCount, botCount) else RedBoxOverlay.Start() end
    else
        if RedBoxOverlay.bActive then RedBoxOverlay.Stop() end
    end
end

--=====================================================================================
-- AIMBOT
--=====================================================================================

local AimF = {}

function AimF.GetEnemyTargets(radius)
    local result = {}
    local player = GameplayData.GetPlayerCharacter()
    if not Valid(player) then return result end
    local allChars = GameplayData.GetAllPlayerCharacters and GameplayData.GetAllPlayerCharacters() or {}
    local myTeam = player:GetTeamID()
    for _, c in pairs(allChars) do
        if Valid(c) and c ~= player and c:IsAlive() then
            if c:GetTeamID() ~= myTeam then
                local d = player:GetDistanceTo(c)
                if d <= radius then table.insert(result, c) end
            end
        end
    end
    return result
end

function AimF.Run()
    if not _G.MoonConfig.Aimbot_Enable then return end
    pcall(function()
        local player = GameplayData.GetPlayerCharacter()
        if not Valid(player) then return end
        local pc = player:GetPlayerControllerSafety()
        if not Valid(pc) then return end
        local isFiring = player.bIsWeaponFiring
        local isADS = player.bIsGunADS
        local weapon = player.WeaponManagerComponent and player.WeaponManagerComponent.CurrentWeaponReplicated
        if not weapon and type(player.GetCurrentShootWeapon) == "function" then weapon = player:GetCurrentShootWeapon() end
        local isSG, isSR, isMT = false, false, false
        if Valid(weapon) then
            local wn = type(weapon.GetWeaponName) == "function" and weapon:GetWeaponName() or ""
            if wn:find("S686") or wn:find("S1897") or wn:find("S12") or wn:find("DBS") or wn:find("M1014") then isSG = true end
            if wn:find("Kar98") or wn:find("M24") or wn:find("AWM") or wn:find("SKS") or wn:find("SLR") or wn:find("Mini") or wn:find("Mk14") or wn:find("QBU") then isSR = true end
            if wn:lower():find("mortar") then isMT = true end
        end
        local should = false
        if isSG and _G.MoonConfig.Aimbot_Shotgun then should = true
        elseif isSR and isADS and _G.MoonConfig.Aimbot_Sniper then should = true
        elseif isMT and _G.MoonConfig.Aimbot_Mortar then should = true
        elseif isADS and _G.MoonConfig.Aimbot_Scope then should = true
        elseif not isADS and _G.MoonConfig.Aimbot_Hipfire then should = true
        elseif _G.MoonConfig.Aimbot_Enable then should = true end
        if not should then return end
        local maxD = _G.MoonConfig.Aimbot_MaxDistance * 100
        local enemies = AimF.GetEnemyTargets(maxD)
        if not enemies or #enemies == 0 then return end
        local camMgr = import("GameplayStatics").GetPlayerCameraManager(pc, 0)
        if not Valid(camMgr) then return end
        local camLoc = camMgr:GetCameraLocation()
        if not camLoc then return end
        local uiUtil = require("client.common.ui_util")
        local vp = uiUtil.GetViewportSize()
        if not vp then return end
        local cX, cY = vp.X * 0.5, vp.Y * 0.5
        local fovR = (_G.MoonConfig.Aimbot_FOV / 100.0) * (vp.X / 2.0)
        local selBone = "head"
        if _G.MoonConfig.Aimbot_Bone == 2 then selBone = "spine_03"
        elseif _G.MoonConfig.Aimbot_Bone == 3 then selBone = "spine_01"
        elseif _G.MoonConfig.Aimbot_Bone == 4 then selBone = "pelvis" end
        local best, bestScore = nil, 99999999
        local FVector2D = import("Vector2D")
        for _, t in ipairs(enemies) do
            if Valid(t) then
                local skip = false
                if _G.MoonConfig.Aimbot_IgnoreKnock and t.HealthStatus == 1 then skip = true end
                if _G.MoonConfig.Aimbot_IgnoreBot then
                    local isBot = false
                    pcall(function() if t.bIsAI or t.IsAI then isBot = true end if Valid(t.PlayerState) and (t.PlayerState.bIsABot or t.PlayerState.bIsBot) then isBot = true end end)
                    if isBot then skip = true end
                end
                if not skip then
                    local tp = nil
                    pcall(function() tp = t:GetBonePos(selBone, {X=0, Y=0, Z=0}) end)
                    if not tp or (tp.X == 0 and tp.Y == 0 and tp.Z == 0) then
                        pcall(function() if type(t.GetSocketLocation) == "function" then tp = t:GetSocketLocation(selBone) end end)
                    end
                    if tp and (tp.X ~= 0 or tp.Y ~= 0 or tp.Z ~= 0) then
                        local scr = FVector2D()
                        local ok = pc:ProjectWorldLocationToScreen(tp, scr, false)
                        if ok and scr.X > 0 and scr.Y > 0 then
                            local dx, dy = scr.X - cX, scr.Y - cY
                            local ds = math.sqrt(dx*dx + dy*dy)
                            if ds <= fovR then
                                local score = ds
                                if _G.MoonConfig.Aimbot_Priority == 2 then score = player:GetDistanceTo(t)
                                elseif _G.MoonConfig.Aimbot_Priority == 3 then score = t.Health or 100
                                elseif _G.MoonConfig.Aimbot_Priority == 4 then score = (t.Health or 100) / (t.HealthMax or 100) end
                                if score < bestScore then bestScore = score best = t end
                            end
                        end
                    end
                end
            end
        end
        if not Valid(best) then return end
        local fp = nil
        pcall(function() fp = best:GetBonePos(selBone, {X=0, Y=0, Z=0}) end)
        if not fp or (fp.X == 0 and fp.Y == 0 and fp.Z == 0) then
            pcall(function() if type(best.GetSocketLocation) == "function" then fp = best:GetSocketLocation(selBone) end end)
        end
        if not fp then return end
        if _G.MoonConfig.Aimbot_Prediction > 0 then
            local tv = nil
            pcall(function() if type(best.GetVelocity) == "function" then tv = best:GetVelocity() end end)
            if tv and (tv.X ~= 0 or tv.Y ~= 0) then
                local de = player:GetDistanceTo(best) / 100.0
                local tof = (de / 800.0) * (_G.MoonConfig.Aimbot_Prediction / 50.0)
                fp.X = fp.X + (tv.X * tof)
                fp.Y = fp.Y + (tv.Y * tof)
            end
        end
        local KML = import("KismetMathLibrary")
        local rot = KML.FindLookAtRotation(camLoc, fp)
        if not rot then return end
        local cRot = pc:GetControlRotation()
        if not cRot then return end
        local dY, dP = rot.Yaw - cRot.Yaw, rot.Pitch - cRot.Pitch
        if isADS then
            local cR = nil
            pcall(function() cR = camMgr:GetCameraRotation() end)
            if cR then dY = dY - (cR.Yaw - cRot.Yaw) dP = dP - (cR.Pitch - cRot.Pitch) end
        end
        if dY > 180 then dY = dY - 360 end
        if dY < -180 then dY = dY + 360 end
        if dP > 180 then dP = dP - 360 end
        if dP < -180 then dP = dP + 360 end
        local sm = (_G.MoonConfig.Aimbot_Speed / 100.0) * 0.3
        if sm < 0.01 then sm = 0.01 end
        if _G.MoonConfig.Aimbot_Speed >= 100 then sm = 1.0 end
        local fP = cRot.Pitch + (dP * sm)
        local fY = cRot.Yaw + (dY * sm)
        if _G.MoonConfig.Aimbot_RecoilComp > 0 and isFiring then fP = fP - ((_G.MoonConfig.Aimbot_RecoilComp / 50.0) * 1.5) end
        pc:SetControlRotation({Pitch = fP, Yaw = fY, Roll = 0}, "MoonAim")
    end)
end

--=====================================================================================
-- FOV CIRCLE
--=====================================================================================

local FovF = { Container = nil, Lines = {}, NumSeg = 45 }

function FovF.Create()
    if FovF.Container and slua.isValid(FovF.Container) then return true end
    local ok = pcall(function()
        local InGameUITools = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        local MainUI = InGameUITools.GetMainControlBaseUI()
        if not MainUI or not slua.isValid(MainUI) then return end
        local canvas = MainUI.CanvasPanel_0
        if not canvas or not slua.isValid(canvas) then return end
        local container = CGame:NewObjectFromPath("/Script/UMG.CanvasPanel", canvas)
        if not container or not slua.isValid(container) then return end
        local V2 = import("Vector2D")
        for i = 1, FovF.NumSeg do
            local border = CGame:NewObjectFromPath("/Script/UMG.Border", container)
            if border and slua.isValid(border) then
                pcall(function()
                    border:SetRenderTransformPivot(V2(0, 0.5))
                    border:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                end)
                local slot = container:AddChildToCanvas(border)
                if slot then pcall(function() slot:SetAlignment(V2(0, 0.5)) end) end
                FovF.Lines[i] = {widget = border, slot = slot}
            end
        end
        local mainSlot = canvas:AddChildToCanvas(container)
        if mainSlot then
            pcall(function()
                mainSlot:SetAutoSize(false)
                mainSlot:SetSize(V2(0, 0))
                mainSlot:SetZOrder(995)
                mainSlot:SetAlignment(V2(0, 0))
                mainSlot:SetPosition(V2(0, 0))
            end)
        end
        FovF.Container = container
    end)
    return ok
end

function FovF.Update(pc, player)
    if not _G.MoonConfig.FOVCircle_Enable then
        if FovF.Container and slua.isValid(FovF.Container) then
            pcall(function() FovF.Container:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed) end)
        end
        return
    end
    pcall(function()
        local uiUtil = require("client.common.ui_util")
        local vp = uiUtil.GetViewportSize()
        if not vp then return end
        local cX, cY = vp.X * 0.5, vp.Y * 0.5
        local radius = (_G.MoonConfig.Aimbot_FOV / 100.0) * (vp.X / 2.0)
        if not FovF.Container or not slua.isValid(FovF.Container) then
            if not FovF.Create() then return end
        end
        pcall(function() FovF.Container:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
        local FC = import("LinearColor")
        local V2 = import("Vector2D")
        local ci = _G.MoonConfig.FOVCircle_Color
        local r, g, b = 1, 1, 1
        if ci == 1 then r, g, b = 1, 0, 0
        elseif ci == 2 then r, g, b = 0, 1, 0
        elseif ci == 3 then r, g, b = 0, 0, 1
        elseif ci == 4 then r, g, b = 1, 1, 0
        elseif ci == 5 then r, g, b = 0.65, 0.15, 1
        elseif ci == 6 then r, g, b = 0, 1, 1
        elseif ci == 7 then r, g, b = 1, 1, 1 end
        local color = FC and FC(r * 0.6, g * 0.6, b * 0.6, 1.0) or {R=r*255, G=g*255, B=b*255, A=255}
        local step = 360.0 / FovF.NumSeg
        for i = 1, FovF.NumSeg do
            local a1 = math.rad((i - 1) * step)
            local a2 = math.rad(i * step)
            local c1, s1 = math.cos(a1), math.sin(a1)
            local c2, s2 = math.cos(a2), math.sin(a2)
            local x1, y1 = radius * c1, radius * s1
            local dx, dy = (c2 - c1) * radius, (s2 - s1) * radius
            local dist = math.sqrt(dx*dx + dy*dy)
            local angle = math.atan(dy, dx) * 180 / math.pi
            local L = FovF.Lines[i]
            if L and L.slot and slua.isValid(L.slot) then
                L.slot:SetPosition(V2(cX + x1, cY + y1))
                L.slot:SetSize(V2(dist + 0.8, 1.5))
                L.widget:SetRenderAngle(angle)
                L.widget:SetBrushColor(color)
            end
        end
    end)
end

--=====================================================================================
-- COMBAT
--=====================================================================================

local CombatF = {}

function CombatF.ApplyWeaponMods(player)
    if not Valid(player) then return end
    pcall(function()
        local wm = player.WeaponManagerComponent
        if not Valid(wm) then return end
        local w = wm.CurrentWeaponReplicated
        if not Valid(w) then return end
        local ents = {}
        if Valid(w.ShootWeaponEntity_GEN_VARIABLE) then table.insert(ents, w.ShootWeaponEntity_GEN_VARIABLE) end
        if Valid(w.ShootWeaponEntity) then table.insert(ents, w.ShootWeaponEntity) end
        if Valid(w.ShootWeaponComponent) and Valid(w.ShootWeaponComponent.ShootWeaponEntityComponent) then table.insert(ents, w.ShootWeaponComponent.ShootWeaponEntityComponent) end
        for _, e in ipairs(ents) do
            local anyMod = _G.MoonConfig.Weapon_HRecoil or _G.MoonConfig.Weapon_VRecoil or _G.MoonConfig.Weapon_LessShake
                or _G.MoonConfig.Weapon_Accuracy or _G.MoonConfig.Weapon_Crosshair or _G.MoonConfig.AutoHead_Enable
                or _G.MoonConfig.NoRecoil_Enable or _G.MoonConfig.OneShot_Enable or _G.MoonConfig.RapidFire_Enable
                or _G.MoonConfig.InstantReload_Enable or _G.MoonConfig.InfiniteAmmo_Enable or _G.MoonConfig.GodMode_Enable
            if anyMod then
                if not e.MoonOrig then
                    e.MoonOrig = {
                        HRecoil = e.AccessoriesHRecoilFactor, VRecoil = e.AccessoriesVRecoilFactor,
                        RecoilKick = e.RecoilKick, RecoilKickADS = e.RecoilKickADS, AnimationKick = e.AnimationKick,
                        GameDeviationAccuracy = e.GameDeviationAccuracy, GameDeviationFactor = e.GameDeviationFactor,
                        BulletFireSpeed = e.BulletFireSpeed, ShootInterval = e.ShootInterval, BaseDamage = e.BaseDamage,
                        MaxAmmo = e.MaxAmmo, ReloadTime = e.ReloadTime,
                    }
                end
                if _G.MoonConfig.NoRecoil_Enable then
                    e.AccessoriesHRecoilFactor = 0.0
                    e.AccessoriesVRecoilFactor = 0.0
                    e.RecoilKick = 0.0
                    e.RecoilKickADS = 0.0
                end
                if _G.MoonConfig.Weapon_HRecoil then e.AccessoriesHRecoilFactor = _G.MoonConfig.Weapon_HRecoilValue end
                if _G.MoonConfig.Weapon_VRecoil then e.AccessoriesVRecoilFactor = _G.MoonConfig.Weapon_VRecoilValue end
                if _G.MoonConfig.Weapon_LessShake then e.RecoilKick = 0.0 e.RecoilKickADS = 0.0 e.AnimationKick = 0.0 end
                if _G.MoonConfig.Weapon_Accuracy then e.GameDeviationAccuracy = 0.0 end
                if _G.MoonConfig.Weapon_Crosshair then e.GameDeviationFactor = 0.0 end
                if _G.MoonConfig.OneShot_Enable then e.BaseDamage = 999999.0 end
                if _G.MoonConfig.RapidFire_Enable then e.ShootInterval = 0.001 e.BulletFireSpeed = 500000.0 end
                if _G.MoonConfig.InstantReload_Enable then e.ReloadTime = 0.0 end
                if _G.MoonConfig.InfiniteAmmo_Enable then e.MaxAmmo = 999 end
                if _G.MoonConfig.GodMode_Enable then e.BaseDamage = 60000.0 e.ShootInterval = 0.001 e.BulletFireSpeed = 500000.0 end
                e.MoonActive = true
            elseif e.MoonActive then
                if e.MoonOrig then
                    e.AccessoriesHRecoilFactor = e.MoonOrig.HRecoil
                    e.AccessoriesVRecoilFactor = e.MoonOrig.VRecoil
                    e.RecoilKick = e.MoonOrig.RecoilKick
                    e.RecoilKickADS = e.MoonOrig.RecoilKickADS
                    e.AnimationKick = e.MoonOrig.AnimationKick
                    e.GameDeviationAccuracy = e.MoonOrig.GameDeviationAccuracy
                    e.GameDeviationFactor = e.MoonOrig.GameDeviationFactor
                    e.BulletFireSpeed = e.MoonOrig.BulletFireSpeed
                    e.ShootInterval = e.MoonOrig.ShootInterval
                    e.BaseDamage = e.MoonOrig.BaseDamage
                    e.MaxAmmo = e.MoonOrig.MaxAmmo
                    e.ReloadTime = e.MoonOrig.ReloadTime
                end
                e.MoonActive = false
            end
        end
    end)
end

   function CombatF.ApplyAutoHead(player)
    if not _G.MoonConfig.AutoHead_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local c = player.AutoAimComp
        if Valid(c) then
            c.bOnlyHitHead = true
            c.HeadBoneName = "Head"
            pcall(function() c.Bones = {"Head"} end)
            c.ChestBoneName = "Head"
            c.PelvisBoneName = "Head"
        end
    end)
end

function CombatF.ApplyXEffect(player)
    if not _G.MoonConfig.XEffect_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local wm = player.WeaponManagerComponent
        if not Valid(wm) then return end
        local w = wm.CurrentWeaponReplicated
        if not Valid(w) then return end
        local s = w.ShootWeaponEntityComp
        if Valid(s) then s.ExtraHitPerformScale = _G.MoonConfig.XEffect_Value / 10.0 end
    end)
end

function CombatF.ApplyMagicBullet(player)
    if not _G.MoonConfig.MagicBullet_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local wm = player.WeaponManagerComponent
        if not Valid(wm) then return end
        local w = wm.CurrentWeaponReplicated
        if not Valid(w) then return end
        local s = w.ShootWeaponEntityComp
        if Valid(s) then
            s.HeadDamageMultiplier = _G.MoonConfig.MagicBullet_Head
            s.BodyDamageMultiplier = _G.MoonConfig.MagicBullet_Body
            s.LegDamageMultiplier = _G.MoonConfig.MagicBullet_Legs
        end
    end)
end

function CombatF.ApplyWeaponGlow(player)
    if not _G.MoonConfig.Weapon_Glow then return end
    if not Valid(player) then return end
    pcall(function()
        local wm = player:GetWeaponManager()
        if not Valid(wm) then return end
        local FC = import("LinearColor")
        local int = 80.0
        local r, g, b = 1, 1, 0
        local m = _G.MoonConfig.Weapon_GlowColor
        if m == 1 then r, g, b = 1, 0, 0
        elseif m == 2 then r, g, b = 0, 1, 0
        elseif m == 3 then r, g, b = 0, 0, 1
        elseif m == 4 then r, g, b = 1, 1, 0
        elseif m == 5 then
            local t = os.clock() * 2
            r = (math.sin(t) + 1) / 2
            g = (math.sin(t + 2) + 1) / 2
            b = (math.sin(t + 4) + 1) / 2
        end
        local col = FC and FC(r * int, g * int, b * int, 1.0) or {R=r*255, G=g*255, B=b*255, A=255}
        for slot = 1, 3 do
            local w = wm:GetInventoryWeaponByPropSlot(slot)
            if Valid(w) then
                local MC = import("/Script/Engine.MeshComponent")
                if MC then
                    local cs = w:GetComponentsByClass(MC)
                    if cs then
                        for _, c in pairs(cs) do
                            if Valid(c) then
                                pcall(function()
                                    c.PrimitiveShadingStrategy = 1
                                    c.ShadingRate = 6
                                    if c.SetDrawIdeaOutline then
                                        c:SetDrawIdeaOutline(true)
                                        if col and c.OverrideIdeaOutlineColor then c:OverrideIdeaOutlineColor(true, col) end
                                        if c.OverrideIdeaOutlineThickness then c:OverrideIdeaOutlineThickness(true, _G.MoonConfig.Weapon_GlowThickness) end
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end)
end

--=====================================================================================
-- MOVEMENT (ULTRA FLY GELİŞMİŞ)
--=====================================================================================

local MoveF = {}

function MoveF.Fly(player, pc)
    if not Valid(player) or not Valid(pc) then return end
    pcall(function()
        local cm = player.CharacterMovement
        if not Valid(cm) then return end
        if not _G.MoonConfig.Fly_Enable then
            if _G.MoonState.FlyOrig then
                pcall(function()
                    if cm.SetMovementMode then cm:SetMovementMode(_G.MoonState.FlyOrig.Mode or 1, 0) else cm.MovementMode = _G.MoonState.FlyOrig.Mode or 1 end
                    cm.bCheatFlying = _G.MoonState.FlyOrig.bCheatFlying
                    cm.GravityScale = _G.MoonState.FlyOrig.GravityScale
                    cm.MaxFlySpeed = _G.MoonState.FlyOrig.MaxFlySpeed
                    cm.MaxWalkSpeed = _G.MoonState.FlyOrig.MaxWalkSpeed
                end)
                _G.MoonState.FlyOrig = nil
            end
            return
        end
        if not _G.MoonState.FlyOrig then
            _G.MoonState.FlyOrig = {
                Mode = cm.MovementMode or 1,
                bCheatFlying = cm.bCheatFlying or false,
                GravityScale = cm.GravityScale,
                MaxFlySpeed = cm.MaxFlySpeed,
                MaxWalkSpeed = cm.MaxWalkSpeed,
            }
        end
        cm.bCheatFlying = true
        if _G.MoonConfig.Fly_AutoHover then
            cm.GravityScale = 0.0
        else
            cm.GravityScale = 0.2
        end
        cm.MaxFlySpeed = _G.MoonConfig.Fly_Speed
        cm.MaxWalkSpeed = _G.MoonConfig.Fly_Speed
        if cm.SetMovementMode then cm:SetMovementMode(5, 0) else cm.MovementMode = 5 end

        local FVector = import("Vector")
        if not FVector then return end
        local speed = _G.MoonConfig.Fly_Speed
        local vel = FVector(0, 0, 0)

        local ctrlRot = pc:GetControlRotation()
        if ctrlRot then
            local pRad = (ctrlRot.Pitch or 0) * math.pi / 180
            local yRad = (ctrlRot.Yaw or 0) * math.pi / 180
            local fx = math.cos(pRad) * math.cos(yRad)
            local fy = math.cos(pRad) * math.sin(yRad)
            local fz = -math.sin(pRad)
            if _G.MoonConfig.Fly_Joystick then
                local mi = nil
                pcall(function() if cm.GetLastInputVector then mi = cm:GetLastInputVector() end end)
                if mi and (mi.X ~= 0 or mi.Y ~= 0) then
                    vel = FVector(fx * speed * mi.X, fy * speed * mi.X, fz * speed * mi.X)
                else
                    vel = FVector(fx * speed * 0.3, fy * speed * 0.3, fz * speed * 0.3)
                end
            else
                vel = FVector(fx * speed * 0.5, fy * speed * 0.5, fz * speed * 0.5)
            end
        end
        pcall(function()
            if _G.MoonConfig.Fly_UpKey then vel.Z = speed end
            if _G.MoonConfig.Fly_DownKey then vel.Z = -speed end
        end)
        cm.Velocity = vel
        if _G.MoonConfig.Fly_NoClip and cm.SetMovementMode then
            pcall(function() cm:SetMovementMode(5, 0) end)
        end
    end)
end

function MoveF.Speed(player)
    if not Valid(player) then return end
    pcall(function()
        local cm = player.CharacterMovement
        if not Valid(cm) then return end
        if not _G.MoonConfig.Speed_Enable then
            if _G.MoonState.SpeedOrig then
                pcall(function()
                    cm.MaxWalkSpeed = _G.MoonState.SpeedOrig.Walk
                    cm.MaxSprintSpeed = _G.MoonState.SpeedOrig.Sprint
                    cm.MaxCustomMovementSpeed = _G.MoonState.SpeedOrig.Custom
                end)
                _G.MoonState.SpeedOrig = nil
            end
            return
        end
        if not _G.MoonState.SpeedOrig then
            _G.MoonState.SpeedOrig = {
                Walk = cm.MaxWalkSpeed,
                Sprint = cm.MaxSprintSpeed,
                Custom = cm.MaxCustomMovementSpeed,
            }
        end
        local v = _G.MoonConfig.Speed_Value
        cm.MaxWalkSpeed = v
        cm.MaxSprintSpeed = v
        cm.MaxCustomMovementSpeed = v
    end)
end

function MoveF.SuperJump(player)
    if not _G.MoonConfig.SuperJump_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local cm = player.CharacterMovement
        if Valid(cm) then cm.JumpZVelocity = _G.MoonConfig.SuperJump_Value end
    end)
end

function MoveF.AirJump(player)
    if not _G.MoonConfig.AirJump_Enable then _G.MoonState.AirJumpCount = 0 return end
    if not Valid(player) then return end
    pcall(function()
        if not player.bPressedJump then _G.MoonState.AirJumpCount = 0 return end
        local cm = player.CharacterMovement
        if not Valid(cm) then return end
        if cm.IsFalling and cm:IsFalling() and _G.MoonState.AirJumpCount < _G.MoonConfig.AirJump_Count then
            local FV = import("Vector")
            if FV then
                local v = cm.Velocity
                cm.Velocity = FV(v.X, v.Y, _G.MoonConfig.SuperJump_Value)
            end
            _G.MoonState.AirJumpCount = _G.MoonState.AirJumpCount + 1
        end
    end)
end

function MoveF.WallClimb(player)
    if not Valid(player) then return end
    pcall(function()
        local cm = player.CharacterMovement
        if not Valid(cm) then return end
        if _G.MoonConfig.WallClimb_Enable then
            if not _G.MoonState.WallClimbOrig then
                _G.MoonState.WallClimbOrig = { WFA = cm.WalkableFloorAngle, MSH = cm.MaxStepHeight }
            end
            cm.WalkableFloorAngle = 199.0
            cm.MaxStepHeight = 999.0
        elseif _G.MoonState.WallClimbOrig then
            cm.WalkableFloorAngle = _G.MoonState.WallClimbOrig.WFA or 50.0
            cm.MaxStepHeight = _G.MoonState.WallClimbOrig.MSH or 45.0
            _G.MoonState.WallClimbOrig = nil
        end
    end)
end

function MoveF.VehicleFly(player)
    if not _G.MoonConfig.VehicleFly_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local v = player.CurrentVehicle
        if not Valid(v) and type(player.GetVehicle) == "function" then v = player:GetVehicle() end
        if not Valid(v) then return end
        local root = v.RootComponent
        if not Valid(root) then return end
        if root.SetAllPhysicsLinearVelocity then
            local FV = import("Vector")
            if FV then root:SetAllPhysicsLinearVelocity(FV(0, 0, _G.MoonConfig.VehicleFly_Speed), false) end
        end
    end)
end

function MoveF.VehicleSpeed(player)
    if not _G.MoonConfig.VehicleSpeed_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local v = player.CurrentVehicle
        if not Valid(v) and type(player.GetVehicle) == "function" then v = player:GetVehicle() end
        if not Valid(v) then return end
        local root = v.RootComponent
        if not Valid(root) then return end
        local vel = nil
        pcall(function() vel = v:GetVelocity() end)
        if vel and root.SetAllPhysicsLinearVelocity then
            local sp = math.sqrt(vel.X^2 + vel.Y^2)
            if sp > 50 then
                local dx, dy = vel.X / sp, vel.Y / sp
                local ns = sp * 1.5
                if ns > _G.MoonConfig.VehicleSpeed_Value then ns = _G.MoonConfig.VehicleSpeed_Value end
                local FV = import("Vector")
                if FV then root:SetAllPhysicsLinearVelocity(FV(dx * ns, dy * ns, vel.Z), false) end
            end
        end
    end)
end

function MoveF.Shrink(player)
    if not _G.MoonConfig.Shrink_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local m = player.Mesh
        if Valid(m) then
            local FV = import("Vector")
            if FV then m:SetRelativeScale3D(FV(_G.MoonConfig.Shrink_Value, _G.MoonConfig.Shrink_Value, _G.MoonConfig.Shrink_Value)) end
        end
    end)
end

function MoveF.Giant(player)
    if not _G.MoonConfig.Giant_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local m = player.Mesh
        if Valid(m) then
            local FV = import("Vector")
            if FV then m:SetRelativeScale3D(FV(_G.MoonConfig.Giant_Value, _G.MoonConfig.Giant_Value, _G.MoonConfig.Giant_Value)) end
        end
    end)
end

function MoveF.Teleport(player, pc)
    if not _G.MoonConfig.Teleport_Enable then
        MoveF.RemoveTeleportButton()
        return
    end
    if not Valid(player) or not Valid(pc) then return end
    MoveF.CreateTeleportButton()
end

function MoveF.CreateTeleportButton()
    if _G.MoonState.TeleportButton and slua.isValid(_G.MoonState.TeleportButton) then return end
    pcall(function()
        local InGameUITools = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        local MainUI = InGameUITools.GetMainControlBaseUI()
        if not MainUI or not slua.isValid(MainUI) then return end
        local canvas = MainUI.CanvasPanel_0
        if not canvas or not slua.isValid(canvas) then return end
        local btn = CGame:NewObjectFromPath("/Script/UMG.Button", canvas)
        if not btn or not slua.isValid(btn) then return end
        local FC = import("LinearColor")
        local V2 = import("Vector2D")
        local SC = import("SlateColor")
        btn:SetBackgroundColor(FC(0.6, 0.0, 0.8, 0.8))
        local txt = CGame:NewObjectFromPath("/Script/UMG.TextBlock", btn)
        if txt and slua.isValid(txt) then
            txt:SetText("TELEPORT")
            if SC then txt:SetColorAndOpacity(SC(FC(1, 1, 1, 1))) end
            if txt.Font then local f = txt.Font f.Size = 16 f.TypefaceFontName = "Bold" txt.Font = f end
            txt:SetJustification(1)
            btn:AddChild(txt)
        end
        local slot = canvas:AddChildToCanvas(btn)
        if slot then
            slot:SetPosition(V2(30, 400))
            slot:SetSize(V2(120, 50))
            slot:SetZOrder(500)
        end
        btn.OnClicked:Add(function() MoveF.DoTeleport() end)
        _G.MoonState.TeleportButton = btn
    end)
end

function MoveF.RemoveTeleportButton()
    if _G.MoonState.TeleportButton and slua.isValid(_G.MoonState.TeleportButton) then
        pcall(function() _G.MoonState.TeleportButton:RemoveFromParent() end)
    end
    _G.MoonState.TeleportButton = nil
end

function MoveF.DoTeleport()
    pcall(function()
        local player = GameplayData.GetPlayerCharacter()
        if not Valid(player) then return end
        local pc = player:GetPlayerControllerSafety()
        if not Valid(pc) then return end
        local ctrlRot = pc:GetControlRotation()
        if not ctrlRot then return end
        local pRad = (ctrlRot.Pitch or 0) * math.pi / 180
        local yRad = (ctrlRot.Yaw or 0) * math.pi / 180
        local dist = _G.MoonConfig.TeleportDistance or 50
        local fx = math.cos(pRad) * math.cos(yRad) * dist * 100
        local fy = math.cos(pRad) * math.sin(yRad) * dist * 100
        local fz = -math.sin(pRad) * dist * 100
        local curLoc = player:K2_GetActorLocation()
        if curLoc then
            local FV = import("Vector")
            if FV then
                local nl = FV(curLoc.X + fx, curLoc.Y + fy, curLoc.Z + fz)
                if player.K2_SetActorLocation then player:K2_SetActorLocation(nl, false, nil, false) end
            end
        end
    end)
end

--=====================================================================================
-- GRAPHICS
--=====================================================================================

local GraphF = {}

function GraphF.Run()
    pcall(function()
        local lsg = require("client.slua.logic.setting.logic_setting_graphics")
        local gi = lsg.GetGameInstance()
        if not gi then return end
        if _G.MoonConfig.Graphics_RemoveGrass and not _G.MoonState.PrevGraphicsState.RG then
            gi:ExecuteCMD("grass.DensityScale", "0") gi:ExecuteCMD("grass.DiscardDataOnLoad", "1")
            _G.MoonState.PrevGraphicsState.RG = true
        elseif not _G.MoonConfig.Graphics_RemoveGrass and _G.MoonState.PrevGraphicsState.RG then
            gi:ExecuteCMD("grass.DensityScale", "1") gi:ExecuteCMD("grass.DiscardDataOnLoad", "0")
            _G.MoonState.PrevGraphicsState.RG = false
        end
        if _G.MoonConfig.Graphics_RemoveTrees and not _G.MoonState.PrevGraphicsState.RT then
            gi:ExecuteCMD("foliage.DensityScale", "0") gi:ExecuteCMD("r.Foliage.DensityScale", "0")
            _G.MoonState.PrevGraphicsState.RT = true
        elseif not _G.MoonConfig.Graphics_RemoveTrees and _G.MoonState.PrevGraphicsState.RT then
            gi:ExecuteCMD("foliage.DensityScale", "1") gi:ExecuteCMD("r.Foliage.DensityScale", "1")
            _G.MoonState.PrevGraphicsState.RT = false
        end
        if _G.MoonConfig.Graphics_RemoveFog and not _G.MoonState.PrevGraphicsState.RF then
            gi:ExecuteCMD("r.Fog", "0") gi:ExecuteCMD("r.VolumetricFog", "0")
            _G.MoonState.PrevGraphicsState.RF = true
        elseif not _G.MoonConfig.Graphics_RemoveFog and _G.MoonState.PrevGraphicsState.RF then
            gi:ExecuteCMD("r.Fog", "1") gi:ExecuteCMD("r.VolumetricFog", "1")
            _G.MoonState.PrevGraphicsState.RF = false
        end
        if _G.MoonConfig.Graphics_BlackSky and not _G.MoonState.PrevGraphicsState.BS then
            gi:ExecuteCMD("r.CylinderMaxDrawHeight", "9999")
            _G.MoonState.PrevGraphicsState.BS = true
        elseif not _G.MoonConfig.Graphics_BlackSky and _G.MoonState.PrevGraphicsState.BS then
            gi:ExecuteCMD("r.CylinderMaxDrawHeight", "0000")
            _G.MoonState.PrevGraphicsState.BS = false
        end
        if _G.MoonConfig.Graphics_WhiteBody and not _G.MoonState.PrevGraphicsState.WB then
            gi:ExecuteCMD("r.CharacterDiffuseOffset", "2") gi:ExecuteCMD("r.CharacterDiffusePower", "5") gi:ExecuteCMD("r.CharacterMinShadowFactor", "100")
            _G.MoonState.PrevGraphicsState.WB = true
        elseif not _G.MoonConfig.Graphics_WhiteBody and _G.MoonState.PrevGraphicsState.WB then
            gi:ExecuteCMD("r.CharacterDiffuseOffset", "0") gi:ExecuteCMD("r.CharacterDiffusePower", "1") gi:ExecuteCMD("r.CharacterMinShadowFactor", "1")
            _G.MoonState.PrevGraphicsState.WB = false
        end
        if _G.MoonConfig.Graphics_NightVision and not _G.MoonState.PrevGraphicsState.NV then
            gi:ExecuteCMD("r.Tonemapper.Sharpen", "2") gi:ExecuteCMD("r.Tonemapper.Quality", "5")
            _G.MoonState.PrevGraphicsState.NV = true
        elseif not _G.MoonConfig.Graphics_NightVision and _G.MoonState.PrevGraphicsState.NV then
            gi:ExecuteCMD("r.Tonemapper.Sharpen", "0") gi:ExecuteCMD("r.Tonemapper.Quality", "1")
            _G.MoonState.PrevGraphicsState.NV = false
        end
        if _G.MoonConfig.Graphics_NoShadow and not _G.MoonState.PrevGraphicsState.NS then
            gi:ExecuteCMD("r.ShadowQuality", "0")
            _G.MoonState.PrevGraphicsState.NS = true
        elseif not _G.MoonConfig.Graphics_NoShadow and _G.MoonState.PrevGraphicsState.NS then
            gi:ExecuteCMD("r.ShadowQuality", "3")
            _G.MoonState.PrevGraphicsState.NS = false
        end
        if _G.MoonConfig.Graphics_LowGravity and not _G.MoonState.PrevGraphicsState.LG then
            gi:ExecuteCMD("p.Chaos.Solver.SleepEnabled", "0")
            _G.MoonState.PrevGraphicsState.LG = true
        elseif not _G.MoonConfig.Graphics_LowGravity and _G.MoonState.PrevGraphicsState.LG then
            gi:ExecuteCMD("p.Chaos.Solver.SleepEnabled", "1")
            _G.MoonState.PrevGraphicsState.LG = false
        end
    end)
end

function GraphF.IpadView(player, pc)
    if not Valid(player) or not Valid(pc) then return end
    pcall(function()
        local isAiming = player.bIsWeaponAiming or player.bIsGunADS
        local v = player.CurrentVehicle
        if not Valid(v) and type(player.GetVehicle) == "function" then v = player:GetVehicle() end
        local inV = Valid(v) or player.bIsInVehicle
        local tpp = player.ThirdPersonCameraComponent
        local vcam = player.VehicleCameraComponent
        local cm = pc.PlayerCameraManager
        if isAiming then
            if type(pc.FOV) == "function" then pc:FOV(0) end
            if Valid(cm) and type(cm.UnlockFOV) == "function" then cm:UnlockFOV() end
            return
        end
        if not inV then
            if _G.MoonConfig.Ipad_Enable then
                if Valid(tpp) and tpp.FieldOfView ~= _G.MoonConfig.Ipad_FOV then tpp.FieldOfView = _G.MoonConfig.Ipad_FOV end
            else
                if Valid(tpp) and tpp.FieldOfView ~= 90 then tpp.FieldOfView = 90 end
            end
        else
            if _G.MoonConfig.Ipad_Enable then
                if Valid(vcam) and vcam.FieldOfView ~= _G.MoonConfig.Ipad_VehicleFOV then vcam.FieldOfView = _G.MoonConfig.Ipad_VehicleFOV end
            else
                if Valid(vcam) and vcam.FieldOfView ~= 90 then vcam.FieldOfView = 90 end
            end
        end
    end)
end

function GraphF.InitFPS()
    if not _G.MoonConfig.FPS_Unlock165 then return end
    if _G.MoonState.GraphicsUnlocked then return end
    pcall(function()
        local lsg = require("client.slua.logic.setting.logic_setting_graphics")
        if lsg then
            local orig = lsg.SetFPS
            lsg.SetFPS = function(gi, lvl)
                if orig then orig(gi, lvl) end
                if lvl == 8 and gi then
                    gi:ExecuteCMD("t.MaxFPS", "165")
                    gi:ExecuteCMD("r.FrameRateLimit", "165")
                end
            end
        end
    end)
    _G.MoonState.GraphicsUnlocked = true
end

--=====================================================================================
-- SKIN SYSTEM
--=====================================================================================

_G.MoonWeaponSkins = {
    [101004] = {101004, 1101004246, 1101004226, 1101004236, 1101004062, 1101004078, 1101004086, 1101004201, 1101004218},
    [101001] = {101001, 1101001276, 1101001089, 1101001213, 1101001172, 1101001127, 1101001230, 1101001241},
    [101003] = {101003, 1101003227, 1103003208, 1101003195, 1101003187, 1101003098, 1101003166, 1101003218},
    [102002] = {102002, 1102002136, 1102002043, 1102002061, 1102002424},
    [101008] = {101008, 1101008146, 1101008154, 1101008079, 1101008126, 1101008104, 1101008061, 1101008116},
    [101006] = {101006, 1101006085, 1101006061, 1101006074, 1101006043, 1101006032, 1101006084},
    [102001] = {102001, 1102001120},
    [101005] = {101005, 1101005098},
    [104003] = {104003, 1104003037},
    [104004] = {104004, 1104004035, 1104004041},
    [101101] = {101101, 1101101007},
    [101007] = {101007, 1101007071, 1101007062, 1101007046, 1101007078},
    [101012] = {101012, 1101012033},
    [101002] = {101002, 1101002081, 1101002056, 1101002029},
    [101102] = {101102, 1101102049, 1101102025, 1101102017, 1101102007, 1101102032},
    [103001] = {103001, 1103001202, 1103001191, 1103001179, 1103001146, 1103001101},
    [103002] = {103002, 1103002113, 1103002087, 1103002059, 1103002030},
    [103003] = {103003, 1103003087, 1103003079, 1103003062, 1103003051, 1103003042, 1103003030},
}

_G.MoonVehicleSkins = {
    [1903001] = {1903001, 1903220, 1903218, 1903202, 1908094, 1908095, 1903074, 1903075, 1903088, 1903089, 1903090},
    [1908001] = {1908001, 1908108, 1908109, 1908084, 1908085, 1908075, 1908077, 1908078, 1908086, 1908088, 1908089},
    [1961001] = {1961001, 1961151, 1961152, 1961147, 1961148, 1961144, 1961145, 1961137, 1961138, 1961062, 1961063, 1961064},
    [1907002] = {1907002, 1907058, 1907054, 1907059, 1907053, 1907040, 1907041},
    [1915004] = {1915004, 1915021, 1915022, 1915008, 1915009},
}

local SkinF = {}

function SkinF.ApplyWeaponSkins(player)
    if not _G.MoonConfig.Skin_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local wm = player:GetWeaponManager()
        if not Valid(wm) then return end
        local skinMap = {
            [101004] = {list = _G.MoonWeaponSkins[101004], key = "Skin_M416"},
            [101001] = {list = _G.MoonWeaponSkins[101001], key = "Skin_AKM"},
            [101003] = {list = _G.MoonWeaponSkins[101003], key = "Skin_SCAR"},
            [101008] = {list = _G.MoonWeaponSkins[101008], key = "Skin_M762"},
            [101006] = {list = _G.MoonWeaponSkins[101006], key = "Skin_AUG"},
            [102002] = {list = _G.MoonWeaponSkins[102002], key = "Skin_UMP"},
            [102001] = {list = _G.MoonWeaponSkins[102001], key = "Skin_UZI"},
            [101005] = {list = _G.MoonWeaponSkins[101005], key = "Skin_Groza"},
            [104003] = {list = _G.MoonWeaponSkins[104003], key = "Skin_S12K"},
            [104004] = {list = _G.MoonWeaponSkins[104004], key = "Skin_DBS"},
            [101101] = {list = _G.MoonWeaponSkins[101101], key = "Skin_ASM"},
            [101007] = {list = _G.MoonWeaponSkins[101007], key = "Skin_QBZ"},
            [101012] = {list = _G.MoonWeaponSkins[101012], key = "Skin_Honey"},
            [101002] = {list = _G.MoonWeaponSkins[101002], key = "Skin_M16A4"},
            [101102] = {list = _G.MoonWeaponSkins[101102], key = "Skin_ACE32"},
            [103001] = {list = _G.MoonWeaponSkins[103001], key = "Skin_Kar98k"},
            [103002] = {list = _G.MoonWeaponSkins[103002], key = "Skin_M24"},
            [103003] = {list = _G.MoonWeaponSkins[103003], key = "Skin_AWM"},
        }
        for slot = 1, 3 do
            local w = wm:GetInventoryWeaponByPropSlot(slot)
            if Valid(w) then
                local wID = w:GetWeaponID()
                local entry = skinMap[wID]
                if entry and entry.list then
                    local idx = _G.MoonConfig[entry.key] or 1
                    local skinID = entry.list[idx] or entry.list[1]
                    if skinID and w.synData then
                        local sd = w.synData:Get(7)
                        if sd and sd.defineID and sd.defineID.TypeSpecificID ~= skinID then
                            sd.defineID.TypeSpecificID = skinID
                            w.synData:Set(7, sd)
                            if w.DelayHandleAvatarMeshChanged then pcall(function() w:DelayHandleAvatarMeshChanged() end) end
                        end
                    end
                end
            end
        end
    end)
end

function SkinF.ApplyVehicleSkins(player)
    if not _G.MoonConfig.Skin_Enable then return end
    if not Valid(player) then return end
    pcall(function()
        local v = player.CurrentVehicle
        if not Valid(v) and type(player.GetVehicle) == "function" then v = player:GetVehicle() end
        if not Valid(v) then return end
        local av = v.VehicleAvatar or v.VehicleAvatarComponent_BP
        if not Valid(av) then return end
        local did = nil
        pcall(function() did = tostring(av:GetDefaultAvatarID() or "") end)
        if not did then return end
        local mapping = {
            ["1903001"] = {list = _G.MoonVehicleSkins[1903001], key = "Skin_Dacia"},
            ["1908001"] = {list = _G.MoonVehicleSkins[1908001], key = "Skin_UAZ"},
            ["1961001"] = {list = _G.MoonVehicleSkins[1961001], key = "Skin_Coupe"},
            ["1907002"] = {list = _G.MoonVehicleSkins[1907002], key = "Skin_Buggy"},
            ["1915004"] = {list = _G.MoonVehicleSkins[1915004], key = "Skin_Mirado"},
        }
        for base, entry in pairs(mapping) do
            if did:find(base) then
                local idx = _G.MoonConfig[entry.key] or 1
                local skinID = entry.list[idx] or entry.list[1]
                if skinID and av.ChangeItemAvatar then
                    pcall(function() av:ChangeItemAvatar(skinID, true) end)
                end
                break
            end
        end
    end)
end

--=====================================================================================
-- WATERMARK
--=====================================================================================

local function CreateWatermark()
    if _G.MoonState.Watermark and slua.isValid(_G.MoonState.Watermark) then return end
    pcall(function()
        local InGameUITools = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        local MainUI = InGameUITools.GetMainControlBaseUI()
        if not MainUI or not slua.isValid(MainUI) then return end
        local canvas = MainUI.CanvasPanel_0
        if not canvas or not slua.isValid(canvas) then return end
        local container = CGame:NewObjectFromPath("/Script/UMG.CanvasPanel", canvas)
        if not container or not slua.isValid(container) then return end
        local FC = import("LinearColor")
        local V2 = import("Vector2D")
        local SC = import("SlateColor")
        local title = CGame:NewObjectFromPath("/Script/UMG.TextBlock", container)
        if title and slua.isValid(title) then
            title:SetText("MOON ENGINE")
            if SC then title:SetColorAndOpacity(SC(FC(0.7, 0.3, 1.0, 1.0))) end
            if title.Font then local f = title.Font f.Size = 22 f.TypefaceFontName = "Bold" title.Font = f end
            title:SetJustification(1)
            local s = container:AddChildToCanvas(title)
            if s then s:SetAutoSize(true) s:SetAlignment(V2(0.5, 0.5)) s:SetPosition(V2(0, 0)) end
        end
        local sub = CGame:NewObjectFromPath("/Script/UMG.TextBlock", container)
        if sub and slua.isValid(sub) then
            sub:SetText("@destroyerr1558")
            if SC then sub:SetColorAndOpacity(SC(FC(0.9, 0.6, 1.0, 1.0))) end
            if sub.Font then local f = sub.Font f.Size = 12 sub.Font = f end
            sub:SetJustification(1)
            local s = container:AddChildToCanvas(sub)
            if s then s:SetAutoSize(true) s:SetAlignment(V2(0.5, 0.5)) s:SetPosition(V2(0, 24)) end
        end
        local ms = canvas:AddChildToCanvas(container)
        if ms then
            ms:SetPosition(V2(960, 60))
            ms:SetSize(V2(300, 60))
            ms:SetZOrder(9999)
        end
        _G.MoonState.Watermark = container
    end)
end

--=====================================================================================
-- MENU (5 KATEGORİ)
--=====================================================================================

local function InitMenu()
    if _G.MoonMenuInitialized then return end
    _G.MoonMenuInitialized = true

    local FakeTextMap = {
        [999000] = "MOON ENGINE",
        [999001] = "ESP",
        [999002] = "AIMBOT",
        [999003] = "COMBAT",
        [999004] = "SKIN",
        [999005] = "RİSKLİ OZELLİKLER",
    }
   
     local LocUtil = _G.LocUtil
    if not LocUtil and package.loaded["client.common.LocUtil"] then LocUtil = require("client.common.LocUtil") end
    if LocUtil and not LocUtil._MoonHooked then
        local funcs = {"GetLocalizeResStr", "GetText", "GetTextByID", "GetLocalText", "GetLocalizeStr"}
        for _, fn in ipairs(funcs) do
            if LocUtil[fn] then
                local orig = LocUtil[fn]
                LocUtil[fn] = function(id)
                    if FakeTextMap[id] then return FakeTextMap[id] end
                    if type(id) == "string" and not tonumber(id) then return id end
                    if orig then return orig(id) end
                    return tostring(id)
                end
            end
        end
        LocUtil._MoonHooked = true
    end

    local SettingPageDefine = require("client.logic.NewSetting.SettingPageDefine")
    local SettingCatalog = require("client.logic.NewSetting.SettingCatalog")

    if not SettingPageDefine.MoonMenu then
        local AM = require("client.slua.umg.NewSetting.Item.AliasMap")

        local StackESP = {
            {Key = "ME_ESP_Enable", UI = AM.Switcher, Text = "ESP Ana", GetFunc = function() return _G.MoonConfig.ESP_Enable end, SetFunc = function(c,v) _G.MoonConfig.ESP_Enable = v return true end},
            {Key = "ME_ESP_Box", UI = AM.Switcher, Text = "Kutu Göster", GetFunc = function() return _G.MoonConfig.ESP_Box end, SetFunc = function(c,v) _G.MoonConfig.ESP_Box = v return true end},
            {Key = "ME_ESP_Name", UI = AM.Switcher, Text = "İsim", GetFunc = function() return _G.MoonConfig.ESP_Name end, SetFunc = function(c,v) _G.MoonConfig.ESP_Name = v return true end},
            {Key = "ME_ESP_Dist", UI = AM.Switcher, Text = "Mesafe", GetFunc = function() return _G.MoonConfig.ESP_Distance end, SetFunc = function(c,v) _G.MoonConfig.ESP_Distance = v return true end},
            {Key = "ME_ESP_HP", UI = AM.Switcher, Text = "Can", GetFunc = function() return _G.MoonConfig.ESP_HP end, SetFunc = function(c,v) _G.MoonConfig.ESP_HP = v return true end},
            {Key = "ME_ESP_Team", UI = AM.Switcher, Text = "Takım Rengi", GetFunc = function() return _G.MoonConfig.ESP_Team end, SetFunc = function(c,v) _G.MoonConfig.ESP_Team = v return true end},
            {Key = "ME_ESP_Weapon", UI = AM.Switcher, Text = "Silah", GetFunc = function() return _G.MoonConfig.ESP_Weapon end, SetFunc = function(c,v) _G.MoonConfig.ESP_Weapon = v return true end},
            {Key = "ME_ESP_Line", UI = AM.Switcher, Text = "Çizgi", GetFunc = function() return _G.MoonConfig.ESP_Line end, SetFunc = function(c,v) _G.MoonConfig.ESP_Line = v return true end},
            {Key = "ME_ESP_Count", UI = AM.Switcher, Text = "Sayaç", GetFunc = function() return _G.MoonConfig.ESP_Count end, SetFunc = function(c,v) _G.MoonConfig.ESP_Count = v return true end},
            {Key = "ME_ESP_Skeleton", UI = AM.Switcher, Text = "İskelet", GetFunc = function() return _G.MoonConfig.ESP_Skeleton end, SetFunc = function(c,v) _G.MoonConfig.ESP_Skeleton = v return true end},
            {Key = "ME_ESP_Outline", UI = AM.Switcher, Text = "Outline", GetFunc = function() return _G.MoonConfig.ESP_Outline end, SetFunc = function(c,v) _G.MoonConfig.ESP_Outline = v return true end},
            {Key = "ME_ESP_MaxDist", UI = AM.Slider, Text = "Maksimum Mesafe", MinValue = 100, MaxValue = 800, min = 100, max = 800, GetFunc = function() return _G.MoonConfig.ESP_MaxDistance end, SetFunc = function(c,v) _G.MoonConfig.ESP_MaxDistance = v return true end},
            {Key = "ME_ESP_Item", UI = AM.Switcher, Text = "Eşya ESP", GetFunc = function() return _G.MoonConfig.ESP_Item end, SetFunc = function(c,v) _G.MoonConfig.ESP_Item = v return true end},
            {Key = "ME_ESP_Vehicle", UI = AM.Switcher, Text = "Araç ESP", GetFunc = function() return _G.MoonConfig.ESP_Vehicle end, SetFunc = function(c,v) _G.MoonConfig.ESP_Vehicle = v return true end},
            {Key = "ME_ESP_Bomb", UI = AM.Switcher, Text = "Bomba ESP", GetFunc = function() return _G.MoonConfig.ESP_Bomb end, SetFunc = function(c,v) _G.MoonConfig.ESP_Bomb = v return true end},
            {Key = "ME_ESP_AimWarn", UI = AM.Switcher, Text = "Düşman Nişan Uyarı", GetFunc = function() return _G.MoonConfig.ESP_AimWarning end, SetFunc = function(c,v) _G.MoonConfig.ESP_AimWarning = v return true end},
        }

        local StackAimbot = {
            {Key = "ME_Aim_Enable", UI = AM.Switcher, Text = "Aimbot Ana", GetFunc = function() return _G.MoonConfig.Aimbot_Enable end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Enable = v return true end},
            {Key = "ME_Aim_FOV", UI = AM.Slider, Text = "FOV", MinValue = 1, MaxValue = 100, min = 1, max = 100, GetFunc = function() return _G.MoonConfig.Aimbot_FOV end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_FOV = v return true end},
            {Key = "ME_Aim_Speed", UI = AM.Slider, Text = "Hız", MinValue = 1, MaxValue = 100, min = 1, max = 100, GetFunc = function() return _G.MoonConfig.Aimbot_Speed end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Speed = v return true end},
            {Key = "ME_Aim_Bone", UI = AM.Slider, Text = "Bone (1-4)", MinValue = 1, MaxValue = 4, min = 1, max = 4, GetFunc = function() return _G.MoonConfig.Aimbot_Bone end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Bone = v return true end},
            {Key = "ME_Aim_MaxDist", UI = AM.Slider, Text = "Maksimum Mesafe", MinValue = 50, MaxValue = 500, min = 50, max = 500, GetFunc = function() return _G.MoonConfig.Aimbot_MaxDistance end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_MaxDistance = v return true end},
            {Key = "ME_Aim_VisCheck", UI = AM.Switcher, Text = "Duvar Kontrol", GetFunc = function() return _G.MoonConfig.Aimbot_VisCheck end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_VisCheck = v return true end},
            {Key = "ME_Aim_IgKnock", UI = AM.Switcher, Text = "Knock Yok Say", GetFunc = function() return _G.MoonConfig.Aimbot_IgnoreKnock end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_IgnoreKnock = v return true end},
            {Key = "ME_Aim_IgBot", UI = AM.Switcher, Text = "Bot Yok Say", GetFunc = function() return _G.MoonConfig.Aimbot_IgnoreBot end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_IgnoreBot = v return true end},
            {Key = "ME_Aim_Priority", UI = AM.Slider, Text = "Öncelik (1-4)", MinValue = 1, MaxValue = 4, min = 1, max = 4, GetFunc = function() return _G.MoonConfig.Aimbot_Priority end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Priority = v return true end},
            {Key = "ME_Aim_Pred", UI = AM.Slider, Text = "Tahmin", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return _G.MoonConfig.Aimbot_Prediction end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Prediction = v return true end},
            {Key = "ME_Aim_Recoil", UI = AM.Slider, Text = "Geri Tepme Telafi", MinValue = 0, MaxValue = 50, min = 0, max = 50, GetFunc = function() return _G.MoonConfig.Aimbot_RecoilComp end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_RecoilComp = v return true end},
            {Key = "ME_Aim_SG", UI = AM.Switcher, Text = "Shotgun Aimbot", GetFunc = function() return _G.MoonConfig.Aimbot_Shotgun end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Shotgun = v return true end},
            {Key = "ME_Aim_Sniper", UI = AM.Switcher, Text = "Sniper Aimbot", GetFunc = function() return _G.MoonConfig.Aimbot_Sniper end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Sniper = v return true end},
            {Key = "ME_Aim_Scope", UI = AM.Switcher, Text = "Scope Aimbot", GetFunc = function() return _G.MoonConfig.Aimbot_Scope end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Scope = v return true end},
            {Key = "ME_Aim_Hip", UI = AM.Switcher, Text = "Hipfire Aimbot", GetFunc = function() return _G.MoonConfig.Aimbot_Hipfire end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Hipfire = v return true end},
            {Key = "ME_Aim_Mortar", UI = AM.Switcher, Text = "Havan Aimbot", GetFunc = function() return _G.MoonConfig.Aimbot_Mortar end, SetFunc = function(c,v) _G.MoonConfig.Aimbot_Mortar = v return true end},
            {Key = "ME_Aim_AutoHead", UI = AM.Switcher, Text = "Auto Head", GetFunc = function() return _G.MoonConfig.AutoHead_Enable end, SetFunc = function(c,v) _G.MoonConfig.AutoHead_Enable = v return true end},
            {Key = "ME_FOV_Circle", UI = AM.Switcher, Text = "FOV Çember", GetFunc = function() return _G.MoonConfig.FOVCircle_Enable end, SetFunc = function(c,v) _G.MoonConfig.FOVCircle_Enable = v return true end},
            {Key = "ME_FOV_Color", UI = AM.Slider, Text = "FOV Çember Renk (1-7)", MinValue = 1, MaxValue = 7, min = 1, max = 7, GetFunc = function() return _G.MoonConfig.FOVCircle_Color end, SetFunc = function(c,v) _G.MoonConfig.FOVCircle_Color = v return true end},
        }

        local StackCombat = {
            {Key = "ME_HRecoil", UI = AM.Switcher, Text = "Yatay Geri Tepme", GetFunc = function() return _G.MoonConfig.Weapon_HRecoil end, SetFunc = function(c,v) _G.MoonConfig.Weapon_HRecoil = v return true end},
            {Key = "ME_HRecoilVal", UI = AM.Slider, Text = "Yatay Değer", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.Weapon_HRecoilValue * 100) end, SetFunc = function(c,v) _G.MoonConfig.Weapon_HRecoilValue = v / 100.0 return true end},
            {Key = "ME_VRecoil", UI = AM.Switcher, Text = "Dikey Geri Tepme", GetFunc = function() return _G.MoonConfig.Weapon_VRecoil end, SetFunc = function(c,v) _G.MoonConfig.Weapon_VRecoil = v return true end},
            {Key = "ME_VRecoilVal", UI = AM.Slider, Text = "Dikey Değer", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.Weapon_VRecoilValue * 100) end, SetFunc = function(c,v) _G.MoonConfig.Weapon_VRecoilValue = v / 100.0 return true end},
            {Key = "ME_NoRecoil", UI = AM.Switcher, Text = "No Recoil", GetFunc = function() return _G.MoonConfig.NoRecoil_Enable end, SetFunc = function(c,v) _G.MoonConfig.NoRecoil_Enable = v return true end},
            {Key = "ME_LessShake", UI = AM.Switcher, Text = "Az Sallanma", GetFunc = function() return _G.MoonConfig.Weapon_LessShake end, SetFunc = function(c,v) _G.MoonConfig.Weapon_LessShake = v return true end},
            {Key = "ME_Accuracy", UI = AM.Switcher, Text = "Doğruluk", GetFunc = function() return _G.MoonConfig.Weapon_Accuracy end, SetFunc = function(c,v) _G.MoonConfig.Weapon_Accuracy = v return true end},
            {Key = "ME_Crosshair", UI = AM.Switcher, Text = "Küçük Nişangah", GetFunc = function() return _G.MoonConfig.Weapon_Crosshair end, SetFunc = function(c,v) _G.MoonConfig.Weapon_Crosshair = v return true end},
            {Key = "ME_XEffect", UI = AM.Switcher, Text = "X Effect", GetFunc = function() return _G.MoonConfig.XEffect_Enable end, SetFunc = function(c,v) _G.MoonConfig.XEffect_Enable = v return true end},
            {Key = "ME_XEffectVal", UI = AM.Slider, Text = "X Effect Değeri", MinValue = 1, MaxValue = 100, min = 1, max = 100, GetFunc = function() return _G.MoonConfig.XEffect_Value end, SetFunc = function(c,v) _G.MoonConfig.XEffect_Value = v return true end},
            {Key = "ME_Magic", UI = AM.Switcher, Text = "Magic Bullet", GetFunc = function() return _G.MoonConfig.MagicBullet_Enable end, SetFunc = function(c,v) _G.MoonConfig.MagicBullet_Enable = v return true end},
            {Key = "ME_MagicHead", UI = AM.Slider, Text = "Kafa Hasarı", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.MagicBullet_Head * 20) end, SetFunc = function(c,v) _G.MoonConfig.MagicBullet_Head = v / 20.0 return true end},
            {Key = "ME_MagicBody", UI = AM.Slider, Text = "Gövde Hasarı", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.MagicBullet_Body * 20) end, SetFunc = function(c,v) _G.MoonConfig.MagicBullet_Body = v / 20.0 return true end},
            {Key = "ME_MagicLegs", UI = AM.Slider, Text = "Bacak Hasarı", MinValue = 0, MaxValue = 100, min = 0, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.MagicBullet_Legs * 20) end, SetFunc = function(c,v) _G.MoonConfig.MagicBullet_Legs = v / 20.0 return true end},
            {Key = "ME_RapidFire", UI = AM.Switcher, Text = "Rapid Fire", GetFunc = function() return _G.MoonConfig.RapidFire_Enable end, SetFunc = function(c,v) _G.MoonConfig.RapidFire_Enable = v return true end},
            {Key = "ME_InstantReload", UI = AM.Switcher, Text = "Anlık Şarjör", GetFunc = function() return _G.MoonConfig.InstantReload_Enable end, SetFunc = function(c,v) _G.MoonConfig.InstantReload_Enable = v return true end},
            {Key = "ME_InfiniteAmmo", UI = AM.Switcher, Text = "Sınırsız Mermi", GetFunc = function() return _G.MoonConfig.InfiniteAmmo_Enable end, SetFunc = function(c,v) _G.MoonConfig.InfiniteAmmo_Enable = v return true end},
            {Key = "ME_OneShot", UI = AM.Switcher, Text = "Tek Vuruş Kill", GetFunc = function() return _G.MoonConfig.OneShot_Enable end, SetFunc = function(c,v) _G.MoonConfig.OneShot_Enable = v return true end},
            {Key = "ME_GodMode", UI = AM.Switcher, Text = "God Mode", GetFunc = function() return _G.MoonConfig.GodMode_Enable end, SetFunc = function(c,v) _G.MoonConfig.GodMode_Enable = v return true end},
        }
        
  local StackSkin = {
            {Key = "ME_Skin_Enable", UI = AM.Switcher, Text = "Skin Sistemi", GetFunc = function() return _G.MoonConfig.Skin_Enable end, SetFunc = function(c,v) _G.MoonConfig.Skin_Enable = v return true end},
            {Key = "ME_Skin_M416", UI = AM.Slider, Text = "M416", MinValue = 1, MaxValue = 9, min = 1, max = 9, GetFunc = function() return _G.MoonConfig.Skin_M416 end, SetFunc = function(c,v) _G.MoonConfig.Skin_M416 = v return true end},
            {Key = "ME_Skin_AKM", UI = AM.Slider, Text = "AKM", MinValue = 1, MaxValue = 8, min = 1, max = 8, GetFunc = function() return _G.MoonConfig.Skin_AKM end, SetFunc = function(c,v) _G.MoonConfig.Skin_AKM = v return true end},
            {Key = "ME_Skin_SCAR", UI = AM.Slider, Text = "SCAR", MinValue = 1, MaxValue = 8, min = 1, max = 8, GetFunc = function() return _G.MoonConfig.Skin_SCAR end, SetFunc = function(c,v) _G.MoonConfig.Skin_SCAR = v return true end},
            {Key = "ME_Skin_M762", UI = AM.Slider, Text = "M762", MinValue = 1, MaxValue = 8, min = 1, max = 8, GetFunc = function() return _G.MoonConfig.Skin_M762 end, SetFunc = function(c,v) _G.MoonConfig.Skin_M762 = v return true end},
            {Key = "ME_Skin_AUG", UI = AM.Slider, Text = "AUG", MinValue = 1, MaxValue = 7, min = 1, max = 7, GetFunc = function() return _G.MoonConfig.Skin_AUG end, SetFunc = function(c,v) _G.MoonConfig.Skin_AUG = v return true end},
            {Key = "ME_Skin_UMP", UI = AM.Slider, Text = "UMP", MinValue = 1, MaxValue = 5, min = 1, max = 5, GetFunc = function() return _G.MoonConfig.Skin_UMP end, SetFunc = function(c,v) _G.MoonConfig.Skin_UMP = v return true end},
            {Key = "ME_Skin_UZI", UI = AM.Slider, Text = "UZI", MinValue = 1, MaxValue = 2, min = 1, max = 2, GetFunc = function() return _G.MoonConfig.Skin_UZI end, SetFunc = function(c,v) _G.MoonConfig.Skin_UZI = v return true end},
            {Key = "ME_Skin_Groza", UI = AM.Slider, Text = "Groza", MinValue = 1, MaxValue = 2, min = 1, max = 2, GetFunc = function() return _G.MoonConfig.Skin_Groza end, SetFunc = function(c,v) _G.MoonConfig.Skin_Groza = v return true end},
            {Key = "ME_Skin_S12K", UI = AM.Slider, Text = "S12K", MinValue = 1, MaxValue = 2, min = 1, max = 2, GetFunc = function() return _G.MoonConfig.Skin_S12K end, SetFunc = function(c,v) _G.MoonConfig.Skin_S12K = v return true end},
            {Key = "ME_Skin_DBS", UI = AM.Slider, Text = "DBS", MinValue = 1, MaxValue = 3, min = 1, max = 3, GetFunc = function() return _G.MoonConfig.Skin_DBS end, SetFunc = function(c,v) _G.MoonConfig.Skin_DBS = v return true end},
            {Key = "ME_Skin_ASM", UI = AM.Slider, Text = "ASM", MinValue = 1, MaxValue = 2, min = 1, max = 2, GetFunc = function() return _G.MoonConfig.Skin_ASM end, SetFunc = function(c,v) _G.MoonConfig.Skin_ASM = v return true end},
            {Key = "ME_Skin_QBZ", UI = AM.Slider, Text = "QBZ", MinValue = 1, MaxValue = 5, min = 1, max = 5, GetFunc = function() return _G.MoonConfig.Skin_QBZ end, SetFunc = function(c,v) _G.MoonConfig.Skin_QBZ = v return true end},
            {Key = "ME_Skin_Honey", UI = AM.Slider, Text = "Honey", MinValue = 1, MaxValue = 2, min = 1, max = 2, GetFunc = function() return _G.MoonConfig.Skin_Honey end, SetFunc = function(c,v) _G.MoonConfig.Skin_Honey = v return true end},
            {Key = "ME_Skin_M16A4", UI = AM.Slider, Text = "M16A4", MinValue = 1, MaxValue = 3, min = 1, max = 3, GetFunc = function() return _G.MoonConfig.Skin_M16A4 end, SetFunc = function(c,v) _G.MoonConfig.Skin_M16A4 = v return true end},
            {Key = "ME_Skin_ACE32", UI = AM.Slider, Text = "ACE32", MinValue = 1, MaxValue = 5, min = 1, max = 5, GetFunc = function() return _G.MoonConfig.Skin_ACE32 end, SetFunc = function(c,v) _G.MoonConfig.Skin_ACE32 = v return true end},
            {Key = "ME_Skin_Kar", UI = AM.Slider, Text = "Kar98K", MinValue = 1, MaxValue = 6, min = 1, max = 6, GetFunc = function() return _G.MoonConfig.Skin_Kar98k end, SetFunc = function(c,v) _G.MoonConfig.Skin_Kar98k = v return true end},
            {Key = "ME_Skin_M24", UI = AM.Slider, Text = "M24", MinValue = 1, MaxValue = 5, min = 1, max = 5, GetFunc = function() return _G.MoonConfig.Skin_M24 end, SetFunc = function(c,v) _G.MoonConfig.Skin_M24 = v return true end},
            {Key = "ME_Skin_AWM", UI = AM.Slider, Text = "AWM", MinValue = 1, MaxValue = 6, min = 1, max = 6, GetFunc = function() return _G.MoonConfig.Skin_AWM end, SetFunc = function(c,v) _G.MoonConfig.Skin_AWM = v return true end},
            {Key = "ME_Skin_Dacia", UI = AM.Slider, Text = "Dacia", MinValue = 1, MaxValue = 11, min = 1, max = 11, GetFunc = function() return _G.MoonConfig.Skin_Dacia end, SetFunc = function(c,v) _G.MoonConfig.Skin_Dacia = v return true end},
            {Key = "ME_Skin_UAZ", UI = AM.Slider, Text = "UAZ", MinValue = 1, MaxValue = 11, min = 1, max = 11, GetFunc = function() return _G.MoonConfig.Skin_UAZ end, SetFunc = function(c,v) _G.MoonConfig.Skin_UAZ = v return true end},
            {Key = "ME_Skin_Coupe", UI = AM.Slider, Text = "Coupe", MinValue = 1, MaxValue = 12, min = 1, max = 12, GetFunc = function() return _G.MoonConfig.Skin_Coupe end, SetFunc = function(c,v) _G.MoonConfig.Skin_Coupe = v return true end},
            {Key = "ME_Skin_Buggy", UI = AM.Slider, Text = "Buggy", MinValue = 1, MaxValue = 7, min = 1, max = 7, GetFunc = function() return _G.MoonConfig.Skin_Buggy end, SetFunc = function(c,v) _G.MoonConfig.Skin_Buggy = v return true end},
            {Key = "ME_Skin_Mirado", UI = AM.Slider, Text = "Mirado", MinValue = 1, MaxValue = 5, min = 1, max = 5, GetFunc = function() return _G.MoonConfig.Skin_Mirado end, SetFunc = function(c,v) _G.MoonConfig.Skin_Mirado = v return true end},
        }

        local StackMoveRisk = {
            {Key = "ME_Fly", UI = AM.Switcher, Text = "UÇMA MODU", GetFunc = function() return _G.MoonConfig.Fly_Enable end, SetFunc = function(c,v) _G.MoonConfig.Fly_Enable = v return true end},
            {Key = "ME_FlySpeed", UI = AM.Slider, Text = "Uçma Hızı", MinValue = 100, MaxValue = 5000, min = 100, max = 5000, GetFunc = function() return _G.MoonConfig.Fly_Speed end, SetFunc = function(c,v) _G.MoonConfig.Fly_Speed = v return true end},
            {Key = "ME_Fly_Up", UI = AM.Switcher, Text = "Yukarı Çık (Space)", GetFunc = function() return _G.MoonConfig.Fly_UpKey end, SetFunc = function(c,v) _G.MoonConfig.Fly_UpKey = v return true end},
            {Key = "ME_Fly_Down", UI = AM.Switcher, Text = "Aşağı İn", GetFunc = function() return _G.MoonConfig.Fly_DownKey end, SetFunc = function(c,v) _G.MoonConfig.Fly_DownKey = v return true end},
            {Key = "ME_Fly_Joystick", UI = AM.Switcher, Text = "Joystick Yön", GetFunc = function() return _G.MoonConfig.Fly_Joystick end, SetFunc = function(c,v) _G.MoonConfig.Fly_Joystick = v return true end},
            {Key = "ME_Fly_AutoHover", UI = AM.Switcher, Text = "Auto Hover", GetFunc = function() return _G.MoonConfig.Fly_AutoHover end, SetFunc = function(c,v) _G.MoonConfig.Fly_AutoHover = v return true end},
            {Key = "ME_Fly_NoClip", UI = AM.Switcher, Text = "Fly NoClip", GetFunc = function() return _G.MoonConfig.Fly_NoClip end, SetFunc = function(c,v) _G.MoonConfig.Fly_NoClip = v return true end},
            {Key = "ME_Speed", UI = AM.Switcher, Text = "HIZ ARTIRMA", GetFunc = function() return _G.MoonConfig.Speed_Enable end, SetFunc = function(c,v) _G.MoonConfig.Speed_Enable = v return true end},
            {Key = "ME_SpeedVal", UI = AM.Slider, Text = "Hız Değeri", MinValue = 100, MaxValue = 5000, min = 100, max = 5000, GetFunc = function() return _G.MoonConfig.Speed_Value end, SetFunc = function(c,v) _G.MoonConfig.Speed_Value = v return true end},
            {Key = "ME_SuperJump", UI = AM.Switcher, Text = "Süper Zıplama", GetFunc = function() return _G.MoonConfig.SuperJump_Enable end, SetFunc = function(c,v) _G.MoonConfig.SuperJump_Enable = v return true end},
            {Key = "ME_SuperJumpVal", UI = AM.Slider, Text = "Zıplama Gücü", MinValue = 500, MaxValue = 8000, min = 500, max = 8000, GetFunc = function() return _G.MoonConfig.SuperJump_Value end, SetFunc = function(c,v) _G.MoonConfig.SuperJump_Value = v return true end},
            {Key = "ME_AirJump", UI = AM.Switcher, Text = "Havada Zıplama", GetFunc = function() return _G.MoonConfig.AirJump_Enable end, SetFunc = function(c,v) _G.MoonConfig.AirJump_Enable = v return true end},
            {Key = "ME_AirJumpCnt", UI = AM.Slider, Text = "Zıplama Sayısı", MinValue = 1, MaxValue = 10, min = 1, max = 10, GetFunc = function() return _G.MoonConfig.AirJump_Count end, SetFunc = function(c,v) _G.MoonConfig.AirJump_Count = v return true end},
            {Key = "ME_Teleport", UI = AM.Switcher, Text = "TELEPORT", GetFunc = function() return _G.MoonConfig.Teleport_Enable end, SetFunc = function(c,v) _G.MoonConfig.Teleport_Enable = v return true end},
            {Key = "ME_TeleDist", UI = AM.Slider, Text = "Teleport Mesafe", MinValue = 10, MaxValue = 200, min = 10, max = 200, GetFunc = function() return _G.MoonConfig.TeleportDistance end, SetFunc = function(c,v) _G.MoonConfig.TeleportDistance = v return true end},
            {Key = "ME_NoClip", UI = AM.Switcher, Text = "NoClip (Duvardan Geç)", GetFunc = function() return _G.MoonConfig.NoClip_Enable end, SetFunc = function(c,v) _G.MoonConfig.NoClip_Enable = v return true end},
            {Key = "ME_WallClimb", UI = AM.Switcher, Text = "Duvar Tırmanma", GetFunc = function() return _G.MoonConfig.WallClimb_Enable end, SetFunc = function(c,v) _G.MoonConfig.WallClimb_Enable = v return true end},
            {Key = "ME_WaterWalk", UI = AM.Switcher, Text = "Suda Yürü", GetFunc = function() return _G.MoonConfig.WaterWalk_Enable end, SetFunc = function(c,v) _G.MoonConfig.WaterWalk_Enable = v return true end},
            {Key = "ME_VehFly", UI = AM.Switcher, Text = "Araç Uçma", GetFunc = function() return _G.MoonConfig.VehicleFly_Enable end, SetFunc = function(c,v) _G.MoonConfig.VehicleFly_Enable = v return true end},
            {Key = "ME_VehFlySpeed", UI = AM.Slider, Text = "Araç Uçma Hızı", MinValue = 500, MaxValue = 5000, min = 500, max = 5000, GetFunc = function() return _G.MoonConfig.VehicleFly_Speed end, SetFunc = function(c,v) _G.MoonConfig.VehicleFly_Speed = v return true end},
            {Key = "ME_VehSpeed", UI = AM.Switcher, Text = "Araç Hızı", GetFunc = function() return _G.MoonConfig.VehicleSpeed_Enable end, SetFunc = function(c,v) _G.MoonConfig.VehicleSpeed_Enable = v return true end},
            {Key = "ME_VehSpeedVal", UI = AM.Slider, Text = "Araç Hız Değeri", MinValue = 500, MaxValue = 8000, min = 500, max = 8000, GetFunc = function() return _G.MoonConfig.VehicleSpeed_Value end, SetFunc = function(c,v) _G.MoonConfig.VehicleSpeed_Value = v return true end},
            {Key = "ME_Shrink", UI = AM.Switcher, Text = "Küçül", GetFunc = function() return _G.MoonConfig.Shrink_Enable end, SetFunc = function(c,v) _G.MoonConfig.Shrink_Enable = v return true end},
            {Key = "ME_ShrinkVal", UI = AM.Slider, Text = "Küçülme Oranı", MinValue = 30, MaxValue = 100, min = 30, max = 100, GetFunc = function() return math.floor(_G.MoonConfig.Shrink_Value * 100) end, SetFunc = function(c,v) _G.MoonConfig.Shrink_Value = v / 100.0 return true end},
            {Key = "ME_Giant", UI = AM.Switcher, Text = "Büyü", GetFunc = function() return _G.MoonConfig.Giant_Enable end, SetFunc = function(c,v) _G.MoonConfig.Giant_Enable = v return true end},
            {Key = "ME_GiantVal", UI = AM.Slider, Text = "Büyüme Oranı", MinValue = 100, MaxValue = 300, min = 100, max = 300, GetFunc = function() return math.floor(_G.MoonConfig.Giant_Value * 100) end, SetFunc = function(c,v) _G.MoonConfig.Giant_Value = v / 100.0 return true end},
            {Key = "ME_Freeze", UI = AM.Switcher, Text = "Freeze All (Dondur)", GetFunc = function() return _G.MoonConfig.FreezeAll_Enable end, SetFunc = function(c,v) _G.MoonConfig.FreezeAll_Enable = v return true end},
            {Key = "ME_AutoLoot", UI = AM.Switcher, Text = "Auto Loot", GetFunc = function() return _G.MoonConfig.AutoLoot_Enable end, SetFunc = function(c,v) _G.MoonConfig.AutoLoot_Enable = v return true end},
            {Key = "ME_InstantRevive", UI = AM.Switcher, Text = "Instant Revive", GetFunc = function() return _G.MoonConfig.InstantRevive_Enable end, SetFunc = function(c,v) _G.MoonConfig.InstantRevive_Enable = v return true end},
            {Key = "ME_AntiKnock", UI = AM.Switcher, Text = "Anti Knock", GetFunc = function() return _G.MoonConfig.AntiKnock_Enable end, SetFunc = function(c,v) _G.MoonConfig.AntiKnock_Enable = v return true end},
            {Key = "ME_Invisible", UI = AM.Switcher, Text = "Invisible (Görünmez)", GetFunc = function() return _G.MoonConfig.Invisible_Enable end, SetFunc = function(c,v) _G.MoonConfig.Invisible_Enable = v return true end},
            {Key = "ME_Silent", UI = AM.Switcher, Text = "Silent Aim", GetFunc = function() return _G.MoonConfig.SilentAim_Enable end, SetFunc = function(c,v) _G.MoonConfig.SilentAim_Enable = v return true end},
            {Key = "ME_RemoveGrass", UI = AM.Switcher, Text = "Çimen Kaldır", GetFunc = function() return _G.MoonConfig.Graphics_RemoveGrass end, SetFunc = function(c,v) _G.MoonConfig.Graphics_RemoveGrass = v return true end},
            {Key = "ME_RemoveTrees", UI = AM.Switcher, Text = "Ağaç Kaldır", GetFunc = function() return _G.MoonConfig.Graphics_RemoveTrees end, SetFunc = function(c,v) _G.MoonConfig.Graphics_RemoveTrees = v return true end},
            {Key = "ME_RemoveFog", UI = AM.Switcher, Text = "Sis Kaldır", GetFunc = function() return _G.MoonConfig.Graphics_RemoveFog end, SetFunc = function(c,v) _G.MoonConfig.Graphics_RemoveFog = v return true end},
            {Key = "ME_BlackSky", UI = AM.Switcher, Text = "Siyah Gökyüzü", GetFunc = function() return _G.MoonConfig.Graphics_BlackSky end, SetFunc = function(c,v) _G.MoonConfig.Graphics_BlackSky = v return true end},
            {Key = "ME_WhiteBody", UI = AM.Switcher, Text = "Beyaz Vücut", GetFunc = function() return _G.MoonConfig.Graphics_WhiteBody end, SetFunc = function(c,v) _G.MoonConfig.Graphics_WhiteBody = v return true end},
            {Key = "ME_NightVision", UI = AM.Switcher, Text = "Gece Görüşü", GetFunc = function() return _G.MoonConfig.Graphics_NightVision end, SetFunc = function(c,v) _G.MoonConfig.Graphics_NightVision = v return true end},
            {Key = "ME_NoShadow", UI = AM.Switcher, Text = "Gölge Kaldır", GetFunc = function() return _G.MoonConfig.Graphics_NoShadow end, SetFunc = function(c,v) _G.MoonConfig.Graphics_NoShadow = v return true end},
            {Key = "ME_Ipad", UI = AM.Switcher, Text = "Ipad View", GetFunc = function() return _G.MoonConfig.Ipad_Enable end, SetFunc = function(c,v) _G.MoonConfig.Ipad_Enable = v return true end},
            {Key = "ME_IpadFOV", UI = AM.Slider, Text = "Ipad FOV", MinValue = 90, MaxValue = 160, min = 90, max = 160, GetFunc = function() return _G.MoonConfig.Ipad_FOV end, SetFunc = function(c,v) _G.MoonConfig.Ipad_FOV = v return true end},
            {Key = "ME_IpadVehFOV", UI = AM.Slider, Text = "Ipad Araç FOV", MinValue = 90, MaxValue = 160, min = 90, max = 160, GetFunc = function() return _G.MoonConfig.Ipad_VehicleFOV end, SetFunc = function(c,v) _G.MoonConfig.Ipad_VehicleFOV = v return true end},
            {Key = "ME_FPS165", UI = AM.Switcher, Text = "165 FPS", GetFunc = function() return _G.MoonConfig.FPS_Unlock165 end, SetFunc = function(c,v) _G.MoonConfig.FPS_Unlock165 = v if v then _G.MoonState.GraphicsUnlocked = false end return true end},
        }
        
SettingPageDefine.MoonMenu = {
            Key = "MoonMenu",
            Text = 999000,
            UIKey = "Setting_Page_Privacy",
            Category = {
                { Key = "Cat_ESP", Text = 999001, Stack = StackESP },
                { Key = "Cat_Aimbot", Text = 999002, Stack = StackAimbot },
                { Key = "Cat_Combat", Text = 999003, Stack = StackCombat },
                { Key = "Cat_Skin", Text = 999004, Stack = StackSkin },
                { Key = "Cat_MoveRisk", Text = 999005, Stack = StackMoveRisk },
            }
        }
        table.insert(SettingCatalog, 1, SettingPageDefine.MoonMenu)
    end

    local UIManager = _G.UIManager
    if UIManager and not UIManager._MoonHooked then
        local orig = UIManager.ShowUI
        UIManager.ShowUI = function(config, ...)
            local args = {...}
            local n = select('#', ...)
            if config and config.keyName then
                local lower = string.lower(config.keyName)
                if string.find(lower, "setting_main") and not string.find(lower, "custom") then
                    local catalog = args[1]
                    if type(catalog) == "table" and catalog[1] and type(catalog[1]) == "table" and catalog[1].Key then
                        local has = false
                        for _, page in ipairs(catalog) do
                            if type(page) == "table" and page.Key == "MoonMenu" then has = true break end
                        end
                        if not has then table.insert(catalog, 1, SettingPageDefine.MoonMenu) end
                    end
                end
            end
            local unpack = table.unpack or unpack
            return orig(config, unpack(args, 1, n))
        end
        UIManager._MoonHooked = true
    end
end

--=====================================================================================
-- VANILLA METHODS
--=====================================================================================
function BRPlayerCharacterBase:ctor() end
function BRPlayerCharacterBase:_PostConstruct()
    BRPlayerCharacterBase.__super._PostConstruct(self)
    self:InitAddSpecialMoveInfo()
    self.bCanNearDeathGiveup = true
end
function BRPlayerCharacterBase:ReceiveBeginPlay()
    BRPlayerCharacterBase.__super.ReceiveBeginPlay(self)
    self:AddControlEvent(self, "MovementModeChangedDelegate", self.HandleOnMovementModeChangedNew, self)
    if self:HasAuthority() and self:CheckAddCheckFallingDistanceComponent() then
        local C = import("CheckFallingDistanceComponent")
        if slua.isValid(C) and not slua.isValid(self:GetComponentByClass(C)) then
            Game:AddComponent(C, self, "CheckFallingDistanceComponent")
        end
    end
    if slua.isValid(self.STCharacterMovement) then self.STCharacterMovement.bPositiveBlowUp = true end
    if self.Role == ENetRole.ROLE_AutonomousProxy then
        self:AddControlEvent(self, "OnPawnStateDisabled", self.OnPawnStateChange, self)
        self:AddControlEvent(self, "OnPawnStateEnabled", self.OnPawnStateChange, self)
    end
    if Client then GameplayData.AddCharacter(self.Object) end
end
function BRPlayerCharacterBase:CharacterAttrChangeEvent(a, b, c) BRPlayerCharacterBase.__super.CharacterAttrChangeEvent(self, a, b, c) end
function BRPlayerCharacterBase:OnPawnStateChange(s) end
function BRPlayerCharacterBase:HandleFinishedState() end
function BRPlayerCharacterBase:CheckAddCheckFallingDistanceComponent() return false end
function BRPlayerCharacterBase:LuaHandleParachuteStateChanged(a, b) end
function BRPlayerCharacterBase:OnLanded() end
function BRPlayerCharacterBase:ReceiveEndPlay(r)
    BRPlayerCharacterBase.__super.ReceiveEndPlay(self, r)
    if Client then GameplayData.RemoveCharacter(self.Object) end
end
function BRPlayerCharacterBase:IsWarGameMode() return false end
function BRPlayerCharacterBase:BPOnRecycled() end
function BRPlayerCharacterBase:BPOnRespawned() end
function BRPlayerCharacterBase:ReceiveOnRecycle() end
function BRPlayerCharacterBase:ReceiveOnSpawn() end
function BRPlayerCharacterBase:ResetMeshRelativeLocationAndRotation() end
function BRPlayerCharacterBase:HandleOnMovementModeChangedNew() end
function BRPlayerCharacterBase:BPOnMissPlayerDamageRecord() end
function BRPlayerCharacterBase:PreAttachedToVehicle() end
function BRPlayerCharacterBase:ParachuteJump() end
function BRPlayerCharacterBase:OnMovementBaseChangedEvent() end
function BRPlayerCharacterBase:GetMedievalCraneFromBase(b) return nil end
function BRPlayerCharacterBase:CheckForbidFlaregun() return false end
function BRPlayerCharacterBase:ServerRPC_NearDeathGiveupRescue() end
function BRPlayerCharacterBase:HandleNearDeathGiveupRescue() end
function BRPlayerCharacterBase:RPC_Server_GmPlayAction(i) end
function BRPlayerCharacterBase:MulticastRPC_GmPlayAction(i) end
function BRPlayerCharacterBase:RPC_Client_SetShouldCheckPassWall(v) end
function BRPlayerCharacterBase:OnPlayerEnterCarryBoxState() end
function BRPlayerCharacterBase:OnPlayerLeaveCarryBoxState(v) end
function BRPlayerCharacterBase:ServerRPC_CarryDeadBox(b) end
function BRPlayerCharacterBase:SetAreaID(i) end
function BRPlayerCharacterBase:GetAreaID() return 0 end
function BRPlayerCharacterBase:CannotChangeIntoPetSpectator() return false end
function BRPlayerCharacterBase:DoModChangeToBT() end
function BRPlayerCharacterBase:SwitchCameraToParachuteOpening() end
function BRPlayerCharacterBase:SwitchCameraToParachuteFalling() end
function BRPlayerCharacterBase:SwitchCameraToNormal() end
function BRPlayerCharacterBase:SwitchWeaponCheck(s, i) return true end

--=====================================================================================
-- MAIN LOOP
--=====================================================================================

local function MainLoop()
    pcall(function()
        local ok, GD = pcall(require, "GameLua.GameCore.Data.GameplayData")
        if not ok or not GD then return end
        local pc = GD.GetPlayerController()
        local player = nil
        if Valid(pc) then player = pc:GetPlayerCharacterSafety() end
        if not Valid(player) then return end

        _G.MoonState.LoopToken = _G.MoonState.LoopToken + 1

        if _G.MoonConfig.FPS_Unlock165 then GraphF.InitFPS() end

        if not _G.MoonState.MenuShown then
            _G.MoonState.MenuShown = true
            pcall(InitMenu)
            CreateWatermark()
        end

        PlayerMapMarker.Run(pc, player)

        if _G.MoonConfig.Aimbot_Enable then AimF.Run() end
        pcall(function() FovF.Update(pc, player) end)

        CombatF.ApplyWeaponMods(player)
        CombatF.ApplyAutoHead(player)
        CombatF.ApplyXEffect(player)
        CombatF.ApplyMagicBullet(player)
        if not _G.MoonState.LastGlowTime or (os.clock() - _G.MoonState.LastGlowTime) > 0.5 then
            _G.MoonState.LastGlowTime = os.clock()
            CombatF.ApplyWeaponGlow(player)
        end

        MoveF.Fly(player, pc)
        MoveF.Speed(player)
        MoveF.SuperJump(player)
        MoveF.AirJump(player)
        MoveF.WallClimb(player)
        MoveF.VehicleFly(player)
        MoveF.VehicleSpeed(player)
        MoveF.Shrink(player)
        MoveF.Giant(player)
        MoveF.Teleport(player, pc)

        GraphF.Run()
        GraphF.IpadView(player, pc)

        SkinF.ApplyWeaponSkins(player)
        SkinF.ApplyVehicleSkins(player)
    end)
end

local function FastTick()
    pcall(MainLoop)
    local ok, ticker = pcall(require, "common.time_ticker")
    if ok and ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(0.02, FastTick)
    end
end

pcall(function()
    local ok, ticker = pcall(require, "common.time_ticker")
    if ok and ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(3.0, FastTick)
        Notify("MOON ENGINE v3.0 ULTRA Loaded!")
    end
end)

--=====================================================================================
-- CLASS REGISTRATION
--=====================================================================================
local class = require("class")
local CharacterBase = require("GameLua.GameCore.Framework.CharacterBase")
local MoonClass = class(CharacterBase, nil, BRPlayerCharacterBase)
return require("combine_class").DeclareFeature(MoonClass, {
    { SkyTransition = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
    { CarryDeadBoxFeature = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
    { SpecialSuitFeature = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
    { TeleportPawnFeature = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
    { LifterControl = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
    { FinalKillEffect = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
    { CampFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
    { BuildSkateFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerCharacterBuildVehicleFeature" },
    { CommonBornlandTransformFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.HeroPropFeature.CommonBornlandTransformFeature" },
    { ParachuteFormation = "GameLua.Mod.BaseMod.GamePlay.Feature.ParachuteFormationFeature" },
    { SpiderSenseFootprintFeature = "GameLua.Mod.Library.GamePlay.Feature.SpiderSenseFootprintFeature" },
    { GeneralShowSpotFeature = "GameLua.Mod.BRMod.Gameplay.Feature.PlayerCharacterGeneralShowSpotFeature" }
}, "BRPlayerCharacterBase")