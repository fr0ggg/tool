-- AUTOSPURGO (stella I, cavalcatura): la cisterna corre e lascia la sua scia puzzolente come sempre.
-- Ogni tanto si ferma, srotola il grosso TUBO che ondeggia come una proboscide e lo punta sul nemico
-- (cerchio verde = avviso): "SLUUURP!", lo aspira verso il camion. La cisterna si gonfia, "BLURP!", e
-- sputa un geyser verde e puzzolente che lo fa volare via: "CHE PUZZA!". Tutti si tappano il naso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(140, 200, 60)
	local HOSE = Color3.fromRGB(70, 70, 75)
	local N = 7

	local function slurp(me, t, rec)
		local model = me.model
		if me.slurping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		me.slurping = true
		S.hold(me, 2.9)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = math.clamp(Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude, 6, 26)
		P = O + d * D
		local Q = O + d * math.max(4, D * 0.5)
		local rQ = math.clamp(D * 0.45, 4, 7)
		me.facing = d
		local base = O + UP * (S.height(model) + 0.5)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = HOSE, mat = "Rubber", life = 3.1, cf = CFrame.new(base) })
		end
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.6, 1.6), color = item.colors[1] or Color3.fromRGB(240, 200, 40),
			mat = "Metal", life = 3.1, cf = CFrame.new(base) })
		local belly = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = item.colors[2] or Color3.fromRGB(140, 100, 60),
			life = 3.1, cf = CFrame.new(base - UP * 0.6) })
		local reach, wave = 0, 0
		local function hose(tt)
			local tip = base:Lerp(P + UP * 1.5, reach)
			local ctrl = (base + tip) / 2 + UP * (3 + 2 * reach)
			for i = 1, N do
				local a = i / N
				local s = 1 - a
				local p = base * (s * s) + ctrl * (2 * s * a) + tip * (a * a)
				p = p + side * (math.sin(tt * 9 + i * 0.9) * wave * a)
				if segs[i].Parent then
					segs[i].CFrame = CFrame.new(p)
				end
			end
			if nozzle.Parent then
				nozzle.CFrame = CFrame.lookAt(tip, tip - UP + d * 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return tip
		end
		S.say(model, "TUBO PRONTO!", Color3.fromRGB(255, 240, 160), 0.8)
		S.warn(P, 3.8, 1.1, c)
		S.show("ring", P + UP * 0.3, { c = c, r = 3.8, dur = 1 })
		-- il tubo si srotola ondeggiando come una proboscide
		S.anim(2.6, function(a, dt)
			if not S.alive(rec) then
				return
			end
			local tt = a * 2.6
			if tt < 1.1 then
				reach = S.ease.out(math.min(1, tt / 0.9))
				wave = 1.4
			elseif tt < 1.6 then
				reach = 1 - 0.5 * (tt - 1.1) / 0.5
				wave = 0.3
			else
				reach = math.max(0, 0.5 - (tt - 1.6))
				wave = 0.6
			end
			hose(tt)
		end)
		-- SLURP: aspira verso il camion
		G.after(1.15, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 5, { tx = "SLUUURP!", c = c, size = 1.1 })
			S.show("glyphs", P + UP * 2, { tx = "~ ~", c = c, n = 6, mode = "swirl", r = 2 })
			local _, list = S.hit(me, P, 3.8, 5 * k, { knock = 0, fx = item.fx, bag = rec })
			for i = 1, #list do
				local e = list[i].u
				if e.alive then
					G.knock(e, G.flatDir(G.pos(e), O) * 42 + UP * 8)
				end
			end
			S.warn(Q, rQ, 0.8, c)
		end, "autospurgo slurp")
		-- la cisterna si gonfia
		G.after(1.3, function()
			if not belly.Parent then
				return
			end
			S.say(model, "BLURP!", c, 0.6)
			S.anim(0.6, function(a)
				if belly.Parent then
					local s = 2 + 2.5 * a + math.sin(a * 30) * 0.3
					belly.Size = Vector3.new(s, s, s)
				end
			end)
		end, "autospurgo pancia")
		-- geyser puzzolente
		G.after(1.95, function()
			if not (me.alive and S.alive(rec)) then
				me.slurping = nil
				return
			end
			S.fx("geyser", { c = c, pos = Q, r = rQ * 0.7 })
			S.show("smoke", Q + UP, { c = c, n = 6 })
			S.show("label", Q + UP * 6, { tx = "CHE PUZZA!", c = c, size = 1.2 })
			S.show("glyphs", Q + UP * 3, { tx = "~", c = c, n = 8, mode = "rise", r = 3 })
			S.hit(me, Q, rQ, 8 * k, { knock = 35, up = 22, fx = item.fx, bag = rec })
			if belly.Parent then
				belly.Size = Vector3.new(2, 2, 2)
				S.fade(belly, 0.8)
			end
		end, "autospurgo geyser")
		G.after(2.75, function()
			for i = 1, N do
				if segs[i].Parent then
					S.fade(segs[i], 0.3)
				end
			end
			if nozzle.Parent then
				S.fade(nozzle, 0.3)
			end
			me.slurping = nil
		end, "autospurgo fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return slurp(me, t, rec)
				end,
			}
		end,
	}
end
