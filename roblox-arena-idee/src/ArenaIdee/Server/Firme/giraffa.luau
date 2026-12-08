-- GIRAFFA (stella B): entra allungando il collo come un periscopio, si guarda attorno ("...?") e lo
-- ritira. In battaglia:
--  - COLLO-FRUSTA: abbassa la testa in avanti e il collo si allunga a dismisura, pezzo dopo pezzo
--    (attorno a lei si accende un grande cerchio). Poi gira su se stessa e il collo spazza tutto il
--    cerchio come una frusta ("FIUUU!"), prima di tornare corto con un "BOING".
--  - CALCIO: si gira, dietro di lei compare il cerchio, scalcia con le zampe posteriori e chiude con il
--    suo verso buffo ("HMMMMM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(230, 170, 70)
	local SPOT = Color3.fromRGB(130, 80, 40)
	local SEG = 7

	-- collo finto fatto di pezzi + testa con i cornetti; len = lunghezza, yaw = direzione, tilt = alzata
	local function makeNeck(item, life)
		local n = { parts = {}, len = 0, yaw = 0, tilt = 0 }
		local c1 = item.colors[1] or OCHRE
		local c2 = item.colors[2] or SPOT
		for i = 1, SEG do
			n.parts[i] = S.part({ size = Vector3.new(0.9, 0.9, 1), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = life })
		end
		n.head = S.part({ size = Vector3.new(1.1, 1, 1.8), color = c1, mat = "Fabric", life = life })
		n.hornL = S.part({ size = Vector3.new(0.2, 0.7, 0.2), color = c2, life = life })
		n.hornR = S.part({ size = Vector3.new(0.2, 0.7, 0.2), color = c2, life = life })
		function n:draw(base)
			local d = Vector3.new(math.cos(self.yaw), 0, math.sin(self.yaw))
			local dir = (d * math.cos(self.tilt) + UP * math.sin(self.tilt)).Unit
			local segLen = math.max(0.05, self.len / SEG)
			for i = 1, SEG do
				local p = base + dir * (segLen * (i - 0.5))
				local wig = Vector3.new(-d.Z, 0, d.X) * math.sin(G.now() * 12 + i) * 0.15 * i / SEG
				local pt = self.parts[i]
				if pt.Parent then
					pt.Size = Vector3.new(0.9 - i * 0.04, 0.9 - i * 0.04, segLen + 0.1)
					pt.CFrame = CFrame.lookAt(p + wig, p + wig + dir)
				end
			end
			local tip = base + dir * self.len
			local cf = CFrame.lookAt(tip, tip + d)
			if self.head.Parent then
				self.head.CFrame = cf * CFrame.new(0, 0.2, -0.6)
				self.hornL.CFrame = cf * CFrame.new(-0.3, 0.9, 0)
				self.hornR.CFrame = cf * CFrame.new(0.3, 0.9, 0)
			end
			return tip
		end
		function n:remove()
			for i = 1, SEG do
				S.remove(self.parts[i])
			end
			S.remove(self.head)
			S.remove(self.hornL)
			S.remove(self.hornR)
		end
		return n
	end

	local function neckBase(me)
		local h = math.clamp(me.height or 5, 3, 14)
		return G.pos(me) + UP * (h * 0.45) + me.facing * (h * 0.25)
	end

	local function whip(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local R = 12 * sz
		S.hold(me, 2.8)
		S.pose(model, "Head", CFrame.Angles(math.rad(-70), 0, 0), 0.3)
		S.say(model, "STREEETCH!", OCHRE, 0.9)
		local home = S.ground(me.pos)
		S.warn(home, R, 0.85, OCHRE)
		local neck = makeNeck(item, 3)
		local f = me.facing
		neck.yaw = math.atan2(f.Z, f.X)
		neck.tilt = 0.25
		local seen = {}
		local lastTip = nil
		local st = { phase = "grow" }
		S.loop(function(dt, tt)
			if not (me.alive and S.alive(rec) and model.Parent) or tt > 2.6 then
				neck:remove()
				return false
			end
			if tt < 0.85 then
				neck.len = R * S.ease.out(tt / 0.85)
				neck.tilt = 0.25 - 0.2 * (tt / 0.85)
			elseif tt < 1.65 then
				if st.phase == "grow" then
					st.phase = "whip"
					S.say(model, "FIUUUU!", OCHRE, 0.7)
				end
				neck.yaw = neck.yaw + dt * (math.pi * 2.6 / 0.8)
				neck.tilt = 0.05
			else
				if st.phase == "whip" then
					st.phase = "back"
					S.say(model, "BOING!", SPOT, 0.5)
				end
				local a = math.min(1, (tt - 1.65) / 0.4)
				neck.len = R * (1 - S.ease.back(a) * 0.98)
			end
			local base = neckBase(me)
			local tip = neck:draw(base)
			if st.phase == "whip" then
				-- tutto il collo colpisce, una volta a testa
				S.sweep(me, base, tip, 1.4, 8 * k, { knock = 55, fx = item.fx, bag = rec }, seen)
				if lastTip then
					S.sweep(me, lastTip, tip, 1.4, 8 * k, { knock = 55, fx = item.fx, bag = rec }, seen)
				end
				lastTip = tip
			end
			return true
		end, 2.7)
		S.seq({
			{ 2.1, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	local function kick(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local d = G.flatDir(G.pos(t), me.pos) -- si gira: il sedere verso il nemico
		S.hold(me, 1.8)
		me.facing = d
		local at = S.ground(me.pos - d * 3.5)
		S.warn(at, 4.5, 0.65, SPOT)
		S.say(model, "...?", Color3.new(1, 1, 1), 0.6)
		S.pose(model, "LegBL", CFrame.Angles(math.rad(30), 0, 0), 0.3)
		S.pose(model, "LegBR", CFrame.Angles(math.rad(30), 0, 0), 0.3)
		S.seq({
			{ 0.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "LegBL", CFrame.Angles(math.rad(-70), 0, 0), 0.08)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(-70), 0, 0), 0.08)
				S.fx("thud", { pos = at, r = 4 })
				local n = S.hit(me, at, 4.5, 7 * k, { knock = 70, up = 20, fx = item.fx, bag = rec })
				S.show("label", at + UP * 4, { tx = n > 0 and "STUMP!" or "MANCATO?", c = SPOT })
			end },
			{ 1.0, function()
				if model.Parent then
					S.pose(model, "LegBL", CFrame.new(), 0.3)
					S.pose(model, "LegBR", CFrame.new(), 0.3)
					S.say(model, "HMMMMMM!", OCHRE, 1)
					S.show("glyphs", model, { tx = "~", c = OCHRE, mode = "rise", n = 3 })
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					-- periscopio: il collo sale, si guarda attorno e torna giu'
					S.hold(me, 2.2)
					local neck = makeNeck(rec.item, 2.4)
					local f = me.facing
					local y0 = math.atan2(f.Z, f.X)
					neck.tilt = math.pi / 2 - 0.05
					S.say(me.model, "...?", Color3.new(1, 1, 1), 1.2)
					S.anim(2, function(a)
						if not me.alive then
							return
						end
						neck.len = 9 * math.sin(math.min(1, a * 1.2) * math.pi)
						neck.yaw = y0 + math.sin(a * 9) * 1.4
						neck:draw(neckBase(me))
					end, function()
						neck:remove()
						if me.model and me.model.Parent then
							S.say(me.model, "TUTTO A POSTO!", OCHRE, 1)
						end
					end)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 16,
				pause = 2,
				next = G.now() + 2.4,
				fn = function(me, t, dist)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return whip(me, t, rec)
					end
					return kick(me, t, rec)
				end,
			}
		end,
	}
end
