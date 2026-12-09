-- DONDOLO A MOLLA (stella M, mount): il cavallino del parco carica e saltella come sempre. Ogni tanto si
-- pianta e sotto la pancia spunta la sua grossa MOLLA a spirale: si schiaccia "NNNGH..." sempre piu' giu',
-- mentre sotto il nemico si accende il cerchio. Poi "SDOOING!": schizza in cielo e ricade a molla sul
-- nemico, rimbalza ancora due volte sempre piu' basso ("DOING!", "ding!") e resta li' a tremolare "OING-OING".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(195, 200, 210)
	local N = 6

	local function sproing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(250, 210, 60)
		local cB = item.colors[2] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, cA)
		S.hold(me, 3.6)
		local start = S.ground(me.pos)
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(start, tp)
		me.facing = d
		local L = 3.7
		local coils = {}
		for i = 1, N do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.4, 2.4), color = (i % 2 == 0) and cB or STEEL, mat = "Metal", life = L })
		end
		-- len = altezza della molla sotto gli zoccoli; foot = dove poggia la molla; air = quota del salto
		local st = { len = 0.2, foot = start, air = 0 }
		S.loop(function(dt, tt)
			if not (coils[1].Parent and model.Parent and me.alive) then
				for i = 1, N do
					S.remove(coils[i])
				end
				return false
			end
			local base = st.foot + UP * st.air
			me.pos = base + UP * st.len
			for i = 1, N do
				local y = (i - 0.5) / N * st.len
				local tilt = (i % 2 == 0) and 0.18 or -0.18
				coils[i].CFrame = CFrame.new(base + UP * y) * CFrame.Angles(tilt, 0, math.pi / 2)
			end
			return tt < L - 0.05
		end, L)
		S.anim(0.25, function(a)
			st.len = 0.2 + 2.4 * S.ease.back(a)
		end)
		S.say(model, "NNNGH...", cA, 0.8)
		S.warn(tp, 5, 0.95, c)
		S.anim(0.65, function(a)
			st.len = 2.6 - 1.9 * a
		end)
		for _, j in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
			local front = (j == "LegFL") or (j == "LegFR")
			S.pose(model, j, CFrame.Angles(math.rad(front and -30 or 30), 0, 0), 0.5)
		end
		-- tre salti: partenza, durata, altezza, avanzamento, raggio, danno, testo
		local hops = {
			{ 0.95, 0.5, 13, 0, 5, 8, "SDOOING!" },
			{ 1.55, 0.45, 6, 5, 4, 4, "DOING!" },
			{ 2.15, 0.4, 3, 4, 3.5, 3, "ding!" },
		}
		local from = start
		local land = tp
		for i = 1, 3 do
			local hp = hops[i]
			local to = land + d * hp[4]
			local a0 = from
			if i > 1 then
				S.seq({ { hp[1] - 0.55, function()
					if S.alive(rec) then
						S.warn(to, hp[5], 0.55, c)
					end
				end } })
			end
			S.seq({ { hp[1], function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.len = 2.4
				for _, j in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
					S.pose(model, j, CFrame.Angles(0, 0, 0), 0.15)
				end
				S.anim(hp[2], function(a)
					st.foot = a0:Lerp(to, a)
					st.air = hp[3] * math.sin(a * math.pi)
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					st.air = 0
					st.len = 1
					S.anim(0.12, function(a)
						st.len = 1 + 1.4 * a
					end)
					S.show("label", to + UP * (5 - i), { tx = hp[7], c = cB, size = 1.5 - i * 0.3 })
					S.fx("thud", { pos = to, r = hp[5] })
					S.shake(to, 1.2 - i * 0.3)
					S.hit(me, to, hp[5], hp[6] * k, { knock = 10, up = (i == 1) and 14 or 6, fx = item.fx, bag = rec })
				end)
			end } })
			from = to
			land = to
		end
		S.seq({
			{ 2.75, function()
				if coils[1].Parent then
					S.say(model, "OING-OING-OING", STEEL, 0.8)
					S.anim(0.6, function(a)
						st.len = 2.4 + math.sin(a * 30) * 0.6 * (1 - a)
					end)
				end
			end },
			{ 3.4, function()
				S.anim(0.2, function(a)
					st.len = 2.4 * (1 - a)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 26,
				pause = 3.6,
				next = G.now() + 0.3,
				fn = function(me, t)
					return sproing(me, t, rec)
				end,
			}
		end,
	}
end
