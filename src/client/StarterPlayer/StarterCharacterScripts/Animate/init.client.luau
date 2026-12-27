--#region 참조 및 변수
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local AnimationManager = require(script.Modules.AnimationManager)

local currentMovementDirection = Vector3.zero
local lastMoveDir = nil
local loadedAnimations = AnimationManager.LoadAnimations(animator, script)
local fadeTime = 0.15
-- 애니메이션 전환 시간
local movementThreshold = 0.01
-- 정지 상태를 판정하는 이동 방향 임계값
--#endregion

--#region 애니메이션 상태 관리
local function AnimationsChange()
    local x = currentMovementDirection.X
    local z = currentMovementDirection.Z

    local horizontalDir = Vector3.new(x, 0, z)
    local magnitude = horizontalDir.Magnitude
    -- 수직을 제외한 이동 방향 크기 계산

    if magnitude <= movementThreshold then
        for Name, track in pairs(loadedAnimations) do
            if (Name == "FrontWalk" 
                or Name == "BackWalk"
                or Name == "LeftWalk"
                or Name == "RightWalk"
                or Name == "FrontRun")
                and track.IsPlaying then
                    track:Stop(fadeTime)
            end
        end
        if loadedAnimations["FrontWalkEnd"].IsPlaying 
        or loadedAnimations["BackWalkEnd"].IsPlaying 
        or loadedAnimations["LeftWalkEnd"].IsPlaying 
        or loadedAnimations["RightWalkEnd"].IsPlaying then
            return
        end

        --#region Idle 처리
        if lastMoveDir ~= nil then
            local walkEndTrack = loadedAnimations[lastMoveDir.."End"]
            AnimationManager.UpdateAnimationWeight(walkEndTrack, 1, fadeTime)
            lastMoveDir = nil
            walkEndTrack.Stopped:Wait()
            if currentMovementDirection.Magnitude <= movementThreshold then
                AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 1, fadeTime)
            end
        else
            AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 1, fadeTime)
        end
        --#endregion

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

    --#region 방향별 가중치 계산
    local totalWeight = math.abs(x) + math.abs(z)
    local frontWalkWeight = math.max(-z, 0) / totalWeight
    local backWalkWeight  = math.max(z, 0)  / totalWeight
    local leftWalkWeight  = math.max(-x, 0) / totalWeight
    local rightWalkWeight = math.max(x, 0)  / totalWeight

    local maxWeight = math.max(frontWalkWeight, backWalkWeight, leftWalkWeight, rightWalkWeight)
    --#endregion

    --#region 걷기 애니메이션
    if maxWeight == leftWalkWeight then
        lastMoveDir = "LeftWalk"
    elseif maxWeight == rightWalkWeight then
        lastMoveDir = "RightWalk"
    elseif maxWeight == frontWalkWeight then
        lastMoveDir = "FrontWalk"
    elseif maxWeight == backWalkWeight then
        lastMoveDir = "BackWalk"
    end

    AnimationManager.UpdateAnimationWeight(loadedAnimations["FrontWalk"], frontWalkWeight, fadeTime)
    AnimationManager.UpdateAnimationWeight(loadedAnimations["BackWalk"], backWalkWeight, fadeTime)
    AnimationManager.UpdateAnimationWeight(loadedAnimations["LeftWalk"], leftWalkWeight, fadeTime)
    AnimationManager.UpdateAnimationWeight(loadedAnimations["RightWalk"], rightWalkWeight, fadeTime)
    --#endregion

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