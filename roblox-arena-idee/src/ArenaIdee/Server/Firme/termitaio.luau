-- TERMITAIO (stella T, build): la torre di fango che sputa poltiglia resta. In piu' tre termiti muratrici col
-- caschetto giallo stendono una GALLERIA di fango coperta, mezzo tubo dopo mezzo tubo, dalla torre fino al
-- nemico: "LAVORI IN CORSO!" (la striscia e il cerchio sono l'avviso). Dentro la galleria si vede correre un
-- bel rigonfiamento: e' il TRAFFICO dell'ora di punta, "BIP BIP!". Arrivato in fondo, sotto il nemico si gonfia
-- una bolla di fango... "PLOP!": lo sbalza in aria tutto impiastricciato e lento. Le termiti escono dal tubo e
-- salutano felici: "GALLERIA INAUGURATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(150, 105, 60)
	local OCHRE = Color3.fromRGB(205, 150, 80)
	local BUG = Color3.fromRGB(95, 60, 35)
	local HAT = Color3.fromRGB(250, 205, 40)
	local N = 6

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[1] or MUD
		local cO = item.colors[2] or OCHRE
		local c = G.fxColor(item.fx, cO)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		-- se il nemico sta in piedi sopra qualcosa (anche sulla torre stessa), lavoriamo alla sua altezza
		if e and G.pos(e).Y - P.Y > 6 then
			P = G.pos(e) - UP * 3.5
		end
		local A = S.ground(spot)
		local d = G.flatDir(A, P)
		if (P - A).Magnitude < 4 or d.Magnitude < 0.1 then
			d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			A = P - d * 9
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local len = math.max(4, (P - A).Magnitude - 1.5)
		local seg = len / N
		local L = 3.9
		local function along(s)
			return S.ground(A + d * s)
		end
		-- termiti: corpo marrone + caschetto giallo; st.tip = dove lavorano, st.out = 1 quando salutano
		local bugs, hats = {}, {}
		for i = 1, 3 do
			bugs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = BUG, life = L })
			hats[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = HAT, life = L })
		end
		local st = { tip = 0, out = 0 }
		S.loop(function(dt, t)
			if not bugs[1].Parent then
				return false
			end
			for i = 1, 3 do
				local base = along(st.tip) + side * (i - 2) * 1.1
				if st.out > 0 then
					base = S.ground(P - d * 2.5) + side * (i - 2) * 1.6 - d * st.out * 1.5
				end
				local hop = math.abs(math.sin(t * 11 + i * 2)) * 0.9
				local p = base + UP * (1.6 + hop)
				bugs[i].CFrame = CFrame.new(p)
				hats[i].CFrame = CFrame.new(p + UP * 0.38)
			end
			return S.alive(rec)
		end, L)
		S.say(A + UP * 4, "LAVORI IN CORSO!", HAT, 0.8)
		for i = 1, N do
			G.after(0.1 + i * 0.12, function()
				if not S.alive(rec) then
					return
				end
				local s = (i - 0.5) * seg
				st.tip = i * seg
				local p = along(s)
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(seg + 0.3, 2.2, 2.2), color = (i % 2 == 0) and cO or cM, mat = "Slate", life = L - i * 0.12 })
				tube.CFrame = CFrame.lookAt(p + UP * 0.35, p + UP * 0.35 + d) * CFrame.Angles(0, math.pi / 2, 0)
				if i % 2 == 1 then
					S.show("label", p + UP * 3, { tx = "TOC!", c = cO, size = 0.6 })
				end
			end, "termitaio tubo")
		end
		S.seq({
			{ 0.85, function()
				local mid = (A + P) / 2
				S.part({ size = Vector3.new(2.6, 0.12, (P - A).Magnitude), cf = CFrame.lookAt(mid + UP * 0.08, P + UP * 0.08), color = c, neon = true, transp = 0.6, life = 1.4 })
				S.warn(P, 3.6, 1.45, c)
			end },
			{ 1.25, function()
				if not S.alive(rec) then
					return
				end
				local bump = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cM, mat = "Slate", life = 1 })
				S.say(along(len * 0.3) + UP * 4, "BIP BIP!", HAT, 0.6)
				S.anim(0.6, function(a)
					local p = along(len * a)
					bump.CFrame = CFrame.new(p + UP * (0.5 + math.abs(math.sin(a * 18)) * 0.3))
				end, function()
					S.fade(bump, 0.1)
				end)
			end },
			{ 1.85, function()
				if not S.alive(rec) then
					return
				end
				local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cO, mat = "Slate", life = 1 })
				S.anim(0.45, function(a)
					local s = 1 + 4.5 * a
					bub.Size = Vector3.new(s, s, s)
					bub.CFrame = CFrame.new(P + UP * (s * 0.2))
				end, function()
					S.fade(bub, 0.1)
				end)
			end },
			{ 2.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOP!", c = cO, size = 1.4 })
				S.show("props", P + UP * 2, { c = cM, c2 = cO, mode = "ball", n = 10, r = 4 })
				S.fx("poof", { c = cM, pos = P, r = 4 })
				S.hit(u, P, 3.6, 11 * k, { knock = 8, up = 26, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				st.out = 1
				S.say(S.ground(P - d * 3) + UP * 4, "GALLERIA INAUGURATA!", HAT, 0.9)
			end },
			{ 3.6, function()
				for i = 1, 3 do
					S.fade(bugs[i], 0.25)
					S.fade(hats[i], 0.25)
				end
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
					go(rec, spot, u)
				end
			end, "termitaio")
		end,
	}
end
