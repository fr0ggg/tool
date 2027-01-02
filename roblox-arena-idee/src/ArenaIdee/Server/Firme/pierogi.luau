-- PIEROGI (stella T, summon): i tre ravioli a mezzaluna che caricano a testa bassa restano. Ogni tanto il
-- primo grida "TUTTI IN PENTOLA!": tre pierogi saltano a tuffo sotto i piedi del nemico, dove si allarga un
-- cerchio d'acqua che fa le bollicine (l'avviso). E si sa: i pierogi sono pronti quando vengono A GALLA!
-- Uno alla volta risalgono di scatto proprio sotto di lui, "PLOP!" "PLOP!", e l'ultimo, il piu' grosso,
-- lo spara in aria: "PRONTI!". Poi tornano tutti e tre a riva saltellando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(245, 230, 185)
	local GOLD = Color3.fromRGB(220, 170, 70)
	local WATER = Color3.fromRGB(150, 210, 240)

	local function float(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cD = item.colors[1] or DOUGH
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(t))
		local M = me.pos
		local L = 3.4
		S.hold(me, 3)
		S.say(me.model, "TUTTI IN PENTOLA!", cG, 0.8)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = WATER, mat = "Glass", transp = 0.35, life = L })
		local dums, rims = {}, {}
		for i = 1, 3 do
			local s = (i == 3) and 1.5 or 1
			dums[i] = S.part({ shape = "Ball", size = Vector3.new(3.2 * s, 1.5 * s, 2 * s), color = cD, life = L })
			rims[i] = S.part({ size = Vector3.new(3.4 * s, 0.35 * s, 0.45 * s), color = cG, life = L })
		end
		-- y: altezza di ogni raviolo rispetto all'acqua (sotto = nascosto); ph: fase del tuffo (0 da te, 1 nell'acqua)
		local st = { r = 0.1, y = { -3, -3, -3 }, ph = { 0, 0, 0 }, sp = { 0, 0, 0 } }
		S.loop(function(dt, tt)
			if not pool.Parent or st.done then
				return false
			end
			local D = 9 * st.r
			pool.Size = Vector3.new(0.2, D, D)
			pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local a = st.ph[i]
				local off = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.4 * (i < 3 and 1 or 0)
				local at
				if a < 1 then
					at = M:Lerp(P + off, a) + UP * (1.5 + 7 * a * (1 - a))
				else
					at = P + off + UP * st.y[i]
				end
				local cf = CFrame.new(at) * CFrame.Angles(0, i * 1.3 + st.sp[i], 0)
				dums[i].CFrame = cf
				rims[i].CFrame = cf * CFrame.new(0, dums[i].Size.Y * 0.4, 0)
				local hide = (a >= 1 and st.y[i] < -0.5) and 1 or 0
				dums[i].Transparency = hide
				rims[i].Transparency = hide
			end
			return S.alive(rec)
		end, L)
		for i = 1, 3 do
			G.after(0.1 + i * 0.12, function()
				S.anim(0.4, function(a)
					st.ph[i] = a
				end, function()
					st.ph[i] = 1
					st.y[i] = -3
				end)
			end, "pierogi tuffo")
		end
		S.anim(0.4, function(a)
			st.r = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, 4.5, 1.2, c)
		S.show("bubble", P + UP * 1, { c = WATER, n = 6, r = 3 })
		local function pop(i, tx, dmg, up)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.anim(0.25, function(a)
				st.y[i] = -3 + 5 * S.ease.back(a)
				st.sp[i] = a * 6
			end)
			S.show("label", P + UP * (5 + i * 0.5), { tx = tx, c = cG, size = 0.9 + i * 0.15 })
			S.show("ring", P + UP * 0.3, { c = WATER, r = 4, dur = 0.4 })
			S.hit(me, P, 4.5, dmg * k, { knock = 4, up = up, fx = item.fx, bag = rec })
		end
		S.seq({
			{ 0.6, function()
				S.show("label", P + UP * 4, { tx = "BLUB... BLUB...", c = WATER, size = 0.7 })
			end },
			{ 1.2, function()
				pop(1, "PLOP!", 3, 8)
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 1.8, function()
				pop(2, "PLOP!", 3, 8)
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.4, function()
				pop(3, "A GALLA! PRONTI!", 7, 20)
			end },
			{ 2.8, function()
				st.done = true
				for i = 1, 3 do
					S.fly(dums[i], dums[i].Position, M + UP * 1, 0.4, 3)
					S.fade(dums[i], 0.45)
					S.fade(rims[i], 0.3)
				end
				S.fade(pool, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- il bagno in pentola lo organizza solo il primo pierogo (gli altri caricano come sempre)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 28,
				pause = 3,
				fn = function(me, t)
					return float(me, t, rec)
				end,
			}
		end,
	}
end
