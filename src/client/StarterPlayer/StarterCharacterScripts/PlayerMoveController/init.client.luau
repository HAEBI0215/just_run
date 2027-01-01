-- 입력 관리 및 중앙 제어

--#region 변수 및 참조
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local movementInputChangedEvent = script.Events.MovementInputChanged

local jumpPower = 40
local walkSpeed = 13
local sprintSpeed = 80
local doubleTapTime = 0.25
local lastWInputTime = -math.huge
character:SetAttribute("IsSprinting", false)
character:SetAttribute("IsLandingLocked", false)

local currentMovementInput = Vector3.zero

humanoid.WalkSpeed = walkSpeed
humanoid.JumpPower = jumpPower
humanoid.UseJumpPower = true
--#endregion

local function UpdateMovementState()
    if character:GetAttribute("IsLandingLocked") == true then
        humanoid.WalkSpeed = 0
        humanoid.JumpPower = 0
    elseif character:GetAttribute("IsSprinting") == true then
        humanoid.WalkSpeed = sprintSpeed
        humanoid.JumpPower = 48
    else
        humanoid.WalkSpeed = 13
        humanoid.JumpPower = 40
    end
end
character:GetAttributeChangedSignal("IsLandingLocked"):Connect(UpdateMovementState)
character:GetAttributeChangedSignal("IsSprinting"):Connect(UpdateMovementState)

local function SetSprinting(enabled)
    if enabled == character:GetAttribute("IsSprinting") then return end

    character:SetAttribute("IsSprinting", enabled)
    UpdateMovementState()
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