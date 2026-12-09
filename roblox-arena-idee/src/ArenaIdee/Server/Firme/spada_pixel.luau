-- SPADA PIXEL (stella M, melee): i fendenti a quadretti che spingono via restano. Al primo colpo e poi ogni
-- quattro accanto al nemico si pianta una SPADA GIGANTE fatta di cubi, dritta in piedi. Ma e' un gioco
-- vecchio e l'animazione ha solo quattro fotogrammi: la spada cala A SCATTI, "TAC! TAC! TAC!", e a terra
-- la striscia rossa mostra dove arrivera'. Al quarto scatto "ZAC!" si abbatte sul nemico: "4 FPS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(70, 230, 255)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local B = 1.6
	local FRAMES = { 82, 56, 30, 0 }

	local function chop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 34)
		if not e then
			return false
		end
		w.pixT = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[1] or CYAN
		local c = G.fxColor(item.fx, cB)
		local L = 2.9
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local pivot = P - side * 8.5 + UP * (B / 2)
		local base = CFrame.lookAt(pivot, pivot + side)
		-- i cubi: { distanza dal perno, colore, larghezza }
		local spec = { { 0.8, WOOD, B }, { 2.4, WOOD, B }, { 4, GOLD, B * 2.6 } }
		for i = 1, 5 do
			spec[#spec + 1] = { 4 + i * B, cB, B }
		end
		local cubes = {}
		for i = 1, #spec do
			cubes[i] = S.part({ size = Vector3.new(spec[i][3], B, B), color = spec[i][2], neon = spec[i][2] == cB, life = L })
		end
		local function frame(deg)
			local cf = base * CFrame.Angles(math.rad(deg), 0, 0)
			for i = 1, #cubes do
				if cubes[i].Parent then
					cubes[i].CFrame = cf * CFrame.new(0, 0, -spec[i][1])
				end
			end
		end
		frame(FRAMES[1])
		S.fx("uproot", { pos = S.ground(pivot), r = 2 })
		S.say(cubes[#cubes], "CARICAMENTO SPRITE...", cB, 0.6)
		-- striscia rossa dove si abbattera' la lama
		local mid = pivot + side * 8.8
		S.part({ size = Vector3.new(B * 1.2, 0.1, B * 5.4), color = c, neon = true, transp = 0.5, cf = CFrame.lookAt(S.ground(mid) + UP * 0.08, S.ground(mid) + UP * 0.08 + side), life = 1.5 })
		S.warn(P, 4, 1.35, c)
		for f = 2, 4 do
			G.after(0.15 + f * 0.33, function()
				if not u.alive then
					return
				end
				frame(FRAMES[f])
				if f < 4 then
					S.show("label", P + UP * 9, { tx = "TAC!", c = cB, size = 0.7 + f * 0.1 })
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAC!", c = c, size = 1.4 })
				S.show("props", P + UP, { c = cB, n = 8, mode = "cube" })
				S.shake(P, 0.4)
				S.hit(u, P, 4, 14 * k, { knock = 30, up = 8, stun = 0.4, fx = item.fx, bag = w })
				S.say(P + UP * 9, "4 FPS!", GOLD, 0.9)
			end, "spada_pixel scatto")
		end
		G.after(2.2, function()
			for i = 1, #cubes do
				if cubes[i].Parent then
					S.fly(cubes[i], cubes[i].Position, cubes[i].Position + UP * (2 + i * 0.4) + side * (i - 4), 0.4, 2, function()
						S.fade(cubes[i], 0.2)
					end)
				end
			end
		end, "spada_pixel fine")
		return true
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			-- il primo colpo con un nemico a tiro, poi uno ogni 4
			w.pixN = (w.pixN or 3) + 1
			if w.pixN < 4 or G.now() < (w.pixT or 0) then
				return
			end
			if chop(ps, item, w) then
				w.pixN = 0
			end
		end,
	}
end
