local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local movementInputChangedEvent = script.Events.MovementInputChanged

local jumpPower = 55
local walkSpeed = 13
local sprintSpeed = 55
local doubleTapTime = 0.25
local lastWInputTime = -math.huge
character:SetAttribute("IsSprinting", false)

local currentMovementInput = Vector3.zero

humanoid.WalkSpeed = walkSpeed
humanoid.JumpPower = jumpPower
humanoid.UseJumpPower = true

local function SetSprinting(enabled)
    if enabled == character:GetAttribute("IsSprinting") then return end

    character:SetAttribute("IsSprinting", enabled)
    if enabled == true then
        humanoid.WalkSpeed = sprintSpeed
    else
        humanoid.WalkSpeed = walkSpeed
    end
end

local function InputBegan(input, gameProcessed)
    if gameProcessed == true then return end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            local currentTime = os.clock()
            local diff = currentTime - lastWInputTime

            if diff <= doubleTapTime then
                SetSprinting(true)
                lastWInputTime = -math.huge
            else
                lastWInputTime = currentTime
            end
        end
    end
end
userInputService.InputBegan:Connect(InputBegan)

local function InputEnded(input, gameProcessed)
    if gameProcessed == true then return end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            SetSprinting(false)
        end
    end
end
userInputService.InputEnded:Connect(InputEnded)

local function ReadMovementInput(movementInput)
    if currentMovementInput ~= movementInput then
        currentMovementInput = movementInput
        movementInputChangedEvent:Fire(currentMovementInput)
    end
end

local function Update(deltaTime)
    local moveDirection = humanoid.MoveDirection
    local localDirection = rootPart.CFrame:VectorToObjectSpace(moveDirection)
    
    ReadMovementInput(localDirection)
end
runService.Heartbeat:Connect(Update)
-- 물리연산 마무리 후, 매 프레임마다 Update를 실행