--[[
	========================================================
	  Gaze's player reflection
	 https://scriptblox.com/u/Gaze
 	--------------------------------------------------------
	 DO NOT obfuscate the script keep this open for everyone
	 cooler with pshade :]
	========================================================
]]

local cr = cloneref or function(v) return v end
local svc = setmetatable({}, {
	__index = function(_, k)
		return cr(game:GetService(k))
	end,
})

local rs = svc.RunService
local BIND = "ReflectionStep"
if svc.CoreGui:FindFirstChild("ReflectionGui") or (svc.Players.LocalPlayer and svc.Players.LocalPlayer:FindFirstChild("PlayerGui") and svc.Players.LocalPlayer.PlayerGui:FindFirstChild("ReflectionGui")) then return end

local pls = svc.Players
local ws = svc.Workspace
local cg = svc.CoreGui

local mrd = 15
local fs = 0.35
local fe = 0.75
local bt = 0.55
local dist = 1
local maxPlr = 150
local ov = 1.05
local thick = 0.05
local fadeCheck = true
local fadeRange = 60
local fadeSpeed = 12
local fadeAmt = 0.95
local fadeSpread = 0.35
local fadeGrow = 0
local fadeDead = 0.2
local fadeFull = 0.7
local ownFeet = {LeftFoot=true,RightFoot=true,["Left Leg"]=true,["Right Leg"]=true,LeftLowerLeg=true,RightLowerLeg=true}
local ownIgn = true
local ownDead = 0.7
local ownAmt = 0.35
local lodFar = 110
local occStep = 2
local flrRec = 0.1
local flrMov = 2

local lp = pls.LocalPlayer
local cam = ws.CurrentCamera
local abs, max, min = math.abs, math.max, math.min
local gui, vpf, pt, vcam
local refs = {}
local fDirty = true
local fr = 0
local slotN = 0
local DOWN = Vector3.new(0, -mrd, 0)
local pOff = CFrame.new(0, 0, -(dist + thick / 2))
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local tracked = {}
local watch = {"BasePart","Accessory","Clothing","ShirtGraphic","BodyColors","CharacterMesh","SurfaceAppearance","WrapLayer","Humanoid"}
local S = fadeSpread
local OFFS = {
	Vector3.new(0,0,0),
	Vector3.new(S,0,0),Vector3.new(-S,0,0),
	Vector3.new(0,S,0),Vector3.new(0,-S,0),
	Vector3.new(0,0,S),Vector3.new(0,0,-S),
}
local NS = #OFFS
local nMax = math.ceil(fadeFull * NS - 1e-6)

local function rbFlt()
	fDirty = false
	local f = {}
	for _, r in pairs(refs) do f[#f + 1] = r.char end
	rp.FilterDescendantsInstances = f
end

local function rmRef(plr)
	local r = refs[plr]
	if r then
		refs[plr] = nil
		fDirty = true
		for _, cn in ipairs(r.conns) do cn:Disconnect() end
		if r.clone then r.clone:Destroy() end
	end
end

local function mcf(oc, fy)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = oc:GetComponents()
	return CFrame.new(x, (2 * fy) - y, z, -r00, r01, r02, r10, -r11, -r12, -r20, r21, r22)
end

local function pTree(a, b, out)
	local pool = {}
	for _, ch in ipairs(b:GetChildren()) do
		pool[ch.Name] = pool[ch.Name] or {}
		table.insert(pool[ch.Name], ch)
	end
	local used = {}
	for _, ch in ipairs(a:GetChildren()) do
		local k = ch.Name
		used[k] = (used[k] or 0) + 1
		local m = pool[k] and pool[k][used[k]]
		if m and m.ClassName == ch.ClassName then
			if ch:IsA("BasePart") then
				table.insert(out, {ch, m, f = 0, tg = 0, rOn = false, vis = true})
			end
			pTree(ch, m, out)
		end
	end
end

local function cRad(r)
	local hp = r.hrp.Position
	local m = 4
	for _, p in ipairs(r.pairs) do
		local a = p[1]
		if a.Parent then
			local x = (a.Position - hp).Magnitude + p.qr
			if x > m then m = x end
		end
	end
	r.mrad = m + 2
end

local function bld(r)
	if r.clone then r.clone:Destroy() r.clone = nil end
	r.pairs = {}
	local c = r.char
	c.Archivable = true
	local cln = c:Clone()
	if not cln then return end

	local prs = {}
	pTree(c, cln, prs)

	for _, v in ipairs(cln:GetDescendants()) do
		if v:IsA("LuaSourceContainer") or v:IsA("Sound") or v:IsA("BillboardGui")
			or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Light")
			or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("ForceField")
			or v:IsA("Highlight") then
			v:Destroy()
		elseif v:IsA("Humanoid") then
			v.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			v.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end

	local hrp = r.hrp
	for _, p in ipairs(prs) do
		local a, b = p[1], p[2]
		b.Anchored = true
		b.CanCollide = false
		b.CastShadow = false
		b.Material = Enum.Material.SmoothPlastic
		local sz = a.Size
		p.sz = sz
		p.hx = sz.X * 0.5 + fadeGrow
		p.hy = sz.Y * 0.5 + fadeGrow
		p.hz = sz.Z * 0.5 + fadeGrow
		p.qr = sz.Magnitude * 0.5 + fadeGrow * 1.8
		p.own = (r.isLocal and ownFeet[a.Name]) and true or false
		if a == hrp then
			p.root = true
			b.Transparency = 1
		end
	end

	r.clone = cln
	r.pairs = prs
	r.scale = c:GetScale()
	r.lfy = nil
	cRad(r)
end

local function sTick(r)
	if r.scale ~= r.char:GetScale() then bld(r) return end
	for _, p in ipairs(r.pairs) do
		local a = p[1]
		if a.Parent then
			local sz = a.Size
			if sz ~= p.sz then
				p.sz = sz
				p[2].Size = sz
				p.hx = sz.X * 0.5 + fadeGrow
				p.hy = sz.Y * 0.5 + fadeGrow
				p.hz = sz.Z * 0.5 + fadeGrow
				p.qr = sz.Magnitude * 0.5 + fadeGrow * 1.8
			end
		end
	end
	cRad(r)
end

local function addRef(plr, c)
	if refs[plr] and refs[plr].char == c then return end
	rmRef(plr)
	local hrp = c:WaitForChild("HumanoidRootPart", 5)
	if not hrp or not vpf or not plr.Parent or plr.Character ~= c then return end
	if refs[plr] then return end

	slotN = slotN + 1
	local r = {
		char = c, hrp = hrp, pairs = {}, conns = {}, dirty = false, dirtyAt = 0,
		isLocal = (plr == lp), mrad = 6, slot = slotN, castT = 0,
		slow = os.clock() + math.random() * 0.5, cands = {}, blk = false, step = 1, upd = true, doOcc = false,
	}
	refs[plr] = r
	fDirty = true

	local function mkDrt(v)
		for _, cls in ipairs(watch) do
			if v:IsA(cls) then
				r.dirty = true
				r.dirtyAt = os.clock() + 0.3
				return
			end
		end
	end
	table.insert(r.conns, c.DescendantAdded:Connect(mkDrt))
	table.insert(r.conns, c.DescendantRemoving:Connect(mkDrt))

	bld(r)
end

local function trk(plr)
	if tracked[plr] then return end
	tracked[plr] = true
	plr.CharacterAdded:Connect(function(c)
		task.wait(0.5)
		addRef(plr, c)
	end)
	plr.CharacterRemoving:Connect(function() rmRef(plr) end)
	if plr.Character then task.spawn(addRef, plr, plr.Character) end
end

local function stop()
	pcall(function() rs:UnbindFromRenderStep(BIND) end)
	for p in pairs(refs) do rmRef(p) end
	if gui then gui:Destroy() gui, vpf, vcam = nil, nil, nil end
	if pt then pt:Destroy() pt = nil end
end

local function blk(q, s)
	local l = q.cf:PointToObjectSpace(s)
	local o = q.o
	local tmin, tmax = 0, 1
	local d, t1, t2

	d = l.X - o.X
	if abs(d) < 1e-8 then
		if abs(o.X) > q.hx then return false end
	else
		t1 = (-q.hx - o.X) / d t2 = (q.hx - o.X) / d
		if t1 > t2 then t1, t2 = t2, t1 end
		if t1 > tmin then tmin = t1 end
		if t2 < tmax then tmax = t2 end
		if tmin > tmax then return false end
	end

	d = l.Y - o.Y
	if abs(d) < 1e-8 then
		if abs(o.Y) > q.hy then return false end
	else
		t1 = (-q.hy - o.Y) / d t2 = (q.hy - o.Y) / d
		if t1 > t2 then t1, t2 = t2, t1 end
		if t1 > tmin then tmin = t1 end
		if t2 < tmax then tmax = t2 end
		if tmin > tmax then return false end
	end

	d = l.Z - o.Z
	if abs(d) < 1e-8 then
		if abs(o.Z) > q.hz then return false end
	else
		t1 = (-q.hz - o.Z) / d t2 = (q.hz - o.Z) / d
		if t1 > t2 then t1, t2 = t2, t1 end
		if t1 > tmin then tmin = t1 end
		if t2 < tmax then tmax = t2 end
		if tmin > tmax then return false end
	end

	return tmin < 0.999
end

local function start()
	cam = ws.CurrentCamera

	pt = Instance.new("Part")
	pt.Name = "ReflectionSurface"
	pt.Anchored = true
	pt.CanCollide = false
	pt.CanTouch = false
	pt.CanQuery = false
	pt.CastShadow = false
	pt.Transparency = 1
	pt.Size = Vector3.new(1, 1, thick)
	pt.Parent = cam

	gui = Instance.new("SurfaceGui")
	gui.Name = "ReflectionGui"
	gui.Adornee = pt
	gui.Face = Enum.NormalId.Back
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.ClipsDescendants = true
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = cam.ViewportSize
	local ok = pcall(function() gui.Parent = cg end)
	if not ok then gui.Parent = lp:WaitForChild("PlayerGui") end

	vpf = Instance.new("ViewportFrame")
	vpf.AnchorPoint = Vector2.new(0.5, 0.5)
	vpf.Position = UDim2.fromScale(0.5, 0.5)
	vpf.Size = UDim2.fromScale(1, 1)
	vpf.BackgroundTransparency = 1
	vpf.BorderSizePixel = 0
	vpf.Ambient = Color3.new(0.7, 0.7, 0.7)
	vpf.LightColor = Color3.new(1, 1, 1)
	vpf.LightDirection = Vector3.new(0, 1, 0)
	vpf.Parent = gui

	vcam = Instance.new("Camera")
	vcam.Name = "ReflectionCam"
	vcam.CFrame = cam.CFrame
	vcam.FieldOfView = cam.FieldOfView
	vcam.Parent = vpf
	vpf.CurrentCamera = vcam

	local grd = Instance.new("UIGradient")
	grd.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.6, 0.4),
		NumberSequenceKeypoint.new(1, 0.8)})
	grd.Rotation = 90
	grd.Parent = vpf

	local lVs, lFov, lIT, vis = nil, nil, nil, true
	local mir, bl, pc = {}, {}, {}

	rs:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, function(dt)
		fr = fr + 1
		local now = os.clock()
		cam = ws.CurrentCamera
		if pt.Parent ~= cam then pt.Parent = cam end

		local vs = cam.ViewportSize
		local cCF = cam.CFrame
		local cPos = cCF.Position
		local fov = cam.FieldOfView

		if vs ~= lVs or fov ~= lFov then
			lVs, lFov = vs, fov
			local fRad = math.rad(fov)
			local h = 2 * dist * math.tan(fRad / 2) * ov
			local w = h * (vs.X / vs.Y)
			pt.Size = Vector3.new(w, h, thick)
			gui.CanvasSize = vs
			vcam.FieldOfView = min(120, math.deg(2 * math.atan(math.tan(fRad / 2) * ov)))
		end
		pt.CFrame = cCF * pOff
		vcam.CFrame = cCF

		local lk = cCF.LookVector
		local fd = math.clamp((-lk.Y - fs) / (fe - fs), 0, 1)
		local it = bt + (1 - bt) * fd
		if it ~= lIT then vpf.ImageTransparency = it lIT = it end

		local hd = it >= 0.995
		if hd == vis then vis = not hd vpf.Visible = vis end
		if hd then return end

		if fDirty then rbFlt() end

		local al = fadeSpeed > 0 and (1 - math.exp(-dt * fadeSpeed)) or 1
		local nm, nb = 0, 0

		for plr, r in pairs(refs) do
			local c, hrp = r.char, r.hrp
			r.blk = false
			if not plr.Parent or plr.Character ~= c or not c.Parent or not hrp.Parent then
				rmRef(plr)
			else
				if r.dirty and now >= r.dirtyAt then
					r.dirty = false
					bld(r)
				elseif now >= r.slow then
					r.slow = now + 0.5
					sTick(r)
				end

				local cln = r.clone
				if cln then
					local hp = hrp.Position
					local d = (hp - cPos).Magnitude
					local gd = false
					if d <= maxPlr then
						local cp = r.castPos
						local mv = cp and (hp - cp).Magnitude or math.huge
						local ag = now - r.castT
						if mv > flrMov or (ag >= flrRec and mv > 0.2) or ag > 1 then
							local rr = ws:Raycast(hp, DOWN, rp)
							r.castPos = hp
							r.castT = now
							r.fy = rr and rr.Position.Y or nil
						end
						gd = r.fy ~= nil
					end

					if gd then
						if cln.Parent ~= vpf then cln.Parent = vpf end
						local fy = r.fy
						local mc = Vector3.new(hp.X, 2 * fy - hp.Y, hp.Z)
						r.mc = mc
						r.c = hp
						if (mc - cPos):Dot(lk) >= -r.mrad then
							local cBlk = r.isLocal or d <= fadeRange
							local stp = cBlk and 1 or (d < lodFar and 2 or 3)
							local upd = (stp == 1) or (r.lfy == nil) or ((fr + r.slot) % stp == 0)
							r.step = stp
							r.upd = upd
							r.doOcc = fadeCheck and (((stp > 1) and upd) or ((fr + r.slot) % occStep == 0))

							if upd then
								local prs = r.pairs
								local fyC = (fy ~= r.lfy)
								for i = 1, #prs do
									local p = prs[i]
									local a = p[1]
									if a.Parent then
										local acf = a.CFrame
										if fyC or acf ~= p.lc then
											p.lc = acf
											local m = mcf(acf, fy)
											p.mcf = m
											p[2].CFrame = m
										end
										if not p.root then
											local bs = a.Transparency
											p.base = bs
											p.vis = true
											if cBlk and max(bs, a.LocalTransparencyModifier) < 0.9 then
												p.cf = acf
												p.wp = acf.Position
												p.o = acf:PointToObjectSpace(cPos)
												p.rOn = true
											else
												p.rOn = false
											end
										end
									else
										p.vis = false
										p.rOn = false
									end
								end
								r.lfy = fy
								if cBlk then
									r.blk = true
									nb = nb + 1
									bl[nb] = r
								end
							end
							nm = nm + 1
							mir[nm] = r
						end
					else
						if cln.Parent then cln.Parent = nil end
					end
				end
			end
		end

		for j = 1, nm do
			local r = mir[j]
			local prs = r.pairs
			local np = #prs

			if r.doOcc then
				local cnds = r.cands
				local nc = 0
				local v = r.mc - cPos
				local vv = v:Dot(v)
				local mr = r.mrad
				for k = 1, nb do
					local o = bl[k]
					local w = o.c - cPos
					local t = vv > 1e-6 and w:Dot(v) / vv or 0
					if t < 0 then t = 0 elseif t > 1 then t = 1 end
					local dd = v * t - w
					local lm = o.mrad + mr
					if dd:Dot(dd) < lm * lm then
						nc = nc + 1
						cnds[nc] = o
					end
				end

				for i = 1, np do
					local p = prs[i]
					if not p.root and p.vis then
						local tg = 0
						if nc > 0 then
							local bcf = p.mcf
							local v2 = bcf.Position - cPos
							local vv2 = v2:Dot(v2)
							local pr = p.qr
							local own = p.own
							local npc = 0
							for k = 1, nc do
								local o = cnds[k]
								if not (own and ownIgn and o.isLocal) then
									local oprs = o.pairs
									for m = 1, #oprs do
										local q = oprs[m]
										if q.rOn then
											local w = q.wp - cPos
											local t = vv2 > 1e-6 and w:Dot(v2) / vv2 or 0
											if t < 0 then t = 0 elseif t > 1 then t = 1 end
											local dd = v2 * t - w
											local lm = q.qr + pr
											if dd:Dot(dd) < lm * lm then
												npc = npc + 1
												pc[npc] = q
											end
										end
									end
								end
							end

							if npc > 0 then
								local dd = own and ownDead or fadeDead
								local mxF = own and ownAmt or fadeAmt
								local spn = max(fadeFull - dd, 0.01)
								local nMn = math.floor(dd * NS + 1e-6) + 1
								local bsz = p.sz
								local hts = 0
								for si = 1, NS do
									local s = bcf:PointToWorldSpace(OFFS[si] * bsz)
									for m = 1, npc do
										if blk(pc[m], s) then
											hts = hts + 1
											break
										end
									end
									if hts >= nMax then break end
									if hts + (NS - si) < nMn then break end
								end
								local t = (hts / NS - dd) / spn
								if t < 0 then t = 0 elseif t > 1 then t = 1 end
								tg = t * t * (3 - 2 * t) * mxF
							end
						end
						p.tg = tg
					end
				end
			end

			if r.upd then
				local alS = al
				if r.step > 1 then alS = 1 - (1 - al) ^ r.step end
				for i = 1, np do
					local p = prs[i]
					if not p.root then
						local tr
						if p.vis then
							local f, tgt = p.f, p.tg
							if f ~= tgt then
								f = f + (tgt - f) * alS
								if f - tgt < 0.003 and tgt - f < 0.003 then f = tgt end
								p.f = f
							end
							local bs = p.base
							tr = bs + (1 - bs) * f
						else
							tr = 1
						end
						if tr ~= p.wt then
							p[2].Transparency = tr
							p.wt = tr
						end
					end
				end
			end
		end
	end)

	for _, p in ipairs(pls:GetPlayers()) do trk(p) end
end

pls.PlayerAdded:Connect(function(p) if vpf then trk(p) end end)
pls.PlayerRemoving:Connect(function(p) rmRef(p) tracked[p] = nil end)

start()
