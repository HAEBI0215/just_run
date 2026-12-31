-- 전달받은 애니메이션 제어

local AnimationManager = {}

-- Animation을 로드하여 이름을 Key로, AnimationTrack을 Value로 저장
function AnimationManager.LoadAnimations(animator, animationRoot)
    local loadedAnimations = {}

    -- 스크립트의 모든 하위 인스턴스에서 Animation 탐색
    for _, v in pairs(animationRoot:GetDescendants()) do
        if v:IsA("Animation") then
            loadedAnimations[v.Name] = animator:LoadAnimation(v)

            if v.Name == "Jump" 
            or v.Name == "Land"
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

    return loadedAnimations
end

--#region 가중치 기반 애니메이션 제어
-- 목표 가중치(weight)와 재생 상태에 따라 애니메이션 트랙 제어
-- AdjustWeight = 애니메이션 블랜딩 가중치 조절
function AnimationManager.UpdateAnimationWeight(track, weight, fadeTime)
    if weight > 0 and track.IsPlaying then
        track:AdjustWeight(weight, fadeTime)

    elseif weight > 0 and not track.IsPlaying then
        track:Play(fadeTime, weight)

    elseif weight == 0 and track.IsPlaying then
        track:Stop(fadeTime)
    end
end
--#endregion

function AnimationManager.UpdateWalkWeight(track, weight, fadeTime)
    if weight > 0 and track.IsPlaying then
        track:AdjustWeight(weight, fadeTime)

    elseif weight > 0 and not track.IsPlaying then
        track:Play(fadeTime, weight)

    elseif weight <= 0 and track.IsPlaying then
        track:AdjustWeight(weight, fadeTime)

    elseif weight <= 0 and not track.IsPlaying then
        track:Play(fadeTime, weight)
    end
end

return AnimationManager