-- POMPIERE (stella B): dal cielo cala un palo d'ottone e il pompiere ci scivola giu' ("SCENDO!"),
-- poi il palo risale. In battaglia alterna:
--  - MANICHETTA: srotola la manichetta che striscia per terra ondeggiando come un serpente e alza la
--    lancia come una testa ("SSSS!"). Una riga azzurra e un cerchio segnano il getto, poi l'acqua parte
--    fortissima: spinge via chi c'e' e spegne il fuoco addosso ai tuoi.
--  - SCALA: accanto al nemico si alza una scala che traballa ("ATTENTI!"); i cerchi segnano dove cadra'
--    e poi si abbatte di piatto: "TONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 35)
	local BRASS = Color3.fromRGB(230, 180, 70)
	local WATER = Color3.fromRGB(100, 190, 255)
	local ALU = Color3.fromRGB(200, 200, 210)
	local SEGS = 8

	local function hand(me)
		local h = math.clamp(me.height or 5, 3, 10)
		return G.pos(me) + me.facing * 1.2 + UP * (h * 0.1)
	end

	local function hose(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 2.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(80), 0, 0), 0.2)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(70), 0, 0), 0.2)
		S.say(model, "APRITE L'ACQUA!", RED, 0.9)
		local segs = {}
		for i = 1, SEGS do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.5, 0.5), color = item.colors[1] or RED, mat = "Fabric", life = 3 })
		end
		local nozzle = S.part({ size = Vector3.new(0.5, 0.5, 1.4), color = BRASS, mat = "Metal", life = 3 })
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 8
		local st = { out = 0, rear = 0, wild = 1 }
		S.loop(function(dt, tt)
			if not (me.alive and nozzle.Parent) or tt > 2.8 then
				for i = 1, SEGS do
					S.remove(segs[i])
				end
				S.remove(nozzle)
				return false
			end
			local base = hand(me)
			local g = S.ground(base).Y + 0.3
			local pts = {}
			for i = 0, SEGS do
				local f = i / SEGS
				local along = L * st.out * f
				local wave = math.sin(tt * 9 - f * 6) * 1.2 * f * st.wild
				local y = g + (base.Y - g) * (1 - f) * (1 - f) + st.rear * f * f * f * 2.5
				local p = base + d * along + side * wave
				pts[i] = Vector3.new(p.X, y, p.Z)
			end
			for i = 1, SEGS do
				local a, b = pts[i - 1], pts[i]
				local m = (a + b) / 2
				local len = math.max(0.1, (b - a).Magnitude)
				if segs[i].Parent then
					segs[i].Size = Vector3.new(len + 0.1, 0.5, 0.5)
					segs[i].CFrame = CFrame.lookAt(m, b) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			local tip = pts[SEGS]
			local look = (tip - pts[SEGS - 1])
			if look.Magnitude < 0.01 then
				look = d
			end
			local aim = (d + UP * 0.05 * st.rear).Unit
			nozzle.CFrame = CFrame.lookAt(tip, tip + (look.Unit:Lerp(aim, st.rear)))
			st.tip = tip
			return true
		end, 2.9)
		S.anim(0.6, function(a)
			st.out = S.ease.out(a)
		end, function()
			S.anim(0.25, function(a)
				st.rear = a
			end)
			if st.tip then
				S.say(st.tip + UP * 2, "SSSS!", c, 0.6)
			end
		end)
		-- riga e cerchio d'avviso, poi il getto
		local from0 = hand(me) + d * L
		S.fx("line", { from = from0 + UP, to = from0 + d * 18 + UP, c = c, w = 0.15 })
		S.warn(S.ground(from0 + d * 9), 3, 0.9, c)
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = st.tip or from0
				local to = from + d * 18
				st.wild = 2.2
				S.fx("line", { from = from, to = to, c = c, w = 1, big = true })
				S.fx("geyser", { pos = S.ground(to), r = 3, c = c })
				local n = S.line(me, from, to, 2, 7 * k, { knock = 65, fx = item.fx, bag = rec })
				S.show("label", from + d * 8 + UP * 3, { tx = (n > 0) and "SPLAAASH!" or "SPLASH!", c = c })
				-- spegne il fuoco addosso ai tuoi
				for _, a in ipairs(G.allies(me.team, me.pos, 14)) do
					if G.has(a.u, "burn") then
						G.clearStatus(a.u, "burn")
						S.fx("poof", { pos = G.pos(a.u), r = 2, c = WATER })
					end
				end
			end },
			{ 1.5, function()
				st.wild = 1
				S.anim(0.6, function(a)
					st.rear = 1 - a
					st.out = 1 - a * 0.95
				end)
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					S.pose(model, "ArmL", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	local function ladder(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local L = 14
		S.hold(me, 1.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.2)
		S.say(model, "ATTENTI ALLA SCALA!", RED, 1)
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, tp)
		local base = S.ground(tp - d * 4)
		local side = Vector3.new(-d.Z, 0, d.X)
		local parts = {}
		parts[1] = S.part({ size = Vector3.new(0.3, L, 0.3), color = ALU, mat = "Metal", life = 3.5 })
		parts[2] = S.part({ size = Vector3.new(0.3, L, 0.3), color = ALU, mat = "Metal", life = 3.5 })
		for i = 1, 6 do
			parts[2 + i] = S.part({ size = Vector3.new(1.8, 0.2, 0.2), color = RED, mat = "Metal", life = 3.5 })
		end
		local st = { ang = 0, rise = 0 }
		local function draw()
			-- cardine alla base, cade in avanti verso il nemico
			local hinge = CFrame.lookAt(base, base + d) * CFrame.Angles(-st.ang, 0, 0)
			local up = L * st.rise
			if parts[1].Parent then
				parts[1].CFrame = hinge * CFrame.new(-0.9, up - L / 2, 0)
				parts[2].CFrame = hinge * CFrame.new(0.9, up - L / 2, 0)
				for i = 1, 6 do
					parts[2 + i].CFrame = hinge * CFrame.new(0, up - L + i * (L / 7), 0)
				end
			end
		end
		S.fx("uproot", { pos = base, r = 2 })
		S.anim(0.45, function(a)
			st.rise = S.ease.out(a)
			draw()
		end)
		-- traballa (avviso: i cerchi dove cadra')
		for i = 1, 3 do
			S.warn(S.ground(base + d * (L * i / 3.2)), 2.6, 0.95, RED)
		end
		S.anim(0.95, function(a)
			st.ang = math.sin(a * 20) * 0.08 * a
			draw()
		end, function()
			if not S.alive(rec) then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return
			end
			S.anim(0.3, function(a)
				st.ang = (math.pi / 2) * a * a
				draw()
			end, function()
				st.ang = math.pi / 2
				draw()
				if not S.alive(rec) then
					return
				end
				local a = S.ground(base + d * 1) + UP
				local b = S.ground(base + d * L) + UP
				S.fx("thud", { pos = (a + b) / 2, r = 4 })
				S.shake((a + b) / 2, 1)
				local n = S.line(me, a, b, 2.2, 9 * k, { knock = 20, stun = 0.5, fx = item.fx, bag = rec })
				S.show("label", (a + b) / 2 + UP * 4, { tx = (n > 0) and "TONK!" or "TUNF!", c = ALU })
				for i = 1, #parts do
					S.seq({ { 0.6, function()
						if parts[i].Parent then
							S.fade(parts[i], 0.5)
						end
					end } })
				end
			end)
		end)
		S.seq({
			{ 0.6, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local h = math.clamp(me.height or 5, 3, 10)
					local g = me.pos
					local pole = S.part({ shape = "Cylinder", size = Vector3.new(24, 0.5, 0.5), color = BRASS, mat = "Metal", life = 2.6 })
					S.hold(me, 1.5)
					local h0 = me.hover or 0
					local px = g + me.facing * 0.9
					S.anim(1.3, function(a)
						if not me.alive then
							return
						end
						local drop = math.min(1, a / 0.25)
						if pole.Parent then
							pole.CFrame = CFrame.new(px + UP * (12 + 30 * (1 - drop))) * CFrame.Angles(0, 0, math.pi / 2)
						end
						local s = math.max(0, (a - 0.25) / 0.75)
						me.hover = h0 + 18 * (1 - s)
					end, function()
						me.hover = h0
						if me.model then
							S.say(me.model, "SCENDO! TUTTO OK!", RED, 1.2)
						end
						S.fx("poof", { pos = g, r = 3 })
						S.anim(0.6, function(a)
							if pole.Parent then
								pole.CFrame = CFrame.new(px + UP * (12 + 30 * a)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end, function()
							S.remove(pole)
						end)
					end)
					S.say(me.model, "SCENDOOO!", RED, 0.8)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 5,
				range = 22,
				pause = 2,
				next = G.now() + 1.8,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return hose(me, t, rec)
					end
					return ladder(me, t, rec)
				end,
			}
		end,
	}
end
