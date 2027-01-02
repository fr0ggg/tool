-- TEMPO DA LUPI (stella P, summon): dal temporale escono i tre lupetti bagnati che saltano addosso, come
-- sempre. Ma a loro la pioggia piace da matti! Ogni tanto il capobranco ulula "POZZANGHERA!": sotto il
-- nemico la pioggia riempie una pozza che si allarga (l'avviso), ai lupetti spuntano gli STIVALETTI gialli
-- e contano insieme, "UNO!", "DUE!", "TRE!": a ogni saltello nella loro pozzetta schizza la pozzanghera
-- grande, "SPLISH! SPLASH!", e al tre "SPLOOOSH!": una corona d'acqua lancia il nemico in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOOT = Color3.fromRGB(255, 205, 40)
	local WATER = Color3.fromRGB(90, 150, 230)
	local WORDS = { "UNO!", "DUE!", "TRE!" }
	local SPLASH = { "SPLISH!", "SPLASH!", "SPLOOOSH!" }

	local function puddle(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.lupiT or 0) then
			return false
		end
		rec.lupiT = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[3] or BOOT
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(t))
		local pack = {}
		for i = 1, #(rec.units or {}) do
			local w = rec.units[i]
			if w and w.alive and w.model and #pack < 3 then
				pack[#pack + 1] = w
			end
		end
		if #pack == 0 then
			pack[1] = me
		end
		local L = 3
		-- stivaletti: 4 per lupo, seguono le zampe; hop[i] = saltello del lupo i
		local boots, hop = {}, {}
		for i = 1, #pack do
			boots[i] = {}
			hop[i] = 0
			S.hold(pack[i], 2.6)
			for j = 1, 4 do
				boots[i][j] = S.part({ size = Vector3.new(0.6, 0.8, 0.9), color = cB, life = L })
			end
		end
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = c, transp = 0.35, life = L })
		local st = { r = 1 }
		S.loop(function(dt, tt)
			if not pool.Parent then
				return false
			end
			pool.Size = Vector3.new(0.12, st.r * 2, st.r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, #pack do
				local w = pack[i]
				if w.alive then
					local f = w.facing or Vector3.new(0, 0, -1)
					local p = w.pos or G.pos(w)
					local cf = CFrame.lookAt(p, p + Vector3.new(f.X, 0, f.Z + 0.0001))
					local r = w.radius or 1.2
					for j = 1, 4 do
						local x = (j % 2 == 0) and 0.45 * r or -0.45 * r
						local z = (j <= 2) and -0.7 * r or 0.7 * r
						boots[i][j].CFrame = cf * CFrame.new(x, 0.4 + hop[i], z)
					end
				end
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "POZZANGHERA!", c, 0.8)
		S.anim(0.8, function(a)
			st.r = 1 + 3.5 * S.ease.out(a)
		end)
		S.show("glyphs", P + UP * 6, { tx = "'", c = c, mode = "rain", n = 8 })
		S.warn(P, 4.5, 0.9, c)
		for n = 1, 3 do
			local at = 0.95 + (n - 1) * 0.42
			G.after(at, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local w = pack[(n - 1) % #pack + 1]
				if w.alive and w.model then
					S.say(w.model, WORDS[n], cB, 0.4)
				end
				for i = 1, #pack do
					S.anim(0.3, function(a)
						hop[i] = math.sin(a * math.pi) * 1.4
					end)
				end
				if n == 2 then
					S.warn(P, 4.5, 0.6, c)
				end
			end, "lupi conta")
			G.after(at + 0.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local last = n == 3
				S.show("label", P + UP * (4 + n), { tx = SPLASH[n], c = c, size = last and 1.4 or 0.9 })
				for i = 1, #pack do
					if pack[i].alive then
						S.show("smoke", G.pos(pack[i]), { c = c, n = 3 })
					end
				end
				if last then
					S.fx("geyser", { c = c, pos = P, r = 4.5 })
					S.show("ring", P + UP * 0.5, { c = c, r = 6 })
					S.hit(me, P, 4.5, 7 * k, { knock = 8, up = 30, slow = 1.5, fx = item.fx, bag = rec })
					S.fade(pool, 0.4)
				else
					S.show("props", P + UP, { mode = "ball", c = c, c2 = Color3.fromRGB(220, 240, 255), n = 6, size = 0.35 })
					S.hit(me, P, 4.5, 3 * k, { knock = 4, up = 8, fx = item.fx, bag = rec })
				end
			end, "lupi splash")
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 28,
				pause = 2.4,
				fn = function(me, t)
					return puddle(me, t, rec)
				end,
			}
		end,
	}
end
