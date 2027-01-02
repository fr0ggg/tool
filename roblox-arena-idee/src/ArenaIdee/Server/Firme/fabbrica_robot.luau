-- FABBRICA DI ROBOT (stella S, summon): la squadra di robot tutti diversi esce dal nastro come sempre. In
-- piu' la fabbrica scambia il nemico per un pezzo da copiare: "NUOVO MODELLO IN PRODUZIONE!". Ai suoi lati
-- arrivano scivolando le due meta' di uno STAMPO d'acciaio (il cerchio e' l'avviso) e si chiudono su di lui:
-- "STAMP!", con uno sbuffo di vapore. Lo stampo si riapre e accanto al nemico c'e' la sua COPIA dorata e
-- luccicante: "CIAO, ORIGINALE!". Peccato che sia difettosa: gli da' una testata, "BONK!", e cade in bulloni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local BLUE = Color3.fromRGB(60, 160, 255)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function mold(rec)
		local u = S.owner(rec)
		if not (u and u.alive and u.root and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cN = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, GOLD)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local halves = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			halves[i] = {
				s = s,
				box = S.part({ size = Vector3.new(2.4, 6, 5), color = cS, mat = "DiamondPlate", life = L }),
				rim = S.part({ size = Vector3.new(0.3, 5, 3.6), color = cN, neon = true, life = L }),
				x = 9,
			}
		end
		local F = S.face(P, d)
		S.loop(function()
			if not halves[1].box.Parent then
				return false
			end
			for i = 1, 2 do
				local h = halves[i]
				h.box.CFrame = F * CFrame.new(h.s * (h.x + 1.2), 3, 0)
				h.rim.CFrame = F * CFrame.new(h.s * (h.x + 0.05), 3, 0)
			end
			return true
		end, L)
		S.show("holo", P + UP * 8, { tx = "NUOVO MODELLO IN PRODUZIONE!", c = cN, dur = 1.2 })
		S.warn(P, 3.5, 1, cN)
		S.anim(0.9, function(a)
			local x = 9 - 8.3 * S.ease.inOut(a)
			halves[1].x = x
			halves[2].x = x
		end)
		local copy = {}
		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "STAMP!", c = cS, size = 1.3 })
				S.show("smoke", P + UP * 6, { c = Color3.new(1, 1, 1), n = 8 })
				S.shake(P, 0.8)
				S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
			end },
			{ 1.45, function()
				S.anim(0.4, function(a)
					local x = 0.7 + 5 * S.ease.out(a)
					halves[1].x = x
					halves[2].x = x
				end)
				local Q = S.ground(P + sd * 2.6)
				local f = S.face(Q, -sd)
				copy[1] = S.part({ size = Vector3.new(1.8, 2.6, 1.2), color = c, mat = "Foil", cf = f * CFrame.new(0, 1.8, 0), life = L - 1.45 })
				copy[2] = S.part({ size = Vector3.new(1.4, 1.2, 1.2), color = c, mat = "Foil", cf = f * CFrame.new(0, 3.8, 0), life = L - 1.45 })
				copy[3] = S.part({ size = Vector3.new(1, 0.25, 0.1), color = cN, neon = true, cf = f * CFrame.new(0, 3.9, -0.62), life = L - 1.45 })
				copy[4] = S.part({ size = Vector3.new(1.4, 0.5, 0.8), color = c, mat = "Foil", cf = f * CFrame.new(0, 0.25, 0), life = L - 1.45 })
				S.show("sparkle", Q + UP * 3, { c = c, c2 = Color3.new(1, 1, 1), n = 12 })
				S.say(copy[2], "CIAO, ORIGINALE!", c, 0.7)
				S.warn(P, 3.2, 0.75, c)
			end },
			{ 2.2, function()
				if not (copy[2] and S.alive(rec) and u.alive) then
					return
				end
				local bases = {}
				for i = 1, 4 do
					bases[i] = copy[i].CFrame
				end
				S.anim(0.2, function(a)
					for i = 1, 4 do
						copy[i].CFrame = bases[i] - sd * 1.4 * math.sin(a * math.pi)
					end
				end)
				S.show("label", P + UP * 6, { tx = "BONK! DIFETTO DI FABBRICA!", c = c, size = 1.1 })
				S.hit(u, P, 3.2, 6 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				if not copy[1] then
					return
				end
				S.show("props", copy[1].Position, { c = c, c2 = cS, n = 12, mode = "cyl" })
				S.say(copy[1].Position + UP * 3, "...PEZZI DI RICAMBIO.", c, 0.7)
				for i = 1, 4 do
					S.fade(copy[i], 0.2)
				end
				for i = 1, 2 do
					S.fade(halves[i].box, 0.5)
					S.fade(halves[i].rim, 0.5)
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				mold(rec)
			end, "fabbrica_robot stampo")
		end,
	}
end
