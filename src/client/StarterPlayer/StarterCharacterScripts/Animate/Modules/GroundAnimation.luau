-- 기본 지상 애니메이션 연산

local GroundAnimation = {}
local AnimationManager = require(script.Parent.AnimationManager)

local lastMoveDir = nil

--#region HandleIdle
function GroundAnimation.HandleIdle(loadedAnimations, fadeTime, isIdle)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "FrontWalk" 
            or Name == "BackWalk"
            or Name == "LeftWalk"
            or Name == "RightWalk"
            or Name == "FrontRun")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end

    if lastMoveDir ~= nil then
        local walkEndTrack = loadedAnimations[lastMoveDir.."End"]

        AnimationManager.UpdateAnimationWeight(walkEndTrack, 1, fadeTime)

        lastMoveDir = nil
        walkEndTrack.Stopped:Wait()
    end

    if isIdle() then
        AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 1, fadeTime)
    else
        AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 0, fadeTime)
    end
end
--#endregion

--#region HandleWalk
function GroundAnimation.HandleWalk(loadedAnimations, fadeTime, currentMovementDirection)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "Idle" 
            or Name == "FrontWalkEnd"
            or Name == "BackWalkEnd"
            or Name == "LeftWalkEnd"
            or Name == "RightWalkEnd"
            or Name == "FrontRun")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end
    
    local x = currentMovementDirection.x
    local z = currentMovementDirection.z

    --#region 방향별 가중치 계산
    local frontWeight = 0.6
    local backWeight = 0.6
    local otherWeight = 0.4

    local rawFront = math.max(-z, 0) * frontWeight
    local rawBack  = math.max(z, 0)  * backWeight
    local rawLeft  = math.max(-x, 0) * otherWeight
    local rawRight = math.max(x, 0)  * otherWeight

    local totalWeight = rawFront + rawBack + rawLeft + rawRight

    local frontWalkWeight = 0
    local backWalkWeight  = 0
    local leftWalkWeight  = 0
    local rightWalkWeight = 0

    if totalWeight > 0 then
        frontWalkWeight = rawFront / totalWeight
        backWalkWeight  = rawBack  / totalWeight
        leftWalkWeight  = rawLeft  / totalWeight
        rightWalkWeight = rawRight / totalWeight
    end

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
end
--#endregion

--#region HandleRun
function GroundAnimation.HandleRun(loadedAnimations, fadeTime)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "FrontWalk" 
            or Name == "BackWalk"
            or Name == "LeftWalk"
            or Name == "RightWalk"
            or Name == "FrontWalkEnd"
            or Name == "BackWalkEnd"
            or Name == "LeftWalkEnd"
            or Name == "RightWalkEnd"
            or Name == "Idle")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end

    AnimationManager.UpdateAnimationWeight(loadedAnimations["FrontRun"], 1, fadeTime)
    lastMoveDir = nil
    --#endregion
end
--#endregion

return GroundAnimation
