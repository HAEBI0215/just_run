--#region 참조 및 변수
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local currentMovementDirection = Vector3.zero
local lastMoveDir = nil
local loadedAnimations = {}
local fadeTime = 0.15
-- 애니메이션 전환 시간
local movementThreshold = 0.01
-- 정지 상태를 판정하는 이동 방향 임계값
--#endregion

--#region 애니메이션 로드
-- Animation을 로드하여 이름을 Key로, AnimationTrack을 Value로 저장
local function LoadAnimations()
    if character == nil or humanoid == nil or animator == nil then return end

    -- 스크립트의 모든 하위 인스턴스에서 Animation 탐색
    for _, v in pairs(script:GetDescendants()) do
        if v:IsA("Animation") then
            loadedAnimations[v.Name] = animator:LoadAnimation(v)

            if v.Name == "Jump" 
            or v.Name == "Landing" 
            or v.Name == "FrontWalkEnd" 
            or v.Name == "BackWalkEnd" 
            or v.Name == "LeftWalkEnd" 
            or v.Name == "RightWalkEnd" then
                loadedAnimations[v.Name].Looped = false
            else
                loadedAnimations[v.Name].Looped = true
            end

            loadedAnimations[v.Name].Priority = Enum.AnimationPriority.Movement
            -- 동일한 우선순위에서 방향별 가중치 블렌딩 허용
        end
    end
end
--#endregion
LoadAnimations()

--#region 가중치 기반 애니메이션 제어
-- 목표 가중치(weight)와 재생 상태에 따라 애니메이션 트랙 제어
-- AdjustWeight = 애니메이션 블랜딩 가중치 조절
local function UpdateAnimationWeight(track, weight)
    if weight > 0 and track.IsPlaying then
        track:AdjustWeight(weight, fadeTime)

    elseif weight > 0 and not track.IsPlaying then
        track:Play(fadeTime, weight)

    elseif weight == 0 and track.IsPlaying then
        track:Stop(fadeTime)
    end
end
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
            UpdateAnimationWeight(walkEndTrack, 1)
            lastMoveDir = nil
            walkEndTrack.Stopped:Wait()
            if currentMovementDirection <= movementThreshold then
                UpdateAnimationWeight(loadedAnimations["Idle"], 1)
            end
        else
            UpdateAnimationWeight(loadedAnimations["Idle"], 1)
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
        UpdateAnimationWeight(loadedAnimations["FrontWalk"], 0)
        UpdateAnimationWeight(loadedAnimations["BackWalk"], 0)
        UpdateAnimationWeight(loadedAnimations["LeftWalk"], 0)
        UpdateAnimationWeight(loadedAnimations["RightWalk"], 0)

        UpdateAnimationWeight(loadedAnimations["FrontRun"], 1)
        lastMoveDir = nil
        return
    end
    UpdateAnimationWeight(loadedAnimations["FrontRun"], 0)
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

    UpdateAnimationWeight(loadedAnimations["FrontWalk"], frontWalkWeight)
    UpdateAnimationWeight(loadedAnimations["BackWalk"], backWalkWeight)
    UpdateAnimationWeight(loadedAnimations["LeftWalk"], leftWalkWeight)
    UpdateAnimationWeight(loadedAnimations["RightWalk"], rightWalkWeight)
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