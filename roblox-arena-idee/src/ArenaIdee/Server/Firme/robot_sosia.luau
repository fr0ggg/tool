-- ROBOT SOSIA (stella R, summon): le due copie di latta che confondono i nemici restano. Ogni tanto pero' una fa
-- la COPIONA: un raggio verde scansiona il nemico, "SCANSIONE...", e il robot si colora tutto come lui:
-- "COPIATO!". Gli corre accanto e ripete ogni cosa: il nemico fa "?", lui fa "?"; il nemico "EH?!", lui "EH?!".
-- Sotto di loro si accende il cerchio, il robot prende la rincorsa all'indietro... e "TESTATA GEMELLA!": fronte
-- contro fronte, stelline per tutti e due. Copia perfino il dolore: "AHI! ANCH'IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SCAN = Color3.fromRGB(90, 255, 140)
	local STAR = Color3.fromRGB(255, 230, 80)

	local function sample(t, fallback)
		local m = t and t.model
		if not m then
			return fallback
		end
		local p = m:FindFirstChild("UpperTorso", true) or m:FindFirstChild("Torso", true)
		if p and p:IsA("BasePart") then
			return p.Color
		end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.5 and d.Name ~= "HumanoidRootPart" then
				return d.Color
			end
		end
		return fallback
	end

	local function copy(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SCAN)
		S.hold(me, 3.3)
		local h = S.height(model)
		local beam = S.part({ size = Vector3.new(0.25, 0.25, 1), color = SCAN, neon = true, transp = 0.3, life = 0.8 })
		S.loop(function(dt, tt)
			if not (beam.Parent and model.Parent and t.alive) then
				return false
			end
			local eye = me.pos + UP * (h * 0.85)
			local tgt = G.pos(t) + UP * (math.sin(tt * 12) * 2)
			beam.Size = Vector3.new(0.25, 0.25, math.max((tgt - eye).Magnitude, 0.5))
			beam.CFrame = CFrame.lookAt(eye:Lerp(tgt, 0.5), tgt)
			return tt < 0.7
		end, 0.8)
		S.say(model, "SCANSIONE...", SCAN, 0.6)
		local col = sample(t, item.colors[1] or Color3.fromRGB(200, 200, 200))
		local saved = {}
		local P = S.ground(G.pos(t))
		local spot = P
		S.seq({
			{ 0.7, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				for _, d in ipairs(model:GetDescendants()) do
					if d:IsA("BasePart") and d.Transparency < 1 then
						saved[#saved + 1] = { d, d.Color }
						d.Color = col
					end
				end
				S.show("label", me.pos + UP * (h + 3), { tx = "COPIATO!", c = SCAN, size = 1.1 })
				S.show("sparkle", model, { c = col, n = 8 })
				P = S.ground(G.pos(t))
				local side = Vector3.new(-G.flatDir(me.pos, P).Z, 0, G.flatDir(me.pos, P).X)
				spot = S.ground(P + side * 3.2)
				local from = me.pos
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(spot, S.ease.out(a)))
					end
				end)
			end },
			{ 1.1, function()
				if t.alive then
					S.say(t.model, "?", Color3.new(1, 1, 1), 0.4)
				end
				S.warn(P, 3.5, 1.1, c)
			end },
			{ 1.35, function()
				if model.Parent then
					S.say(model, "?", col, 0.4)
				end
			end },
			{ 1.6, function()
				if t.alive then
					S.say(t.model, "EH?!", Color3.new(1, 1, 1), 0.4)
				end
			end },
			{ 1.85, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, "EH?!", col, 0.4)
				me.facing = G.flatDir(me.pos, P)
				local from = me.pos
				local back = S.ground(from - me.facing * 2)
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(back, a))
					end
				end)
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.anim(0.12, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a * 0.7))
					end
				end)
				S.show("label", P + UP * 7, { tx = "TESTATA GEMELLA!", c = col, size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "★✦★", c = STAR, n = 6, mode = "orbit", dur = 1 })
				S.hit(me, P, 3.5, 9 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
				S.show("glyphs", model, { tx = "★✦", c = STAR, n = 4, mode = "orbit", dur = 1 })
			end },
			{ 2.55, function()
				if me.alive and model.Parent then
					S.say(model, "AHI! ANCH'IO!", col, 0.7)
				end
			end },
			{ 3.2, function()
				for i = 1, #saved do
					local p = saved[i][1]
					if p.Parent then
						p.Color = saved[i][2]
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 30, pause = 3.3, next = G.now() + 0.4, fn = function(me, t)
				return copy(me, t, rec)
			end }
		end,
	}
end
