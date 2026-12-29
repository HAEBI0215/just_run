-- 현재 상태 판정

local TouchInputService = game:GetService("TouchInputService")
--#region 참조 및 변수
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local AnimationManager = require(script.Modules.AnimationManager)
local GroundAnimation = require(script.Modules.GroundAnimation)

local currentMovementDirection = Vector3.zero
local lastMoveDir = nil
local loadedAnimations = AnimationManager.LoadAnimations(animator, script)
local fadeTime = 0.15
-- 애니메이션 전환 시간
local movementThreshold = 0.01
-- 정지 상태를 판정하는 이동 방향 임계값
--#endregion

local function IsIdle()
    if currentMovementDirection.Magnitude <= movementThreshold then
        return true
    else
        return false
    end
end

--#region 애니메이션 상태 관리
local function AnimationsChange()
    local x = currentMovementDirection.X
    local z = currentMovementDirection.Z

    local horizontalDir = Vector3.new(x, 0, z)
    local magnitude = horizontalDir.Magnitude
    -- 수직을 제외한 이동 방향 크기 계산

    if magnitude <= movementThreshold then
        GroundAnimation.HandleIdle(loadedAnimations, fadeTime, IsIdle)

        return
    end

    --#region 움직임 애니메이션
    if loadedAnimations["Idle"].IsPlaying then
        loadedAnimations["Idle"]:Stop(fadeTime)
    end
    --#region 달리기 애니메이션
    loadedAnimations["FrontWalkEnd"]:Stop(fadeTime)
    loadedAnimations["BackWalkEnd"]:Stop(fadeTime)
    loadedAnimations["LeftWalkEnd"]:Stop(fadeTime)
    loadedAnimations["RightWalkEnd"]:Stop(fadeTime)

    if character:GetAttribute("IsSprinting") == true then
        AnimationManager.UpdateAnimationWeight(loadedAnimations["FrontWalk"], 0,fadeTime)
        AnimationManager.UpdateAnimationWeight(loadedAnimations["BackWalk"], 0, fadeTime)
        AnimationManager.UpdateAnimationWeight(loadedAnimations["LeftWalk"], 0, fadeTime)
        AnimationManager.UpdateAnimationWeight(loadedAnimations["RightWalk"], 0, fadeTime)

        AnimationManager.UpdateAnimationWeight(loadedAnimations["FrontRun"], 1, fadeTime)
        lastMoveDir = nil
        return
    end
    AnimationManager.UpdateAnimationWeight(loadedAnimations["FrontRun"], 0, fadeTime)
    --#endregion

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