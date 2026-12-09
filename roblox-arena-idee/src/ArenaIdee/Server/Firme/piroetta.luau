-- PIROETTA (stella R, melee): la giravolta normale che solleva chi ti sta attorno resta. Al primo colpo e poi
-- ogni tre, una punta di pattino luccicante ti parte dal piede, arriva dal nemico con un salto e gli disegna
-- attorno un grande OTTO di ghiaccio, un anello per lato (chi pesta la riga mentre si disegna scivola). Lui
-- resta proprio sull'incrocio (il cerchio e' l'avviso): quando l'otto si chiude il ghiaccio brilla e lo
-- spara via di lato tutto confuso, come un pattinatore che sbaglia la curva: "FIGURA OTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local ICE = Color3.fromRGB(180, 230, 255)
	local N = 14

	local function eight(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.piT = G.now() + 2.6
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cI = item.colors[2] or ICE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = 4.5
		local function curve(t)
			return P + side * (A * math.sin(t)) + d * (A * math.sin(t) * math.cos(t))
		end
		local L = 2.6
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.9, 1.6), color = cI, neon = true, life = L })
		local st = { pos = S.ground(G.pos(u)), dir = d, spin = 0 }
		S.loop(function(dt, t)
			if not (tip.Parent and u.alive) then
				return false
			end
			tip.CFrame = CFrame.lookAt(st.pos + UP * 0.5, st.pos + UP * 0.5 + st.dir) * CFrame.Angles(0, st.spin, 0)
			return true
		end, L)
		S.say(u.model, "SUL GHIACCIO!", cP, 0.6)
		local from = st.pos
		local start = curve(math.pi / 2)
		S.anim(0.4, function(a)
			st.pos = from:Lerp(start, a) + UP * (3 * 4 * a * (1 - a))
			st.spin = a * math.pi * 4
		end)
		local seen = {}
		G.after(0.45, function()
			if not u.alive then
				return
			end
			st.spin = 0
			local last = start
			local dropped = 0
			S.anim(0.9, function(a)
				local th = math.pi / 2 + a * math.pi * 2
				local q = curve(th)
				local dd = q - last
				if dd.Magnitude > 0.01 then
					st.dir = dd.Unit
				end
				st.pos = q
				local want = math.floor(a * N)
				if want > dropped and u.alive then
					dropped = want
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.8, 1.8), color = cI, mat = "Ice", transp = 0.2, life = 1.8 - a * 0.9, cf = CFrame.new(q + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
					S.sweep(u, last, q, 1.2, 2 * k, { knock = 4, slow = 0.8, fx = item.fx, bag = bag }, seen)
				end
				last = q
			end)
		end, "piroetta otto")
		local T
		G.after(0.85, function()
			if not u.alive then
				return
			end
			T = e.alive and S.ground(G.pos(e)) or P
			S.warn(T, 3.2, 0.7, c)
			S.say(T + UP * 6, "OTTO...", cI, 0.5)
		end, "piroetta mira")
		G.after(1.6, function()
			if not (T and u.alive) then
				return
			end
			S.show("label", T + UP * 6, { tx = "FIGURA OTTO!", c = c, size = 1.3 })
			S.show("sparkle", T + UP, { c = cI, n = 10 })
			S.show("ring", T, { c = cI, r = 5 })
			local _, list = S.hit(u, T, 3.2, 8 * k, { knock = 6, up = 6, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				local o = list[i].u
				if o and o.alive then
					G.knock(o, side * 45 + UP * 6)
					S.status(o, "confuse", 1.4)
				end
			end
			S.say(tip, "CHE ELEGANZA!", cP, 0.7)
			S.fade(tip, 0.6)
		end, "piroetta finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.piT or 0) then
				return
			end
			eight(ps, item, w)
		end,
	}
end
