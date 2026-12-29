-- 기본 지상 애니메이션 연산

local GroundAnimation = {}
local AnimationManager = require(script.Parent.AnimationManager)

local lastMoveDir = nil

--#region Idle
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

    if loadedAnimations["FrontWalkEnd"].IsPlaying 
    or loadedAnimations["BackWalkEnd"].IsPlaying 
    or loadedAnimations["LeftWalkEnd"].IsPlaying 
    or loadedAnimations["RightWalkEnd"].IsPlaying then
        return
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

function GroundAnimation.HandleWalk(loadedAnimations, fadeTime, currentMovementDirection)
    local x = currentMovementDirection.x
    local z = currentMovementDirection.z

    if loadedAnimations["Idle"].IsPlaying then
        loadedAnimations["Idle"]:Stop(fadeTime)
    end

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
end

return GroundAnimation
