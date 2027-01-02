-- CERA D'API (stella S, trap): il pavimento incerato dove si scivola a gambe all'aria resta. In piu' sotto il
-- nemico spunta un FAVO DI CERA: sette mattonelle esagonali dorate, una dopo l'altra, lucide come uno
-- specchio. "LUCIDATO A SPECCHIO!": le sei mattonelle intorno si inclinano come una ciotola e lui scivola
-- dritto al centro, "WHEEE!". La mattonella di mezzo trema (il cerchio e' l'avviso)... e "POP!" schizza su
-- come una colonnina esagonale che lo spara in aria. Poi il favo torna piatto e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAX = Color3.fromRGB(250, 225, 120)
	local GOLD = Color3.fromRGB(225, 170, 40)
	local R = 1.9
	local SQ3 = math.sqrt(3)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WAX
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local L = 3.6
		local D = R * SQ3
		-- tile 1 = centro, 2..7 = anello; ogni tile = 3 rettangoli ruotati di 60 gradi
		local tiles = {}
		for i = 1, 7 do
			local t = { parts = {}, s = 0, tilt = 0, h = 0.4 }
			if i == 1 then
				t.c = P
			else
				local an = math.pi / 6 + (i - 2) * math.pi / 3
				t.dir = Vector3.new(math.cos(an), 0, math.sin(an))
				t.c = P + t.dir * D
				t.edge = P + t.dir * (D + R * 0.82)
				t.axis = t.dir:Cross(UP)
			end
			for j = 1, 3 do
				t.parts[j] = S.part({ size = Vector3.new(0.1, 0.1, 0.1), color = (i == 1) and cG or cW, mat = "SmoothPlastic", transp = 1, life = L })
			end
			tiles[i] = t
		end
		S.loop(function(dt, t)
			if not tiles[1].parts[1].Parent then
				return false
			end
			for i = 1, 7 do
				local q = tiles[i]
				local base
				if i == 1 then
					local tr = q.tr or 0
					base = CFrame.new(q.c + UP * (q.h / 2) + Vector3.new(math.sin(t * 50) * tr, 0, 0))
				else
					base = CFrame.new(q.edge) * CFrame.fromAxisAngle(q.axis, q.tilt) * CFrame.new(q.c - q.edge + UP * (q.h / 2))
				end
				local w = R * 0.95 * q.s
				for j = 1, 3 do
					local p = q.parts[j]
					p.Transparency = (q.s > 0.05) and 0.05 or 1
					p.Size = Vector3.new(math.max(0.1, w), q.h, math.max(0.1, w * SQ3))
					p.CFrame = base * CFrame.Angles(0, (j - 1) * math.pi / 3, 0)
				end
			end
			return S.alive(rec)
		end, L)
		S.warn(P, 5.5, 0.9, c)
		S.say(P + UP * 6, "FAVO DI CERA!", cG, 0.6)
		for i = 1, 7 do
			G.after(0.05 + (i - 1) * 0.06, function()
				local q = tiles[i]
				S.anim(0.2, function(a)
					q.s = S.ease.back(a)
				end)
			end, "cera tile")
		end
		S.seq({
			{ 0.6, function()
				S.show("sparkle", P + UP * 1, { c = cW, n = 8 })
				S.say(P + UP * 6, "LUCIDATO A SPECCHIO!", cW, 0.6)
			end },
			{ 0.95, function()
				for i = 2, 7 do
					local q = tiles[i]
					S.anim(0.3, function(a)
						q.tilt = 0.45 * S.ease.out(a)
					end)
				end
				if u.alive then
					S.show("label", P + UP * 5, { tx = "WHEEE!", c = cG, size = 1 })
					S.hit(u, P, 5.5, 3 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = rec })
				end
			end },
			{ 1.3, function()
				tiles[1].tr = 0.12
				S.warn(P, 2.8, 0.65, c)
				S.say(P + UP * 5, "...", cG, 0.5)
			end },
			{ 1.95, function()
				local q = tiles[1]
				q.tr = 0
				S.anim(0.12, function(a)
					q.h = 0.4 + 5 * a
				end)
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "POP!", c = cG, size = 1.3 })
				S.fx("pop", { c = cW, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3, 8 * k, { knock = 6, up = 26, fx = item.fx, bag = rec })
			end },
			{ 2.45, function()
				local q = tiles[1]
				S.anim(0.35, function(a)
					q.h = 5.4 - 5 * a
				end)
				for i = 2, 7 do
					local t = tiles[i]
					S.anim(0.35, function(a)
						t.tilt = 0.45 * (1 - a)
					end)
				end
			end },
			{ 3.0, function()
				for i = 1, 7 do
					local q = tiles[i]
					S.anim(0.35, function(a)
						q.s = 1 - a
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "cera_d_api")
		end,
	}
end
