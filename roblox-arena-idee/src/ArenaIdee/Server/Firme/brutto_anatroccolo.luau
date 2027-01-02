-- BRUTTO ANATROCCOLO (stella G, evocazione): arriva piccolo, grigio e goffo ("QUA?"). La prima volta che
-- vede un nemico gli si apre davanti una pozza d'acqua: si specchia e nel riflesso c'e' un cigno bianco!
-- Le piume grigie volano via, cresce e diventa un cigno candido: "CIGNO!". Da li' in poi, ogni tanto,
-- spiega le ali e davanti a lui si accendono tre cerchi in fila: "FRUUSH!", un ventaglio di piume di luce
-- che spinge via chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(130, 130, 125)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local WATER = Color3.fromRGB(90, 170, 230)

	local function scaleOf(model)
		local ok, s = pcall(function()
			return model:GetScale()
		end)
		return (ok and type(s) == "number") and s or 1
	end

	local function fan(me, t, rec, delay)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 160))
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		G.after(delay, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-70)), 0.3)
			S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(70)), 0.3)
			for i = 1, 3 do
				S.warn(S.ground(me.pos + d * (5 * i)), 2.5 + i, 0.6, c)
			end
		end, "anatroccolo ali")
		G.after(delay + 0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.pose(model, "WingL", CFrame.new(), 0.2)
			S.pose(model, "WingR", CFrame.new(), 0.2)
			S.show("label", me.pos + UP * 6, { tx = "FRUUSH!", c = c })
			for i = -2, 2 do
				local dd = (CFrame.Angles(0, math.rad(i * 12), 0) * d)
				local f = S.part({ size = Vector3.new(0.3, 0.1, 1.4), color = c, neon = true, life = 0.6 })
				S.fly(f, me.pos + UP * 2, me.pos + dd * 17 + UP, 0.4, 1)
			end
			S.cone(me, me.pos, d, 17, 50, 8 * k, { knock = 45, up = 8, fx = item.fx, bag = rec })
		end, "anatroccolo piume")
	end

	local function bloom(me, t, rec)
		local model = me.model
		local s0 = scaleOf(model)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		me.swan = true
		S.say(model, "QUA?", GREY, 0.7)
		local at = S.ground(me.pos + d * 3)
		local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4, 4), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = WATER, mat = "Glass", transp = 0.3, life = 2.4 })
		S.fx("geyser", { c = WATER, pos = at, r = 2 })
		-- il riflesso: un cigno bianco capovolto sotto la superficie
		G.after(0.4, function()
			if not (me.alive and pond.Parent) then
				return
			end
			local ok, ghost = pcall(S.prop, "bird", "swan", { WHITE, WHITE, Color3.fromRGB(255, 160, 40) }, 2.5)
			if ok and ghost then
				for _, p in ipairs(ghost:GetDescendants()) do
					if p:IsA("BasePart") then
						p.Transparency = 0.55
						p.Anchored = true
						p.CanCollide = false
					end
				end
				S.place(ghost, S.face(at - UP * 1.2, -d) * CFrame.Angles(0, 0, math.pi))
				S.remove(ghost, 1.2)
			end
			S.show("sparkle", at, { c = WHITE, n = 8 })
			S.say(at + UP * 2, "...!", WHITE, 0.6)
		end, "anatroccolo riflesso")
		-- le piume grigie volano via e cresce
		G.after(1, function()
			if not (me.alive and model.Parent) then
				return
			end
			for i = 1, 5 do
				local f = S.part({ size = Vector3.new(0.4, 0.1, 0.9), color = GREY, life = 1 })
				local a = i / 5 * math.pi * 2
				S.fly(f, me.pos + UP * 2, S.ground(me.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 5), 0.8, 3, nil, 2)
			end
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") and p:GetAttribute("OrigColor") then
					p.Color = p:GetAttribute("OrigColor")
				end
			end
			S.grow(model, s0, s0 * 1.6, 0.5)
			S.flash(me.pos + UP * 2, WHITE, 6)
			S.show("label", me.pos + UP * 7, { tx = "CIGNO!", c = WHITE, size = 1.4 })
			S.fade(pond, 0.6)
		end, "anatroccolo cigno")
		fan(me, t, rec, 1.4)
	end

	return {
		onUnit = function(u, rec)
			-- all'inizio: piccolo e grigio
			local model = u.model
			if model then
				for _, p in ipairs(model:GetDescendants()) do
					if p:IsA("BasePart") and p.Transparency < 1 then
						p:SetAttribute("OrigColor", p.Color)
						p.Color = p.Color:Lerp(GREY, 0.75)
					end
				end
				pcall(function()
					model:ScaleTo(scaleOf(model) * 0.65)
				end)
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 2.2,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
						return false
					end
					S.hold(me, me.swan and 1 or 2.2)
					if me.swan then
						S.say(me.model, "SSSH!", WHITE, 0.5)
						fan(me, t, rec, 0)
					else
						bloom(me, t, rec)
					end
					return true
				end,
			}
		end,
	}
end
