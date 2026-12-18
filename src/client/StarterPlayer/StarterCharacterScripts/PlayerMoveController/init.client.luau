local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local movementInputChangedEvent = script.Events.MovementInputChanged

local currentMovementInput = Vector3.zero

local function InputBegan(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        
    end
end
userInputService.InputBegan:Connect(InputBegan)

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

    -- print(localDirection)
end
runService.Heartbeat:Connect(Update)
-- 물리연산 마무리 후, 매 프레임마다 Update를 실행