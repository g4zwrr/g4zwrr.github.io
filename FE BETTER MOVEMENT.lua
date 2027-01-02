--made by @g4zwr dont remove


local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer
local env = getgenv()

if env.HeDFloatCleanup then
    pcall(env.HeDFloatCleanup)
    env.HeDFloatCleanup = nil
end

local R15_ID = "rbxassetid://126360955418550"
local R6_ID = "rbxassetid://121572214"

local R15_WEIGHT = 0.05
local R6_WEIGHT = 0.05

local currentConnection = nil
local currentTrack = nil
local charAddedConnection = nil
local isReloading = false
local destroyed = false

local function stopCurrent()
    isReloading = true
    if currentConnection then
        currentConnection:Disconnect()
        currentConnection = nil
    end
    if currentTrack then
        pcall(function()
            currentTrack:Stop(0)
            currentTrack:Destroy()
        end)
        currentTrack = nil
    end
    isReloading = false
end

local function setupCharacter(character)
    stopCurrent()
    if destroyed then return end

    local humanoid = character:WaitForChild("Humanoid")
    local animator = humanoid:WaitForChild("Animator")

    local ANIMATION_ID
    local WEIGHT

    if humanoid.RigType == Enum.HumanoidRigType.R15 then
        ANIMATION_ID = R15_ID
        WEIGHT = R15_WEIGHT
    elseif humanoid.RigType == Enum.HumanoidRigType.R6 then
        ANIMATION_ID = R6_ID
        WEIGHT = R6_WEIGHT
    else
        warn("Unsupported rig type: " .. tostring(humanoid.RigType))
        return
    end

    local animation = Instance.new("Animation")
    animation.AnimationId = ANIMATION_ID

    local ok = pcall(function()
        ContentProvider:PreloadAsync({ animation })
    end)
    if not ok then
        warn("Failed to preload animation: " .. ANIMATION_ID)
    end

    local function createAndPlayTrack()
        if destroyed or not character.Parent or humanoid.Health <= 0 then
            return
        end

        if currentConnection then
            currentConnection:Disconnect()
            currentConnection = nil
        end
        if currentTrack then
            pcall(function() currentTrack:Destroy() end)
        end

        local track = animator:LoadAnimation(animation)
        currentTrack = track

        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = false
        track:Play(0, WEIGHT, 0)
        track.TimePosition = track.Length * 0.5

        currentConnection = track.Stopped:Connect(function()
            if isReloading or destroyed then return end
            task.wait()
            createAndPlayTrack()
        end)
    end

    createAndPlayTrack()
end

env.HeDFloatCleanup = function()
    destroyed = true
    if charAddedConnection then
        charAddedConnection:Disconnect()
        charAddedConnection = nil
    end
    stopCurrent()
end

if player.Character then
    task.spawn(setupCharacter, player.Character)
end

charAddedConnection = player.CharacterAdded:Connect(function(character)
    setupCharacter(character)
end)

print("heD float yay")



local plr = game:GetService("Players").LocalPlayer
local rs = game:GetService("RunService")
local uis = game:GetService("UserInputService")
local gs = game:GetService("GuiService")
local pi = math.pi
local tau = pi*2
local rad = math.rad
local abs = math.abs
local max = math.max
local min = math.min
local clamp = math.clamp
local ang = CFrame.Angles
local zero = Vector3.zero
local states = Enum.HumanoidStateType
local lock = false
local free = false
local offset = 1.75
local camoffset = 0
local oldoffset = zero
local oldmouse
local oldicon
local captured = false
local lastside = 1

local pg = gethui()
local runkey = "_VantaRuntimeCleanupFn"

if typeof(_G[runkey]) == "function" then
    pcall(_G[runkey])
end

-- fart fart fart

local animcfg = {
    id = "rbxassetid://104734245202048",
    fade = .1,
    gain = 15,
    maxspeed = 18,
    smooth = .1,
    deadzone = .0008,
    sync = .3,          -- resync every 0.3s
    weight = .1,
    baseweight = 1,
    maxfix = 1.5,
    reverse = false,
    offset = 0,
    sens = 2.1 -- scales animation angle only (75 deg * 2.1 = ~157.5 deg)
}

local look = {
    -- Angular frequency in rad/s (Nameless-style spring convention).
    freq = tau*3.8,
    damp = .74,
    max = 75,
    extra = 4,
    moving = .24,
    idle = 1,
    lead = .055,
    maxlead = 12,
    recover = 8,
    blind = 65,
    release = 22,
    invmax = 45,
    flipbehind = true,
    flip = false,
    lockfreq = tau*5,
    lockdamp = .85,
    backlimit = 165
}

-- Zynix R15 H samples, ordered by pitch. Only qx and qw are nonzero.
-- Use the neck rotation alone: several source clips also key the arms.
local function pitchPose(x,w)
    local angle = 2*math.atan2(x,w)
    return {angle = angle, rotation = ang(angle,0,0)}
end

local pitchMap = {
    -- qx, qw (x1000)        AnimationId @ seconds
    pitchPose(-439, 898), -- 121079425148558 @ 0.562
    pitchPose(-337, 942), -- 121079425148558 @ 0.422
    pitchPose(-304, 953), -- 103732851598603 @ 0.583
    pitchPose(-268, 963), -- 1296930651 @ 0.650
    pitchPose(-259, 966), -- 1296930651 @ 1.417
    pitchPose(-202, 979), -- 83844140670302 @ 1.917
    pitchPose(-197, 980), -- 1296930651 @ 2.250
    pitchPose(-178, 984), -- 86851161492236 @ 4.237
    pitchPose(-164, 986), -- 121463031917387 @ 3.972
    pitchPose(-162, 987), -- 1296930651 @ 2.583
    pitchPose(-131, 991), -- 121463031917387 @ 7.150
    pitchPose(-102, 995), -- 1296930651 @ 3.000
    pitchPose( -87, 996), -- 121463031917387 @ 4.767
    pitchPose( -44, 999), -- 121463031917387 @ 2.383
    pitchPose( -13,1000), -- 1296930651 @ 3.417
    pitchPose(   0,1000), -- 119761389038719 @ 0.000
    pitchPose(  28,1000), -- 1296930651 @ 3.583
    pitchPose(  45, 999), -- 103309577718854 @ 2.569
    pitchPose(  89, 996), -- 1296930651 @ 3.833
    pitchPose(  90, 996), -- 121394473554828 @ 2.062
    pitchPose( 124, 992), -- 97105502462347 @ 1.000
    pitchPose( 126, 992), -- 1296930651 @ 4.000
    pitchPose( 174, 985), -- 100772297083613 @ 0.250
    pitchPose( 202, 979), -- 97105502462347 @ 1.750
    pitchPose( 233, 972), -- 1296930651 @ 4.833
    pitchPose( 240, 971), -- 1296930651 @ 4.980
    pitchPose( 257, 966), -- 86851161492236 @ 1.230
    pitchPose( 537, 843), -- 83040108544323 @ 0.417
}
local pitchMin,pitchMax = pitchMap[1].angle,pitchMap[#pitchMap].angle

local function samplePitch(angle)
    local lo,hi = 1,#pitchMap
    while hi-lo > 1 do
        local mid = math.floor((lo+hi)/2)
        if angle < pitchMap[mid].angle then hi = mid else lo = mid end
    end
    local a,b = pitchMap[lo],pitchMap[hi]
    return a.rotation:Lerp(b.rotation,(angle-a.angle)/(b.angle-a.angle))
end

local turn = {
    speed = 9,
    idlespeed = 5,
    lockspeed = 9,
    resp = 99,
    torque = 1e7,
    maxspeed = 20,
    followcam = false,
    idlecam = false
}

local lean = {
    -- Nameless Admin spring tuning: angular frequency in rad/s.
    freq = 9,
    damp = .85,
    sidefreq = 10,
    sidedamp = .9,
    pitch = .16,
    roll = .22,
    camera = .12,
    vertical = .008,
    cameraRange = .32,
    cameraTilt = .18,
    cameraFreq = 8,
    cameraDamp = .9,
    maxpitch = 20.05,
    maxroll = 21.77
}

local bank = {
    on = true,
    amt = 2.6,
    max = 12,
    smooth = 9,
    idle = .65,
    freq = 12,
    damp = .85,
    flip = false
}

local bounce = {
    on = true,
    loops = 1,
    freq = 1.55,
    pitch = 5,
    roll = 6,
    decay = 3.2,
    delay = .075,
    fade = .1,
    recover = 13,
    charge = .35,
    min = .06,
    bank = .75
}

local landing = {
    on = true,
    impulse = 3.2,
    freq = 11,
    damp = .8
}

local foot = {
    on = true,
    amt = 1,
    offset = 0,
    speed = 16,
    reach = 1.5,
    vel = 10,
    step = .25,
    dead = .0001,
    collide = true,
    gap = .05,
    tp = 6
}

local mindir = .05
local fpdist = .75
local eps = .0001
local veps = .001
local debugmode = false
local debugdelay = .25

local char,hum,root
local att,gyro
local left,right
local anim,track
local oldrot
local id = 0
local timer = 0
local alive = true
local conns = {}
local phys
local humconn

function trackconn(c)
    table.insert(conns,c)
    return c
end

function wrap(a)
    return (a+pi)%tau-pi
end

function lerp(a,b,t)
    return a+(b-a)*t
end

function lerpang(a,b,t)
    return wrap(a+wrap(b-a)*clamp(t,0,1))
end

function ease(n,dt)
    return 1-math.exp(-n*dt)
end

function fade(n,dt)
    return n <= 0 and 1 or 1-math.exp(-3*dt/n)
end

function smooth(x)
    x = clamp(x,0,1)
    return x*x*(3-2*x)
end

function diff(a,b,len)
    return (a-b+len/2)%len-len/2
end

function flat(v)
    return Vector3.new(v.X,0,v.Z)
end

function yaw(v)
    v = flat(v)

    if v.Magnitude < .0001 then return end

    return math.atan2(-v.X,-v.Z)
end

function getangle(dir)
    local y = yaw(root.CFrame.LookVector)
    dir = flat(dir)

    if not y or dir.Magnitude < .0001 then return end

    local v = ang(0,y,0):VectorToObjectSpace(dir.Unit)

    return wrap(math.atan2(v.X,-v.Z))
end

function cap(v,n)
    return clamp(v,-n,n)
end

function capvec(v,n)
    local m = v.Magnitude

    if m > n and m > 0 then
        return v*(n/m)
    end

    return v
end

function spring()
    return {x = 0,v = 0}
end

function reset(s)
    s.x = 0
    s.v = 0
end

-- Nameless Admin style spring: explicit position/velocity state stepped with
-- semi-implicit Euler in fixed-size substeps and reset if it diverges.
-- freq is the angular frequency in rad/s.
local springStep = 1/240

function step(s,goal,freq,damp,dt)
    if not goal or goal ~= goal or abs(goal) == math.huge then
        goal = 0
    end

    if not freq or freq ~= freq or freq <= 0 or freq == math.huge then
        freq = 1
    end

    damp = clamp(damp or 1,0,2)

    if not dt or dt ~= dt or dt <= 0 then return s.x end
    dt = clamp(dt,0,1/15)

    local x,v = s.x,s.v

    if not x or x ~= x or abs(x) == math.huge then
        x = goal
        v = 0
    end

    if not v or v ~= v or abs(v) == math.huge then
        v = 0
    end

    local n = max(1,math.ceil(dt/springStep))
    local h = dt/n
    local k = freq*freq
    local c = 2*freq*damp

    for _ = 1,n do
        local accel = (goal-x)*k-v*c

        v += accel*h
        x += v*h

        if x ~= x or abs(x) > 10 then
            x = goal
            v = 0
            break
        end
    end

    s.x = x
    s.v = v

    return x
end

function limit(s,low,high)
    if s.x < low then
        s.x = low
        s.v = max(s.v,0)
    elseif s.x > high then
        s.x = high
        s.v = min(s.v,0)
    end
end

function settle(s)
    if abs(s.x) < eps and abs(s.v) < veps then
        reset(s)
    end
end

local head = spring()
local headPitch = spring()
local pitch = spring()
local roll = spring()
local hit = spring()
local bankSpring = spring()
local camSpring = spring()

local mov = {
    yaw = 0,
    lastyaw = 0,
    av = 0,
    bank = 0,
    drift = zero,
    fwd = 0,
    side = 0,
    push = 0,
    sidepush = 0,
    strafe = 0,
    bias = 0,
    pitch = 0,
    roll = 0,
    vy = 0,
    ground = true,
    paused = false
}

local walk = {
    on = false,
    time = 0,
    fwd = 0,
    side = 0,
    bank = 0
}

local kick = {
    on = false,
    t = 0,
    px = 0,
    rz = 0,
    p = 0,
    r = 0,
    power = 0,
    stop = false
}

local feet = {
    h = 3,
    off = zero,
    pos = nil,
    fix = zero,
    ready = false
}

local speed = 0
local clock = 0
local ready = false
local flipped = false
local rest = 0
local wasfp = false

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
params.RespectCanCollide = true

local ignore = {
    [states.Physics] = true,
    [states.Ragdoll] = true,
    [states.Swimming] = true,
    [states.Climbing] = true,
    [states.FallingDown] = true,
    [states.GettingUp] = true,
    [states.Dead] = true
}

function isfp(cam)
    if plr.CameraMode == Enum.CameraMode.LockFirstPerson then return true end
    if not cam then return false end

    return (cam.Focus.Position-cam.CFrame.Position).Magnitude < fpdist
end

function skip()
    if not hum or not root then return true end

    return hum.Health <= 0 or hum.Sit or hum.PlatformStand
        or root.Anchored or ignore[hum:GetState()] == true
end

local pitchedNeck,basePose,writtenPose

-- Remove only our last offset before the Animator runs. It may skip a frame,
-- or another controller may already have replaced the pose.
local function restorePitch()
    if not pitchedNeck then return end
    if pitchedNeck.Transform == writtenPose then
        pitchedNeck.Transform = basePose
    end
    pitchedNeck,basePose,writtenPose = nil,nil,nil
end

local function resetHeadPitch()
    restorePitch()
    reset(headPitch)
end

local function applyHeadPitch()
    restorePitch()
    if not alive or headPitch.x == 0 or not char or char ~= plr.Character
        or not char.Parent or not hum.Parent or not root.Parent or not workspace.CurrentCamera
        or mov.paused or skip() then return end

    local skull = char:FindFirstChild("Head")
    local torso = char:FindFirstChild("UpperTorso")
    if not skull or not torso then return end

    local neck = skull:FindFirstChild("Neck") or torso:FindFirstChild("Neck")
    if not neck or not (neck:IsA("AnimationConstraint") or neck:IsA("Motor6D"))
        or not neck.Enabled or neck.Part0 ~= torso or neck.Part1 ~= skull then return end

    -- Local X after the animated yaw keeps diagonal looks and head float intact.
    basePose = neck.Transform
    neck.Transform = basePose*samplePitch(headPitch.x)
    pitchedNeck,writtenPose = neck,neck.Transform
end

for _,name in ipairs({"LockGui","LockCrosshair"}) do
    local old = pg:FindFirstChild(name)
    if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = "LockGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pg

local btn = Instance.new("ImageButton")
btn.Name = "LockBtn"
btn.Size = UDim2.fromOffset(54,54)
btn.Position = UDim2.new(.5,0,1,-85)
btn.AnchorPoint = Vector2.new(.5,.5)
btn.BackgroundTransparency = 1
btn.BorderSizePixel = 0
btn.Image = ""
btn.AutoButtonColor = false
btn.Active = true
btn.Selectable = true
btn.ZIndex = 10
btn.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1,0)
corner.Parent = btn

local icon = Instance.new("ImageLabel")
icon.Name = "Icon"
icon.Size = UDim2.fromOffset(34,34)
icon.Position = UDim2.fromScale(.5,.5)
icon.AnchorPoint = Vector2.new(.5,.5)
icon.BackgroundTransparency = 1
icon.Image = "rbxasset://textures/MouseLockedCursor.png"
icon.ImageColor3 = Color3.new(1,1,1)
icon.Active = false
icon.ZIndex = 11
icon.Parent = btn



local crossgui = Instance.new("ScreenGui")
crossgui.Name = "LockCrosshair"
crossgui.ResetOnSpawn = false
crossgui.IgnoreGuiInset = true
crossgui.DisplayOrder = 49
crossgui.Parent = pg

local cross = Instance.new("ImageLabel")
cross.Size = UDim2.fromOffset(32,32)
cross.Position = UDim2.fromScale(.5,.5)
cross.AnchorPoint = Vector2.new(.5,.5)
cross.BackgroundTransparency = 1
cross.Image = "rbxasset://textures/MouseLockedCursor.png"
cross.Visible = false
cross.Active = false
cross.Parent = crossgui

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(5,5)
dot.Position = UDim2.fromScale(.5,.5)
dot.AnchorPoint = Vector2.new(.5,.5)
dot.BackgroundColor3 = Color3.new(1,1,1)
dot.BorderSizePixel = 0
dot.Visible = false
dot.Parent = crossgui

local round = Instance.new("UICorner")
round.CornerRadius = UDim.new(1,0)
round.Parent = dot

local dragging = false
local pressed
local start
local startpos
local focused = true

function releasemouse()
    if captured then
        captured = false

        uis.MouseBehavior = oldmouse or Enum.MouseBehavior.Default

        if oldicon ~= nil then
            uis.MouseIconEnabled = oldicon
        end

        oldmouse = nil
        oldicon = nil
    end

    cross.Visible = false
    dot.Visible = false
end

function setlock(on)
    lock = on

    if lock then
        icon.ImageColor3 = Color3.fromRGB(0,120,255)
    else
        icon.ImageColor3 = Color3.new(1,1,1)

        releasemouse()
    end
end

function updatelock()
    local cam = workspace.CurrentCamera

    if not alive or not lock or not focused or free or gs.MenuIsOpen
        or uis:GetFocusedTextBox() or not hum or not root
        or not root.Parent or skip() or not cam
        or cam.CameraType == Enum.CameraType.Scriptable then

        releasemouse()
        return
    end

    if uis.MouseEnabled then
        if not captured then
            oldmouse = uis.MouseBehavior
            oldicon = uis.MouseIconEnabled
            captured = true
        end

        uis.MouseBehavior = Enum.MouseBehavior.LockCenter
        uis.MouseIconEnabled = false
    end

    cross.Visible = cross.IsLoaded
    dot.Visible = not cross.IsLoaded
end

trackconn(btn.InputBegan:Connect(function(i)
    if not alive or pressed then return end

    if i.UserInputType ~= Enum.UserInputType.MouseButton1
        and i.UserInputType ~= Enum.UserInputType.Touch then return end

    pressed = i
    dragging = false

    start = Vector2.new(i.Position.X,i.Position.Y)
    startpos = btn.AbsolutePosition+btn.AbsoluteSize/2
end))

trackconn(uis.InputChanged:Connect(function(i)
    if not alive or not pressed then return end

    if pressed.UserInputType == Enum.UserInputType.Touch then
        if i ~= pressed then return end
    elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end

    local pos = Vector2.new(i.Position.X,i.Position.Y)
    local d = pos-start

    if not dragging and d.Magnitude > 8 then
        dragging = true
    end

    if not dragging then return end

    local size = gui.AbsoluteSize
    local half = btn.AbsoluteSize/2
    local p = startpos+d

    local x = clamp(p.X,half.X,max(half.X,size.X-half.X))
    local y = clamp(p.Y,half.Y,max(half.Y,size.Y-half.Y))

    btn.Position = UDim2.fromOffset(x,y)
end))

trackconn(uis.InputEnded:Connect(function(i)
    if not alive then return end

    if i.KeyCode == Enum.KeyCode.LeftAlt then
        free = false
    end

    if not pressed then return end

    if pressed.UserInputType == Enum.UserInputType.Touch then
        if i ~= pressed then return end
    elseif i.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    local pos = Vector2.new(i.Position.X,i.Position.Y)
    local clicked = not dragging and (pos-start).Magnitude <= 8

    pressed = nil
    dragging = false

    if clicked and i.UserInputState ~= Enum.UserInputState.Cancel then
        setlock(not lock)
    end
end))

trackconn(btn.Activated:Connect(function(i)
    if not alive then return end
    if i and i.KeyCode == Enum.KeyCode.ButtonA then
        setlock(not lock)
    end
end))

trackconn(uis.InputBegan:Connect(function(i,gp)
    if not alive or gp or uis:GetFocusedTextBox() then return end

    if i.KeyCode == Enum.KeyCode.LeftShift or i.KeyCode == Enum.KeyCode.RightShift then
        setlock(not lock)
    elseif i.KeyCode == Enum.KeyCode.LeftAlt then
        free = true
        releasemouse()
    end
end))

trackconn(uis.WindowFocusReleased:Connect(function()
    focused = false
    pressed = nil
    dragging = false
    free = false

    releasemouse()
end))

trackconn(uis.WindowFocused:Connect(function()
    if not alive then return end
    focused = true
end))

setlock(false)


function getheight()
    if not hum or not root then return 3 end

    local h = root.Size.Y/2+hum.HipHeight

    if hum.RigType == Enum.HumanoidRigType.R15 then
        return max(h,.1)
    end

    local leg = left or right

    return max(h+(leg and leg:IsA("BasePart") and leg.Size.Y or 2),.1)
end

function resetfeet()
    feet.off = zero
    feet.pos = nil
    feet.fix = zero
    feet.ready = false
end

function getoff()
    if not root then return zero end

    local v = (root.CFrame.UpVector-Vector3.yAxis)*feet.h*foot.amt

    return capvec(flat(v),foot.reach)
end

function cast(d)
    if not root or not char then return zero end
    if not foot.collide then return d end

    local dist = d.Magnitude

    if dist < foot.dead then return zero end

    local dir = d.Unit
    local s = root.Size

    local box = Vector3.new(
        max(s.X*.85,.1),
        max(s.Y*.75,.1),
        max(s.Z*.85,.1)
    )

    local cf = CFrame.new(root.Position)*ang(0,yaw(root.CFrame.LookVector) or mov.yaw,0)
    local res = workspace:Blockcast(cf,box,dir*(dist+foot.gap),params)

    if not res then return d end

    return dir*clamp(res.Distance-foot.gap,0,dist)
end

function rotate(p,r)
    if not gyro or not gyro.Parent then return end

    gyro.CFrame = ang(0,mov.yaw,0)*ang(p,0,r)
end

function fixfeet(dt)
    if not alive or not char or not char.Parent or not hum or not root or not root.Parent then return end

    if not gyro or not gyro.Parent or not gyro.Enabled or skip() or not foot.on then
        resetfeet()
        return
    end

    local state = hum:GetState()

    if hum.FloorMaterial == Enum.Material.Air or state == states.Jumping or state == states.Freefall then
        resetfeet()
        return
    end

    dt = clamp(dt,.0001,1/15)

    feet.h = lerp(feet.h,max(getheight()-foot.offset,0),ease(foot.speed,dt))

    local off = getoff()
    local pos = root.Position

    if not feet.ready or (feet.pos and (pos-feet.pos).Magnitude > foot.tp) then
        feet.off = off
        feet.pos = pos
        feet.fix = zero
        feet.ready = true
        return
    end

    local d = off-feet.off

    feet.off = off
    feet.fix = zero

    if d.Magnitude < foot.dead then
        feet.pos = pos
        return
    end

    local fix = cast(capvec(d,min(foot.step,foot.vel*dt)))

    if fix.Magnitude > foot.dead then
        root.CFrame += fix
        feet.fix = fix
    end

    feet.pos = root.Position
end

function stopkick()
    kick.on = false
    kick.t = 0
    kick.px = 0
    kick.rz = 0
    kick.p = 0
    kick.r = 0
    kick.power = 0
    kick.stop = false
end

function dokick()
    if not bounce.on or bounce.loops <= 0 or walk.time < bounce.min then return end

    local power = clamp(walk.time/max(bounce.charge,.001),0,1)
    local p = rad(bounce.pitch)*walk.fwd
    local r = rad(bounce.roll)*walk.side-walk.bank*bounce.bank

    local x = -pitch.x*.35
    local z = -roll.x*.35

    if abs(x) > abs(p) then p = x end
    if abs(z) > abs(r) then r = z end

    p = cap(p,rad(bounce.pitch))
    r = cap(r,rad(bounce.roll))

    if abs(p) < .001 and abs(r) < .001 then return end

    pitch.x += kick.p
    roll.x += kick.r

    stopkick()

    kick.on = true
    kick.px = p
    kick.rz = r
    kick.power = power
end

function wobble(moving,ground,dt)
    if not kick.on then return 0,0 end

    if moving or not ground then
        kick.stop = true
    end

    if kick.stop then
        local a = ease(bounce.recover,dt)

        kick.p = lerp(kick.p,0,a)
        kick.r = lerp(kick.r,0,a)

        if abs(kick.p) < .0001 and abs(kick.r) < .0001 then
            stopkick()
            return 0,0
        end

        return kick.p,kick.r
    end

    kick.t += dt

    local t = kick.t-bounce.delay

    if t <= 0 then return 0,0 end

    local freq = max(bounce.freq,.01)
    local len = max(bounce.loops,1)/freq
    local a = clamp(t/len,0,1)

    if a >= 1 then
        stopkick()
        return 0,0
    end

    local wave = math.sin(t*freq*tau)
    local decay = math.exp(-bounce.decay*a)
    local fadein = smooth(t/max(bounce.fade,.001))
    local fadeout = 1-smooth((a-.875)/.125)
    local amt = wave*decay*fadein*fadeout*kick.power

    kick.p = kick.px*amt
    kick.r = kick.rz*amt

    return kick.p,kick.r
end

function resetmov()
    resetfeet()
    stopkick()
    resetHeadPitch()

    reset(pitch)
    reset(roll)
    reset(hit)
    reset(bankSpring)
    reset(camSpring)

    mov.drift = zero
    mov.av = 0
    mov.bank = 0
    mov.fwd = 0
    mov.side = 0
    mov.push = 0
    mov.sidepush = 0
    mov.strafe = 0
    mov.bias = 0
    mov.pitch = 0
    mov.roll = 0
    mov.vy = 0

    walk.on = false
    walk.time = 0
    walk.fwd = 0
    walk.side = 0
    walk.bank = 0

    if root and root.Parent then
        mov.yaw = yaw(root.CFrame.LookVector) or 0
        mov.lastyaw = mov.yaw
    end

    if hum and hum.Parent then
        mov.ground = hum.FloorMaterial ~= Enum.Material.Air
    end
end

function cleanup()
    id += 1

    if humconn then
        humconn:Disconnect()
        humconn = nil
    end

    resetmov()
    reset(head)
    releasemouse()

    if track then
        track:Stop(.1)
        track:Destroy()
    end

    if anim then anim:Destroy() end
    if gyro then gyro:Destroy() end
    if att then att:Destroy() end

    if hum and hum.Parent then
        if oldrot ~= nil then
            hum.AutoRotate = oldrot
        end

        hum.CameraOffset = oldoffset
    end

    params.FilterDescendantsInstances = {}

    char,hum,root = nil,nil,nil
    att,gyro = nil,nil
    left,right = nil,nil
    anim,track = nil,nil
    oldrot = nil

    camoffset = 0
    oldoffset = zero

    mov.yaw = 0
    mov.lastyaw = 0
    mov.ground = true
    mov.paused = false

    feet.h = 3

    speed = 0
    clock = 0
    ready = false
    flipped = false
    rest = 0
    timer = 0
    lastside = 1
    wasfp = false
end

function shutdown()
    if not alive then return end
    alive = false

    if _G[runkey] == shutdown then
        _G[runkey] = nil
    end

    pcall(function() rs:UnbindFromRenderStep("MOVEMENT") end)
    pcall(function() rs:UnbindFromRenderStep("LOCKOFFSET") end)

    if phys then
        phys:Disconnect()
        phys = nil
    end

    for _,c in ipairs(conns) do
        if c.Connected then
            c:Disconnect()
        end
    end
    table.clear(conns)

    cleanup()

    if gui and gui.Parent then gui:Destroy() end
    if crossgui and crossgui.Parent then crossgui:Destroy() end
end

_G[runkey] = shutdown

function loadanim(h,num)
    local animator = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator",5)

    if not alive or num ~= id then return end
    if not animator then return warn("no animator") end

    local a = Instance.new("Animation")
    a.AnimationId = animcfg.id

    local ok,tr = pcall(function()
        return animator:LoadAnimation(a)
    end)

    if not ok then
        a:Destroy()
        warn(tr)
        return
    end

    if not alive or num ~= id then
        tr:Destroy()
        a:Destroy()
        return
    end

    anim = a
    track = tr

    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = true
    track:Play(animcfg.fade,1,0)
    track:AdjustWeight((animcfg.baseweight or 1)/2.1,animcfg.fade)

    speed = 0
    clock = 0
    ready = false
end

function setup(c)
    if not alive or c ~= plr.Character then return end

    cleanup()

    local num = id
    local h = c:WaitForChild("Humanoid",10)
    local hrp = c:WaitForChild("HumanoidRootPart",10)

    if not alive or num ~= id or not h or not hrp or not c.Parent or c ~= plr.Character then return end

    char = c
    hum = h
    root = hrp

    oldrot = hum.AutoRotate
    oldoffset = hum.CameraOffset
    hum.AutoRotate = false

    left = c:FindFirstChild("LeftFoot") or c:FindFirstChild("Left Leg")
    right = c:FindFirstChild("RightFoot") or c:FindFirstChild("Right Leg")

    mov.yaw = yaw(root.CFrame.LookVector) or 0
    mov.lastyaw = mov.yaw
    mov.ground = hum.FloorMaterial ~= Enum.Material.Air

    feet.h = max(getheight()-foot.offset,0)

    resetfeet()

    params.FilterDescendantsInstances = {c}
    params.CollisionGroup = root.CollisionGroup

    att = Instance.new("Attachment")
    att.Name = "VantaSocket"
    att.Parent = root

    gyro = Instance.new("AlignOrientation")
    gyro.Name = "VantaGyro"
    gyro.Mode = Enum.OrientationAlignmentMode.OneAttachment
    gyro.Attachment0 = att
    gyro.RigidityEnabled = false
    gyro.ReactionTorqueEnabled = false
    gyro.Responsiveness = turn.resp
    gyro.MaxTorque = turn.torque
    gyro.MaxAngularVelocity = turn.maxspeed
    gyro.CFrame = ang(0,mov.yaw,0)
    gyro.Parent = root

    humconn = hum.Destroying:Connect(function()
        cleanup()
    end)

    task.spawn(loadanim,hum,num)
end

function getlook(dir,cam,moving,fp,dt)
    local lim = rad(look.max)
    local inv = rad(look.invmax)
    local blind = rad(clamp(look.max+look.blind,0,180))
    local release = max(0,blind-rad(look.release))
    local a = 0

    if fp then
        flipped = false
        a = cam or rest

        if abs(a) > rad(look.backlimit) then
            a = lim*lastside
        elseif abs(a) > .01 then
            lastside = a > 0 and 1 or -1
        end

        local goal = cap(a,lim)

        rest = goal

        return goal
    end

    if moving and dir then
        a = dir

        if cam then
            local d = abs(wrap(cam-dir))
            local t = 1-clamp((d-rad(65))/rad(100),0,1)

            a = lerpang(dir,cam,look.moving*t)
        end
    elseif cam then
        a = cam*look.idle
    end

    if look.flip then
        flipped = true
    elseif look.flipbehind then
        if flipped then
            if abs(a) < release then
                flipped = false
            end
        elseif abs(a) > blind then
            flipped = true
        end
    else
        flipped = false
    end

    local goal = flipped and cap(wrap(a+pi),inv) or cap(a,lim)

    if moving and not flipped then
        goal += cap(-mov.av*look.lead,rad(look.maxlead))
    end

    goal = cap(goal,lim)

    if moving then
        rest = goal
    else
        rest = lerp(rest,goal,ease(look.recover,dt))
        goal = rest
    end

    return goal
end

function gettime(a,len)
    local s = animcfg.sens or 1
    local scaled = a*s

    if animcfg.reverse then scaled = -scaled end

    return ((scaled+rad(animcfg.offset))%tau)/tau*len
end

function sync(goal,fp,dt,cam)
    local freq = fp and look.lockfreq or look.freq
    local damp = fp and look.lockdamp or look.damp
    local lim = rad(fp and look.max or look.max+look.extra)

    step(head,goal,freq,damp,dt)
    limit(head,-lim,lim)

    if cam and hum.RigType == Enum.HumanoidRigType.R15 then
        local elevation = math.asin(clamp(cam.CFrame.LookVector.Y,-1,1))
        step(headPitch,clamp(elevation,pitchMin,pitchMax),freq,damp,dt)
        limit(headPitch,pitchMin,pitchMax)
        if abs(elevation) < eps then settle(headPitch) end
    else
        resetHeadPitch()
    end

    if not track then return end

    if not track.IsPlaying then
        track:Play(animcfg.fade,1,0)
        track:AdjustWeight((animcfg.baseweight or 1)/2.1,animcfg.fade)
        speed = 0
        ready = false
    end

    local len = track.Length

    if len <= 0 then return end

    local s = animcfg.sens or 1
    local target = gettime(head.x,len)

    if fp then
        track:AdjustSpeed(0)
        track.TimePosition = target

        ready = true
        speed = 0
        clock = 0
        wasfp = true

        return
    end

    if wasfp then
        wasfp = false
        speed = 0
        clock = 0
    end

    if not ready then
        track.TimePosition = target
        track:AdjustSpeed(0)

        ready = true
        speed = 0
        clock = 0
        return
    end

    -- Playback rate driven by head angular velocity ONLY (no gain correction)
    local dir = animcfg.reverse and -1 or 1
    local vel = (head.v*s)/tau*len*dir
    local want = cap(vel,animcfg.maxspeed)

    speed = lerp(speed,want,fade(animcfg.smooth,dt))

    if abs(head.v*s) < .015 and abs(speed) < .01 then
        speed = 0
    end

    track:AdjustSpeed(speed)

    -- Hard resync: snap TimePosition directly every animcfg.sync seconds
    clock += dt

    if clock >= animcfg.sync then
        clock %= animcfg.sync
        track.TimePosition = target
    end
end

function land(ground,dt)
    local vy = root.AssemblyLinearVelocity.Y

    if landing.on then
        if ground and not mov.ground then
            hit.v -= landing.impulse
        end
    else
        reset(hit)
    end

    mov.vy = vy
    mov.ground = ground

    step(hit,0,landing.freq,landing.damp,dt)
    settle(hit)

    return hit.x
end

function doturn(dir,cam,moving,fp,dt)
    local goal = mov.yaw
    local move = yaw(dir)
    local view = cam and yaw(cam.CFrame.LookVector)
    local spd = turn.speed

    if fp then
        if moving and move then
            goal = move
            spd = turn.lockspeed
        elseif view then
            goal = view
            spd = turn.idlespeed
        end
    elseif moving and turn.followcam and view then
        goal = view
    elseif moving and move then
        goal = move
    elseif not moving and turn.idlecam and view then
        goal = view
    end

    mov.yaw = lerpang(mov.yaw,goal,ease(spd,dt))

    local av = wrap(mov.yaw-mov.lastyaw)/max(dt,.001)
    local b = 0

    if bank.on then
        b = cap(rad(cap(av,12)*bank.amt),rad(bank.max))

        if not moving then b *= bank.idle end
        if bank.flip then b = -b end
    end

    step(bankSpring,b,bank.freq,bank.damp,dt)
    mov.bank = bankSpring.x

    mov.av = lerp(mov.av,cap(av,12),ease(bank.smooth,dt))
    mov.lastyaw = mov.yaw
end

function dolean(dir,cam,moving,ground,dt)
    if moving then
        walk.time += dt
    elseif walk.on then
        if ground then dokick() end
        walk.time = 0
    end

    walk.on = moving

    local velocity = root.AssemblyLinearVelocity
    local horiz = flat(velocity)
    local speed = horiz.Magnitude
    local speedLimit = abs(hum.WalkSpeed)

    if speedLimit <= .1 then speedLimit = 16 end

    local speedFactor = clamp(speed/speedLimit,0,1.5)
    local movement = dir
    local mag = movement.Magnitude

    if mag > .001 then
        movement = movement/mag
    elseif speed > .05 then
        movement = horiz/speed
    else
        movement = zero
    end

    local rootLook = flat(root.CFrame.LookVector)

    if rootLook.Magnitude > .001 then
        rootLook = rootLook.Unit
    else
        rootLook = Vector3.new(0,0,-1)
    end

    local cameraForward = rootLook
    local cameraRight = Vector3.new(1,0,0)
    local cameraPitch = 0

    if cam then
        local look = cam.CFrame.LookVector
        local lf = flat(look)
        local rf = flat(cam.CFrame.RightVector)

        if lf.Magnitude > .001 then cameraForward = lf.Unit end
        if rf.Magnitude > .001 then cameraRight = rf.Unit end

        cameraPitch = clamp(look.Y,-1,1)*lean.cameraRange
    end

    local forwardInput = movement.X*cameraForward.X+movement.Z*cameraForward.Z
    local sideInput = movement.X*cameraRight.X+movement.Z*cameraRight.Z
    local maxp = rad(lean.maxpitch)
    local maxr = rad(lean.maxroll)
    local p = clamp(-forwardInput*lean.pitch*speedFactor-velocity.Y*lean.vertical+cameraPitch*lean.camera,-maxp,maxp)
    local r = clamp(-sideInput*lean.roll*speedFactor,-maxr,maxr)

    if moving then
        local localv = ang(0,mov.yaw,0):VectorToObjectSpace(movement)

        walk.fwd = cap(-localv.Z,1)
        walk.side = cap(localv.X,1)
        walk.bank = mov.bank
    end

    step(pitch,p,lean.freq,lean.damp,dt)
    step(roll,r,lean.sidefreq,lean.sidedamp,dt)
    step(camSpring,cameraPitch,lean.cameraFreq,lean.cameraDamp,dt)

    local impact = land(ground,dt)
    local x,z = wobble(moving,ground,dt)

    if not moving then
        if abs(p) < eps then settle(pitch) end
        if abs(r) < eps then settle(roll) end
    end

    mov.pitch = pitch.x+camSpring.x*lean.cameraTilt+impact+x
    mov.roll = roll.x+bankSpring.x+z

    rotate(mov.pitch,mov.roll)
end

function dbg(ground,dt)
    if not debugmode then return end

    timer += dt

    if timer < debugdelay then return end

    timer %= debugdelay

    local x,y,z = root.CFrame:ToOrientation()

    print(string.format(
        "pitch %.2f | roll %.2f | actual %.2f %.2f %.2f | head %.2f | bank %.2f | height %.2f | fix %.4f | kick %s | ground %s | lock %s",
        math.deg(mov.pitch),
        math.deg(mov.roll),
        math.deg(x),
        math.deg(y),
        math.deg(z),
        math.deg(head.x),
        math.deg(mov.bank),
        feet.h,
        feet.fix.Magnitude,
        tostring(kick.on),
        tostring(ground),
        tostring(lock)
    ))
end

trackconn(rs.PreAnimation:Connect(restorePitch))
trackconn(rs.PreSimulation:Connect(applyHeadPitch))
trackconn(plr.CharacterAdded:Connect(setup))

trackconn(plr.CharacterRemoving:Connect(function(c)
    if not alive then return end
    if c == char or not char then
        cleanup()
    end
end))

if plr.Character then
    task.spawn(setup,plr.Character)
end

rs:BindToRenderStep("LOCKOFFSET",Enum.RenderPriority.Camera.Value-1,function(dt)
    if not alive or not hum or not hum.Parent or not root or not root.Parent then return end

    local cam = workspace.CurrentCamera

    if not cam then return end

    local goal = 0

    if lock and not isfp(cam) and not skip()
        and cam.CameraType ~= Enum.CameraType.Scriptable then
        goal = offset
    end

    camoffset = lerp(camoffset,goal,ease(14,dt))

    if abs(camoffset-goal) < .001 then
        camoffset = goal
    end

    if camoffset ~= 0 then
        local rightvec = flat(cam.CFrame.RightVector)

        if rightvec.Magnitude > .0001 then
            local worldoff = rightvec.Unit*camoffset
            local localoff = root.CFrame:VectorToObjectSpace(worldoff)

            hum.CameraOffset = oldoffset+localoff
        end
    else
        hum.CameraOffset = oldoffset
    end
end)

rs:BindToRenderStep("MOVEMENT",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not alive then return end

    updatelock()

    if not char or not hum or not root then return end

    if not char.Parent or not root.Parent or hum.Health <= 0 then
        if gyro then gyro.Enabled = false end

        resetHeadPitch()
        resetfeet()
        releasemouse()
        return
    end

    if not gyro or not gyro.Parent then
        resetHeadPitch()
        return
    end

    dt = clamp(dt,.0001,1/15)

    if skip() then
        gyro.Enabled = false
        hum.AutoRotate = oldrot

        if not mov.paused then
            resetmov()
            mov.paused = true
        end

        if track and track.IsPlaying then
            track:AdjustSpeed(0)
        end

        speed = 0
        return
    end

    if mov.paused then
        resetmov()

        feet.h = getheight()
        mov.paused = false
        gyro.CFrame = ang(0,mov.yaw,0)
    end

    gyro.Enabled = true
    hum.AutoRotate = false

    local cam = workspace.CurrentCamera
    local fp = lock or isfp(cam)
    local dir = flat(hum.MoveDirection)
    local moving = dir.Magnitude > mindir
    local ground = hum.FloorMaterial ~= Enum.Material.Air

    if not moving then dir = zero end

    doturn(dir,cam,moving,fp,dt)

    local move = moving and getangle(dir) or nil
    local view = cam and getangle(cam.CFrame.LookVector) or nil
    local goal = getlook(move,view,moving,fp,dt)

    sync(goal,fp,dt,cam)
    dolean(dir,cam,moving,ground,dt)
    dbg(ground,dt)
end)

phys = rs.PostSimulation:Connect(fixfeet)
