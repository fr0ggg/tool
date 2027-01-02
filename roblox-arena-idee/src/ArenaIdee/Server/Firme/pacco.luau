-- PACCO (stella S, throw): il pacco lanciato come fa il corriere parte come sempre. In piu' davanti a te
-- atterra uno scatolone di cartone col nastro marrone, che si guarda attorno e decide di fare prima: "SI
-- SMONTA!". Si appiattisce come un cartone da buttare e scivola per terra come uno slittino, "SKRRRR!",
-- dritto sotto il nemico (il cerchio e' l'avviso) facendogli lo sgambetto. Poi, proprio sotto di lui, si
-- rimonta di scatto in uno scatolone: "TA-DAA!", e lo sbalza in alto. Per finire le alette si aprono e ne
-- esce svolazzando l'etichetta della spedizione: "CONSEGNATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(185, 140, 90)
	local TAPE = Color3.fromRGB(150, 100, 55)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local SZ = 4

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CARD
		local cT = item.colors[2] or TAPE
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 70))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local A = U + d * 4
		local L = 3.6
		local body = S.part({ size = Vector3.new(SZ, SZ, SZ), color = cC, mat = "Cardboard", life = L })
		local tape = S.part({ size = Vector3.new(1, 0.1, SZ + 0.05), color = cT, life = L })
		local label = S.part({ size = Vector3.new(1.6, 1.1, 0.1), color = WHITE, life = L })
		local flaps = {}
		for i = 1, 2 do
			flaps[i] = S.part({ size = Vector3.new(SZ, 0.15, SZ / 2), color = cC, mat = "Cardboard", transp = 1, life = L })
		end
		-- pos = punto a terra, flat = 0 scatola / 1 cartone steso, open = alette aperte (0..1), drop = arrivo dall'alto
		local st = { pos = A, flat = 0, open = 0, drop = 1, labelOn = true, look = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = st.flat
			local h = SZ * (1 - f) + 0.3 * f
			local wd = SZ + 2.5 * f
			local F = S.face(st.pos + UP * (st.drop * 8), d) * CFrame.Angles(0, math.sin(t * 5) * 0.25 * st.look, 0)
			body.Size = Vector3.new(wd, h, wd)
			body.CFrame = F * CFrame.new(0, h / 2, 0)
			tape.Size = Vector3.new(1, 0.1, wd + 0.05)
			tape.CFrame = F * CFrame.new(0, h + 0.05, 0)
			if st.labelOn then
				label.CFrame = F * CFrame.new(0, h * 0.55, -wd / 2 - 0.06)
				label.Transparency = (f > 0.5) and 1 or 0
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				flaps[i].Transparency = (st.open > 0.01) and 0 or 1
				flaps[i].CFrame = F * CFrame.new(0, h, s * SZ / 2) * CFrame.Angles(s * st.open * 2.2, 0, 0) * CFrame.new(0, 0, -s * SZ / 4)
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.drop = 1 - a * a
		end, function()
			S.show("label", A + UP * 5, { tx = "TUNF!", c = cC, size = 0.8 })
			st.look = 1
		end)
		S.seq({
			{ 0.35, function()
				S.say(body, "SI SMONTA!", cT, 0.6)
			end },
			{ 0.45, function()
				st.look = 0
				S.warn(P, 4, 0.8, c)
				S.anim(0.2, function(a)
					st.flat = S.ease.out(a)
				end)
			end },
			{ 0.65, function()
				S.show("label", A + UP * 3, { tx = "SKRRRR!", c = cT, size = 0.9 })
				local p0 = st.pos
				S.anim(0.55, function(a)
					st.pos = p0:Lerp(P, S.ease.inOut(a))
				end)
			end },
			{ 1.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 4, { tx = "SGAMBETTO!", c = cC, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 1.75, function()
				S.anim(0.15, function(a)
					st.flat = 1 - S.ease.back(a)
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TA-DAA!", c = c, size = 1.3 })
				S.fx("poof", { c = cC, pos = P + UP, r = 4 })
				S.hit(u, P, 4.5, 9 * k, { knock = 12, up = 30, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				S.anim(0.25, function(a)
					st.open = S.ease.out(a)
				end)
			end },
			{ 2.4, function()
				st.labelOn = false
				label.Transparency = 0
				local p0 = P + UP * (SZ + 0.5)
				S.anim(0.8, function(a)
					label.CFrame = CFrame.new(p0 + UP * 6 * a + Vector3.new(math.sin(a * 12), 0, math.cos(a * 9)) * 0.8) * CFrame.Angles(a * 6, a * 4, 0)
				end)
				S.say(p0 + UP * 3, "CONSEGNATO!", WHITE, 0.8)
			end },
			{ 3.1, function()
				S.fade(body, 0.3)
				S.fade(tape, 0.3)
				S.fade(label, 0.3)
				S.fade(flaps[1], 0.3)
				S.fade(flaps[2], 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "pacco")
		end,
	}
end
