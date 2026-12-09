-- CRICCHETTO (stella N, melee): i tre colpetti tric-tric restano. Al primo colpo e poi ogni quarto accanto
-- a te si apre la valigetta delle BUSSOLE e ne parte una sul nemico: "TROPPO PICCOLA!" gli rimbalza in
-- testa; la seconda "TROPPO GRANDE!" gli cade attorno e scivola via; la terza "QUESTA!" (cerchio d'avviso)
-- gli si infila sopra come un bicchiere. Il cricchetto gigante ci si aggancia in cima, "TRIC! TRIC! TRIC!",
-- lo gira come un bullone e alla fine "TRAC!": lo svita e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local RED = Color3.fromRGB(205, 50, 45)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function socket(dia, h, c, life)
		return S.part({ shape = "Cylinder", size = Vector3.new(h, dia, dia), color = c, mat = "Metal", life = life })
	end

	local function sockets(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.bussoleT = G.now() + 3.7
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, RED)
		local me = G.pos(u)
		local d = G.flatDir(me, G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.7
		-- la valigetta che si apre
		local C = S.ground(me + side * 3) + UP * 0.6
		S.part({ size = Vector3.new(3, 1.2, 2), cf = S.face(C, d), color = RED, life = L })
		local lid = S.part({ size = Vector3.new(3, 0.25, 2), color = RED, life = L })
		S.anim(0.3, function(a)
			if lid.Parent then
				lid.CFrame = S.face(C, d) * CFrame.new(0, 0.6, 1) * CFrame.Angles(a * 1.9, 0, 0) * CFrame.new(0, 0.12, -1)
			end
		end)
		local P = S.ground(G.pos(e))
		S.say(u.model, "BUSSOLA... QUALE?", c, 0.6)
		S.warn(P, 3, 0.65, c)
		-- 1: troppo piccola
		local s1 = socket(1.2, 1.4, cS, L)
		S.fly(s1, C + UP, P + UP * 6, 0.65, 4, function()
			if not (u.alive and s1.Parent) then
				return
			end
			S.show("label", P + UP * 8, { tx = "TROPPO PICCOLA!", c = c, size = 0.9 })
			S.hit(u, P, 3, 3 * k, { knock = 5, fx = item.fx, bag = bag })
			S.fly(s1, s1.Position, S.ground(P - d * 4 + side * 3) + UP * 0.6, 0.5, 5, nil, 2)
			S.fade(s1, 0.6)
		end, 1)
		-- 2: troppo grande
		local s2 = socket(9, 1.6, cS, L)
		s2.CFrame = CFrame.new(C + UP * 30)
		G.after(0.5, function()
			if not (u.alive and s2.Parent) then
				return
			end
			S.anim(0.45, function(a)
				s2.CFrame = CFrame.new(P + UP * (0.8 + 12 * (1 - a * a))) * VERT
			end, function()
				S.show("label", P + UP * 6, { tx = "TROPPO GRANDE!", c = c, size = 0.9 })
				S.anim(0.5, function(a)
					s2.CFrame = CFrame.new(P + UP * 0.8 + side * (10 * a * a)) * VERT
				end, function()
					S.fade(s2, 0.3)
				end)
			end)
		end, "cricchetto grande")
		-- 3: questa! poi il cricchetto
		local st = { y = 14, ang = 0, P = P, on = false }
		local s3 = socket(4.6, 6, cS, L)
		local mark = S.part({ size = Vector3.new(0.3, 5, 1), color = cB, life = L })
		local head = socket(2.2, 1.2, cB, L)
		local bar = S.part({ size = Vector3.new(0.7, 0.5, 6), color = cB, mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(0.9, 0.9, 2.4), color = RED, life = L })
		S.loop(function()
			if not s3.Parent then
				return false
			end
			local base = CFrame.new(st.P + UP * (3 + st.y)) * CFrame.Angles(0, st.ang, 0)
			s3.CFrame = base * VERT
			mark.CFrame = base * CFrame.new(2.3, 0, 0)
			local top = base * CFrame.new(0, 3.6, 0)
			if not st.on then
				head.Transparency = 1
				bar.Transparency = 1
				grip.Transparency = 1
			end
			head.CFrame = top * VERT
			bar.CFrame = top * CFrame.new(0, 0.4, 3)
			grip.CFrame = top * CFrame.new(0, 0.4, 5.5)
			return true
		end, L)
		G.after(1, function()
			if not u.alive then
				return
			end
			if e.alive then
				st.P = S.ground(G.pos(e))
			end
			S.warn(st.P, 3.5, 0.75, c)
			S.anim(0.75, function(a)
				st.y = 14 * (1 - a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", st.P + UP * 8, { tx = "QUESTA!", c = c, size = 1.1 })
				S.shake(st.P, 1)
				S.hit(u, st.P, 3.5, 5 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				st.on = true
				head.Transparency = 0
				bar.Transparency = 0
				grip.Transparency = 0
			end)
		end, "cricchetto questa")
		for n = 1, 3 do
			G.after(1.95 + (n - 1) * 0.38, function()
				if not (u.alive and s3.Parent) then
					return
				end
				local a0 = st.ang
				S.anim(0.12, function(a)
					st.ang = a0 + a * 0.9
				end)
				S.say(st.P + UP * 9 + side * (n - 2) * 2, "TRIC!", cS, 0.3)
				S.hit(u, st.P, 3, 2 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = bag })
			end, "cricchetto tric")
		end
		G.after(3.05, function()
			if not (u.alive and s3.Parent) then
				return
			end
			S.show("label", st.P + UP * 9, { tx = "TRAC!", c = c, size = 1.3 })
			S.fx("pop", { c = cS, pos = st.P + UP * 2, r = 4 })
			S.hit(u, st.P, 3.5, 6 * k, { knock = 12, up = 30, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				st.y = 12 * a
				st.ang = st.ang + 0.4
			end)
			S.fade(s3, 0.5)
			S.fade(mark, 0.5)
			S.fade(head, 0.5)
			S.fade(bar, 0.5)
			S.fade(grip, 0.5)
		end, "cricchetto trac")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bussoleT or 0) then
				return
			end
			sockets(ps, item, w)
		end,
	}
end
