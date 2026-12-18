local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local movementInputChangedEvent = script.Parent.PlayerMoveController.Events.MovementInputChanged

local currentMovementDirection = Vector3.zero
local loadedAnimations = {}
local fadeTime = 0.15
local movementThreshold = 0.01

local function LoadAnimations()
    if character == nil or humanoid == nil or animator == nil then return end

    for _, v in pairs(script:GetDescendants()) do
        if v:IsA("Animation") then
            loadedAnimations[v.Name] = animator:LoadAnimation(v)

            if v.Name == "Jump" or v.Name == "Landing" then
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

local function AnimationsChange()
    local x = currentMovementDirection.X
    local z = currentMovementDirection.Z

    local horizontalDir = Vector3.new(x, 0, z)
    local magnitude = horizontalDir.Magnitude

    if magnitude <= movementThreshold then
        for Name, track in pairs(loadedAnimations) do
            if (Name == "FrontWalk" 
                or Name == "BackWalk"
                or Name == "LeftWalk"
                or Name == "RightWalk")
                and track.IsPlaying then
                    track:Stop(fadeTime)

            elseif Name == "Idle" and not track.IsPlaying then
                    track:Play(fadeTime)
            end
        end

        return
    end

    if loadedAnimations["Idle"].IsPlaying then
        loadedAnimations["Idle"]:Stop(fadeTime)
    end
end
AnimationsChange()

local function MovementDirectionChanged(movementInput)
    currentMovementDirection = movementInput
end
movementInputChangedEvent.Event:Connect(MovementDirectionChanged)