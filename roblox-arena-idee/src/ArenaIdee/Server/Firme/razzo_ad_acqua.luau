-- RAZZO AD ACQUA (stella O, shoot): i razzi a bottiglia che annaffiano restano. Al primo colpo e poi ogni
-- quattro accanto a te si pianta la rampa con un razzo-bottiglia e un FILO-GUIDA di elastico teso fino
-- al nemico (il filo acceso e il cerchio sono l'avviso). "PUMP! PUMP! PUMP!", si gonfia di pressione, poi
-- "FSSSH!": corre lungo il filo spruzzando e "SPLASH!" sul nemico. Ma il filo e' di elastico: il razzo
-- torna indietro, "BOING!", e riparte per una seconda annaffiata. Alla fine resta li', vuoto: "GLU GLU...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 180, 255)
	local CLEAR = Color3.fromRGB(190, 230, 255)
	local RED = Color3.fromRGB(230, 60, 50)

	local function zipline(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or CLEAR
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u)) + side * 2.5 + UP * 1.5
		local B = P + UP * 2.2
		local L = 3
		local stand = S.part({ size = Vector3.new(1.4, 1.5, 1.4), color = Color3.fromRGB(70, 70, 80), mat = "Metal", life = L, cf = S.face(A - UP * 0.75, d) })
		local line = S.part({ size = Vector3.new(0.12, 0.12, (B - A).Magnitude), color = c, neon = true, life = L, cf = CFrame.lookAt((A + B) / 2, B) })
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1, 1), color = cB, transp = 0.3, life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = RED, life = L })
		local fin = S.part({ size = Vector3.new(1.8, 0.1, 0.7), color = RED, life = L })
		-- a = posizione lungo il filo (0 = rampa, 1 = nemico), wob = tremolio della pompa
		local st = { a = 0, wob = 0 }
		S.loop(function(dt, t)
			if not bottle.Parent then
				return false
			end
			local p = A:Lerp(B, st.a) + UP * 0.6
			local f = CFrame.lookAt(p, p + (B - A).Unit) * CFrame.Angles(0, 0, math.sin(t * 40) * 0.1 * st.wob)
			bottle.CFrame = f * CFrame.Angles(0, math.pi / 2, 0)
			nose.CFrame = f * CFrame.new(0, 0, -1.2)
			fin.CFrame = f * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.show("meter", A + UP * 3, { tx = "PRESSIONE", c = c, dur = 0.8 })
		S.warn(P, 3.2, 0.95, c)
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.25, function()
				if bottle.Parent then
					st.wob = i * 0.4
					S.show("label", A + UP * (2.5 + i * 0.4), { tx = "PUMP!", c = cB, size = 0.7 })
				end
			end, "razzo pompa")
		end
		local function splash(dmg, up, label)
			if not (u.alive and w.item == item) then
				return
			end
			S.fx("geyser", { c = c, pos = P, r = 3 })
			S.show("props", P + UP * 2, { mode = "ball", c = WATER, c2 = CLEAR, n = 10, size = 0.3 })
			S.show("label", P + UP * 6, { tx = label, c = c, size = 1.2 })
			S.hit(u, P, 3.2, dmg * k, { knock = 12, up = up, slow = 1, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.8, function()
				if not bottle.Parent then
					return
				end
				st.wob = 0
				S.show("label", A + UP * 4, { tx = "FSSSH!", c = c, size = 1 })
				S.fx("line", { c = WATER, from = A, to = B, w = 0.5 })
				S.anim(0.25, function(a)
					st.a = a * a
				end)
			end },
			{ 1.05, function()
				splash(6, 0, "SPLASH!")
				S.anim(0.4, function(a)
					st.a = 1 - 0.55 * math.sin(a * math.pi / 2)
				end)
				S.say(line, "BOING!", cB, 0.4)
			end },
			{ 1.5, function()
				if u.alive then
					S.warn(P, 3.4, 0.65, c)
				end
			end },
			{ 1.75, function()
				S.anim(0.4, function(a)
					st.a = 0.45 + 0.55 * a * a
				end)
			end },
			{ 2.15, function()
				splash(7, 6, "SPLASH 2!")
			end },
			{ 2.4, function()
				S.say(bottle, "GLU GLU...", cB, 0.4)
				for _, p in ipairs({ stand, line, bottle, nose, fin }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			zipline(ps, item, w)
		end,
	}
end
