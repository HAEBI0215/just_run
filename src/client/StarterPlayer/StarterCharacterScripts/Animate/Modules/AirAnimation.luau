-- 기본 공중 애니메이션

local AirAnimation = {}
local AnimationManager = require(script.Parent.AnimationManager)

function AirAnimation.HandleJump(loadedAnimations, fadeTime)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "FrontWalk" 
            or Name == "BackWalk"
            or Name == "LeftWalk"
            or Name == "RightWalk"
            or Name == "FrontWalkEnd"
            or Name == "BackWalkEnd"
            or Name == "LeftWalkEnd"
            or Name == "RightWalkEnd"
            or Name == "FrontRun"
            or Name == "Idle")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end

    AnimationManager.UpdateAnimationWeight(loadedAnimations["Jump"], 1, fadeTime)
end

function AirAnimation.HandleFall(loadedAnimations, fadeTime)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "FrontWalk" 
            or Name == "BackWalk"
            or Name == "LeftWalk"
            or Name == "RightWalk"
            or Name == "FrontWalkEnd"
            or Name == "BackWalkEnd"
            or Name == "LeftWalkEnd"
            or Name == "RightWalkEnd"
            or Name == "FrontRun"
            or Name == "Jump"
            or Name == "Idle")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end

    AnimationManager.UpdateAnimationWeight(loadedAnimations["Fall"], 1, fadeTime)
end

function AirAnimation.HandleLand(loadedAnimations, fadeTime)
    for Name, track in pairs(loadedAnimations) do
        if (   Name == "FrontWalk" 
            or Name == "BackWalk"
            or Name == "LeftWalk"
            or Name == "RightWalk"
            or Name == "FrontWalkEnd"
            or Name == "BackWalkEnd"
            or Name == "LeftWalkEnd"
            or Name == "RightWalkEnd"
            or Name == "FrontRun"
            or Name == "Jump"
            or Name == "Fall"
            or Name == "Idle")
            and track.IsPlaying then
                track:Stop(fadeTime)
        end
    end

    AnimationManager.UpdateAnimationWeight(loadedAnimations["Land"], 1, fadeTime)
    loadedAnimations["Land"].Stopped:Wait()
end

return AirAnimation