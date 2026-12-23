local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local currentMovementDirection = Vector3.zero
local lastMoveDir = nil
local loadedAnimations = {}
-- 애니메이션 전환에 걸리는 시간 값
local fadeTime = 0.15
-- 움직인다고 정의 할 최솟 값
local movementThreshold = 0.01

-- Animation을 로드하여 이름을 Key로, AnimationTrack을 Value로 저장
local function LoadAnimations()
    if character == nil or humanoid == nil or animator == nil then return end

    -- 스크립트의 모든 자식을 도는 반복문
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
            -- 우선순위를 동일한 값으로 설정
        end
    end
end
LoadAnimations()

-- 목표 가중치(weight)와 재생 상태에 따라 애니메이션 트랙 제어
-- AdjustWeight = 애니메이션 블랜드 가중치 조절
local function UpdateAnimationWeight(track, weight)
    if weight > 0 and track.IsPlaying then
        track:AdjustWeight(weight, fadeTime)

    elseif weight > 0 and not track.IsPlaying then
        track:Play(fadeTime, weight)

    elseif weight == 0 and track.IsPlaying then
        track:Stop(fadeTime)
    end
end

local function AnimationsChange()
    local x = currentMovementDirection.X
    local z = currentMovementDirection.Z

    local horizontalDir = Vector3.new(x, 0, z)
    local magnitude = horizontalDir.Magnitude
    -- 수평 이동방향 벡터 크기 계산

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

        if lastMoveDir ~= nil then
            local walkEndTrack = loadedAnimations[lastMoveDir.."End"]
            UpdateAnimationWeight(walkEndTrack, 1)
            lastMoveDir = nil
            walkEndTrack.Stopped:Wait()
            UpdateAnimationWeight(loadedAnimations["Idle"], 1)
        else
            UpdateAnimationWeight(loadedAnimations["Idle"], 1)
        end

        return
    end

    if loadedAnimations["Idle"].IsPlaying then
        loadedAnimations["Idle"]:Stop(fadeTime)
    end

    if character:GetAttribute("IsSprinting") == true then
        UpdateAnimationWeight(loadedAnimations["FrontRun"], 1)
        lastMoveDir = nil
        return
    end

    -- 각 방향별 가중치를 정규화하기 위한 계산식
    local totalWeight = math.abs(x) + math.abs(z)
    local frontWalkWeight = math.max(-z, 0) / totalWeight
    local backWalkWeight  = math.max(z, 0)  / totalWeight
    local leftWalkWeight  = math.max(-x, 0) / totalWeight
    local rightWalkWeight = math.max(x, 0)  / totalWeight

    local maxWeight = math.max(frontWalkWeight, backWalkWeight, leftWalkWeight, rightWalkWeight)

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
end
AnimationsChange()

local function MovementDirectionChanged(movementInput)
    currentMovementDirection = movementInput
    AnimationsChange()
end
movementInputChangedEvent.Event:Connect(MovementDirectionChanged)
character:GetAttributeChangedSignal("IsSprinting"):Connect(AnimationsChange)