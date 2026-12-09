-- VIOLINO (stella F, arma): le note tristi che trapassano restano. Al primo colpo e poi ogni sesto, per
-- terra si stende uno SPARTITO: cinque righe luminose da te fino al nemico (la corsia d'avviso), e sopra
-- spuntano le note una per una, ognuna alla sua altezza. Poi l'archetto parte: le note scivolano lungo
-- le righe come una melodia e trapassano chi c'e', e l'ultima, una grossa nota lunga, gli cade addosso
-- e lo lascia lento come un lamento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 120)
	local INK = Color3.fromRGB(30, 25, 40)
	local SAD = Color3.fromRGB(120, 140, 220)

	local function score(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SAD)
		local foe = S.enemy(u, 40)
		local dir = foe and G.flatDir(G.pos(u), G.pos(foe)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local A = S.ground(G.pos(u) + dir * 2)
		local L = math.clamp(foe and (G.pos(foe) - A).Magnitude + 3 or 18, 10, 26)
		local B = S.ground(A + dir * L)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "UNA MELODIA...", c, 0.9)
		-- le cinque righe
		for i = 1, 5 do
			G.after((i - 1) * 0.08, function()
				local off = side * ((i - 3) * 0.7)
				S.part({ size = Vector3.new(0.12, 0.08, L), cf = S.face((A + B) / 2 + off + UP * 0.1, dir), color = GOLD, neon = true, life = 2.3 })
			end, "spartito")
		end
		S.warn(B, 4, 2, c)
		-- le note: testa tonda e gambo, ognuna a un'altezza diversa
		local notes = {}
		local HEIGHT = { 0.6, 1.8, 1.2, 2.4, 1.5 }
		for i = 1, 5 do
			G.after(0.15 + i * 0.1, function()
				if not u.alive then
					return
				end
				local big = i == 5
				local s = big and 1.6 or 0.8
				local head = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = big and c or INK, neon = big, life = 2.2 })
				local stem = S.part({ size = Vector3.new(0.15, s * 2, 0.15), color = INK, life = 2.2 })
				notes[i] = { head, stem, A + dir * (i * 1.5) + side * ((HEIGHT[i] - 1.5) * 0.9) + UP * (1 + HEIGHT[i]) }
				head.CFrame = CFrame.new(notes[i][3])
				stem.CFrame = CFrame.new(notes[i][3] + side * s * 0.45 + UP * s)
				S.say(head, "DIN", GOLD, 0.3)
			end, "nota")
		end
		-- l'archetto: le note scivolano una dopo l'altra lungo le righe
		for i = 1, 5 do
			G.after(1.1 + (i - 1) * 0.15, function()
				local n = notes[i]
				if not (n and u.alive and n[1].Parent) then
					return
				end
				local start = n[3]
				local stop = B + (start - S.ground(start)) - dir * (5 - i) * 0.6
				local seen, last = {}, start
				S.anim(0.35, function(a)
					local p = start:Lerp(stop, a)
					if n[1].Parent then
						n[1].CFrame = CFrame.new(p)
						n[2].CFrame = CFrame.new(p + side * 0.4 + UP * 0.8)
					end
					if i < 5 then
						S.sweep(u, last, p, 2.2, 2 * k, { knock = 4, fx = item.fx, bag = w }, seen)
					end
					last = p
				end, function()
					if i < 5 then
						S.fade(n[1], 0.3)
						S.fade(n[2], 0.3)
						return
					end
					S.show("label", B + UP * 4, { tx = "DOOOONG", c = c })
					S.show("ring", B + UP * 0.5, { c = c, r = 4 })
					S.fly(n[1], n[1].Position, B + UP * 0.5, 0.15, 0)
					S.remove(n[1], 0.4)
					S.remove(n[2])
					S.hit(u, B, 4, 6 * k, { knock = 20, slow = 2, fx = item.fx, bag = w })
				end)
			end, "archetto")
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return score(ps, item, w)
		end,
	}
end
