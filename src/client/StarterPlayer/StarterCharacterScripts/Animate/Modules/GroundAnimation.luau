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

        if isIdle() then
            AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 1, fadeTime)
        else
        AnimationManager.UpdateAnimationWeight(loadedAnimations["Idle"], 1, fadeTime)
        end
    end
end
--#endregion

function GroundAnimation.HandleWalk(loadedAnimations, fadeTime, isIdle)
    
end

return GroundAnimation
