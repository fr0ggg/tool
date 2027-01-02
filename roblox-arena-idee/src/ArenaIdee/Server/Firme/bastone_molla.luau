-- BASTONE A MOLLA (stella M, move): il salto altissimo che atterra sui nemici resta. Ma in cima al salto il
-- bastone ti scappa di mano ("OPS, LA MOLLA!"), ricade da solo accanto al nemico e si pianta per terra.
-- Lassu' si mette a pompare da solo, "BOING... BOING...": a ogni pompata il terreno sotto il nemico
-- sobbalza (il cerchio e' l'avviso) e la barra si carica. Quando e' pieno, "TOOOING!": dal pavimento sotto
-- di lui schizza fuori una MOLLA gigante col tappo rosso che lo spara in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 45, 45)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GRIP = Color3.fromRGB(40, 40, 45)

	local function pogo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cR)
		local e = S.enemy(u, 55)
		local O = G.pos(u)
		local P = S.ground(e and G.pos(e) or (S.ground(O) + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = S.ground(P - d * 3.5 + Vector3.new(-d.Z, 0, d.X) * 2)
		local L = 3.4
		local pole = S.part({ size = Vector3.new(0.4, 4.4, 0.4), color = cR, life = L })
		local bar = S.part({ size = Vector3.new(2.4, 0.35, 0.35), color = GRIP, life = L })
		local peg = S.part({ size = Vector3.new(1.8, 0.25, 0.6), color = GRIP, life = L })
		local coils = {}
		for i = 1, 4 do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = cS, mat = "Metal", life = L })
		end
		local st = { pos = O + UP * 2, squash = 0, wob = 0 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local q = 1 - 0.6 * st.squash
			local base = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 20) * st.wob, 0, 0)
			for i = 1, 4 do
				coils[i].CFrame = base * CFrame.new(0, 0.35 + (i - 1) * 0.35 * q, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local top = 0.35 + 1.4 * q
			peg.CFrame = base * CFrame.new(0, top, 0)
			pole.CFrame = base * CFrame.new(0, top + 2.2, 0)
			bar.CFrame = base * CFrame.new(0, top + 4.3, 0)
			return true
		end, L)
		S.say(u.model, "OPS, LA MOLLA!", cR, 0.8)
		-- ricade accanto al nemico e si pianta
		S.anim(0.45, function(a)
			st.pos = (O + UP * 2):Lerp(B, a) + UP * (4 * 4 * a * (1 - a))
		end, function()
			S.fx("thud", { pos = B, r = 1.5 })
			S.show("meter", B + UP * 6, { tx = "MOLLA", c = cR, dur = 1.3 })
		end)
		S.warn(P, 3.6, 1.05, c)
		local function pump(at, n)
			G.after(at, function()
				S.anim(0.3, function(a)
					st.squash = math.sin(a * math.pi)
				end)
				G.after(0.15, function()
					if not u.alive then
						return
					end
					S.show("label", B + UP * 7, { tx = "BOING...", c = cS, size = 0.7 + n * 0.15 })
					S.fx("thud", { pos = P, r = 2 })
					S.hit(u, P, 3.6, 2 * k, { knock = 0, up = 5, fx = item.fx, bag = bag })
				end, "molla pompa")
			end, "molla pompa")
		end
		pump(0.45, 1)
		pump(0.9, 2)
		-- la molla gigante dal pavimento
		local ring = {}
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.warn(P, 4.2, 0.6, c)
			st.wob = 0.15
			S.say(pole, "CARICA!", cR, 0.5)
		end, "molla carica")
		G.after(1.75, function()
			st.wob = 0
			if not u.alive then
				return
			end
			for i = 1, 6 do
				ring[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.6, 3.6), color = cS, mat = "Metal", life = 1.6 })
			end
			local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 4, 4), color = cR, life = 1.6 })
			S.anim(1.4, function(a)
				local h = (a < 0.15) and (a / 0.15) or (1 - (a - 0.15) / 0.85) * (1 + 0.25 * math.sin(a * 40) * (1 - a))
				h = math.max(0, h) * 7
				for i = 1, 6 do
					ring[i].CFrame = CFrame.new(P + UP * (h * i / 6 - 0.2)) * CFrame.Angles(0, 0, math.pi / 2)
				end
				pad.CFrame = CFrame.new(P + UP * (h + 0.2)) * CFrame.Angles(0, 0, math.pi / 2)
			end, function()
				S.fade(pad, 0.2)
			end)
			S.show("label", P + UP * 9, { tx = "TOOOING!", c = cR, size = 1.5 })
			S.shake(P, 0.6)
			S.hit(u, P, 4.2, 8 * k, { knock = 6, up = 34, fx = item.fx, bag = bag })
			S.fade(pole, 0.5)
			S.fade(bar, 0.5)
			S.fade(peg, 0.5)
			for i = 1, 4 do
				S.fade(coils[i], 0.5)
			end
		end, "molla gigante")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- in cima al salto il bastone scappa
			G.after(0.4, function()
				pogo(ps, item)
			end, "bastone molla")
		end,
	}
end
