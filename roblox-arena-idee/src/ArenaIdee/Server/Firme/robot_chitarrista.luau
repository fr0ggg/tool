-- ROBOT CHITARRISTA (stella R, melee): l'assolo a 360 gradi resta. Al primo colpo e poi ogni quarto il
-- robot tira fuori le SEI CORDE dalla chitarra e le tende come un trampolino sotto i piedi del nemico, da
-- un pirolo all'altro (il cerchio e' l'avviso). Poi le pizzica: "PLIN!" e il nemico fa un saltello,
-- "PLAN!" e salta piu' in alto, finche' sull'"ACCORDONE!" tutte le corde vibrano insieme e lo sparano
-- in aria tra le note musicali. Il robot si inchina e le corde tornano a posto con un "ZIIING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(255, 60, 70)
	local NOTE = Color3.fromRGB(255, 230, 120)
	local STR = {
		Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 240, 90),
		Color3.fromRGB(110, 230, 120), Color3.fromRGB(90, 170, 255), Color3.fromRGB(200, 120, 255),
	}

	local function strings(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.anT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, NOTE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P - side * 5
		local B = P + side * 5
		local L = 3
		local pegs = {}
		for i = 1, 2 do
			pegs[i] = S.part({ size = Vector3.new(0.8, 2.6, 2.6), color = cR, mat = "Metal", cf = S.face((i == 1) and A or B, side) * CFrame.new(0, 1.3, 0), life = L })
		end
		local lines = {}
		for i = 1, 6 do
			lines[i] = S.part({ size = Vector3.new(0.15, 0.15, 0.5), color = STR[i], neon = true, life = L })
		end
		local st = { len = 0, amp = 0, t = 0 }
		S.loop(function(dt)
			if not lines[1].Parent then
				return false
			end
			st.t = st.t + dt
			st.amp = math.max(0, st.amp - dt * 1.5)
			for i = 1, 6 do
				local off = (i - 3.5) * 0.35
				local a = A + UP * 1.3 + d * off
				local b = a + side * (10 * st.len)
				local wob = math.sin(st.t * 60 + i) * st.amp
				local mid = (a + b) / 2 + UP * wob
				lines[i].Size = Vector3.new(0.15, 0.15, math.max(0.5, (b - a).Magnitude))
				lines[i].CFrame = CFrame.lookAt(mid, mid + side)
			end
			return true
		end, L)
		S.say(u.model or pegs[1], "TENDO LE CORDE!", cR, 0.7)
		S.warn(P, 3.2, 0.75, c)
		S.anim(0.35, function(a)
			st.len = S.ease.out(a)
		end)
		local function pluck(t0, tx, dmg, up, big)
			G.after(t0, function()
				if not (u.alive and w.item == item and lines[1].Parent) then
					return
				end
				st.amp = big and 1.4 or 0.7
				S.show("label", P + UP * (4 + up / 10), { tx = tx, c = c, size = big and 1.3 or 0.85 })
				S.show("glyphs", P + UP, { tx = "♪♫", c = c, c2 = cR, n = big and 14 or 5, r = big and 5 or 2.5, dur = 0.8, mode = "burst" })
				S.hit(u, P, big and 4 or 3.2, dmg * k, { knock = big and 10 or 0, up = up, fx = item.fx, bag = bag })
			end, "chitarrista corda")
		end
		pluck(0.75, "PLIN!", 2, 14)
		pluck(1.15, "PLAN!", 3, 20)
		S.seq({
			{ 1.4, function()
				if u.alive and w.item == item then
					S.warn(P, 4, 0.65, cR)
					S.say(pegs[2], "ACCORDONE IN ARRIVO...", cR, 0.6)
				end
			end },
		})
		pluck(2.05, "ACCORDONE!", 7, 34, true)
		S.seq({
			{ 2.5, function()
				S.anim(0.3, function(a)
					st.len = 1 - a
				end)
				S.say(pegs[1], "ZIIING!", c, 0.5)
				S.fade(pegs[1], 0.4)
				S.fade(pegs[2], 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			strings(ps, item, w)
		end,
	}
end
