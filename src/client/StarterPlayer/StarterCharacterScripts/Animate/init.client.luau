local TouchInputService = game:GetService("TouchInputService")
-- 현재 상태 판정

--#region 참조 및 변수
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local AirAnimation = require(script.Modules.AirAnimation)
local AnimationManager = require(script.Modules.AnimationManager)
local GroundAnimation = require(script.Modules.GroundAnimation)

local currentMovementDirection = Vector3.zero
local loadedAnimations = AnimationManager.LoadAnimations(animator, script)
local fadeTime = 0.15
-- 애니메이션 전환 시간
local movementThreshold = 0.01
-- 정지 상태를 판정하는 이동 방향 임계값
--#endregion

local function IsIdle()
    local x = currentMovementDirection.X
    local z = currentMovementDirection.Z

    local horizontalDir = Vector3.new(x, 0, z)
    local magnitude = horizontalDir.Magnitude
    -- 수직을 제외한 이동 방향 크기 계산

    if magnitude <= movementThreshold then
        return true
    else
        return false
    end
end

--#region 애니메이션 상태 관리
local function AnimationsChange()
    if character:GetAttribute("IsLandingLocked") == true then return end

    if humanoid:GetState() == Enum.HumanoidStateType.Landed then
        if IsIdle() == true then
            character:SetAttribute("IsLandingLocked", true)

            AirAnimation.HandleLand(loadedAnimations, fadeTime)

            character:SetAttribute("IsLandingLocked", false)
            return
        end

        return
    end

    if humanoid:GetState() == Enum.HumanoidStateType.Jumping then
        AirAnimation.HandleJump(loadedAnimations, fadeTime)
        return
    end

    if IsIdle() == true then
        GroundAnimation.HandleIdle(loadedAnimations, fadeTime, IsIdle)
        return
    end
    
    if character:GetAttribute("IsSprinting") == true then
        GroundAnimation.HandleRun(loadedAnimations, fadeTime)
        return
    end

    GroundAnimation.HandleWalk(loadedAnimations, fadeTime, currentMovementDirection)

    --#endregion
end
--#endregion
AnimationsChange()

local function MovementDirectionChanged(movementInput)
    currentMovementDirection = movementInput
    AnimationsChange()
end
movementInputChangedEvent.Event:Connect(MovementDirectionChanged)
character:GetAttributeChangedSignal("IsSprinting"):Connect(AnimationsChange)
character:GetAttributeChangedSignal("IsLandingLocked"):Connect(AnimationsChange)
humanoid.StateChanged:Connect(AnimationsChange)
