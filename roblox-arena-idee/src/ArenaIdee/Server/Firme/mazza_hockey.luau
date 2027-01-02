-- MAZZA DA HOCKEY (stella G, mischia): le mazzate normali restano. Al primo colpo e poi ogni quattro il
-- terreno davanti a te diventa una PISTA DI GHIACCIO con le sponde, e a terra si disegna a zig zag il
-- percorso del disco (l'avviso). "TIRO!": il disco schizza dritto sul nemico, sbatte sulla sponda in fondo
-- ("TOC!"), poi su quella di lato e torna indietro: come un flipper, puo' prenderti fino a tre volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(200, 235, 255)
	local BOARD = Color3.fromRGB(245, 245, 245)
	local PUCK = Color3.fromRGB(20, 20, 25)

	local function rink(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(200, 40, 40)
		local lane = G.fxColor(item.fx, Color3.fromRGB(255, 70, 70))
		local from = S.ground(G.pos(u))
		local d = S.dir(u, ps.aim)
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		if e then
			d = G.flatDir(from, G.pos(e))
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 22 * math.clamp(item.size or 1, 0.8, 1.3)
		local W = 11
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		-- la pista: il ghiaccio e tre sponde basse
		local mid = from + d * (L / 2 + 1)
		local ice = S.part({ size = Vector3.new(W, 0.12, L), cf = S.face(mid + UP * 0.06, d), color = ICE, mat = "Ice", transp = 0.2, life = 2.6 })
		local far = S.part({ size = Vector3.new(W, 1.2, 0.4), cf = S.face(from + d * (L + 1) + UP * 0.6, d), color = BOARD, life = 2.6 })
		local bl = S.part({ size = Vector3.new(0.4, 1.2, L), cf = S.face(mid + side * (W / 2) + UP * 0.6, d), color = c, life = 2.6 })
		local br = S.part({ size = Vector3.new(0.4, 1.2, L), cf = S.face(mid - side * (W / 2) + UP * 0.6, d), color = c, life = 2.6 })
		-- il percorso a zig zag: dritto in fondo, sponda di lato, di nuovo verso di te
		local y = UP * 0.7
		local pts = {
			from + d * 1.5 + y,
			from + d * L + y,
			from + d * (L * 0.55) + side * (W / 2 - 0.6) + y,
			from + d * (L * 0.15) - side * (W / 2 - 0.6) + y,
		}
		for i = 1, 3 do
			local a, b = pts[i], pts[i + 1]
			S.part({ size = Vector3.new(0.5, 0.06, (b - a).Magnitude), cf = CFrame.lookAt((a + b) / 2 - UP * 0.6, b - UP * 0.6), color = lane, neon = true, transp = 0.35, life = 0.75 })
		end
		S.warn(S.ground(pts[2] - d * 6), 3, 0.7, lane)
		S.say(u.model, "PRONTI... ", BOARD, 0.6)
		local puck = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.1, 1.1), cf = CFrame.new(pts[1]) * CFrame.Angles(0, 0, math.pi / 2), color = PUCK, life = 2.6 })
		G.after(0.7, function()
			if not (u.alive and puck.Parent and w.item == item) then
				return
			end
			S.show("label", pts[1] + UP * 3, { tx = "TIRO!", c = c })
			S.fx("swing", { model = u.model, c = BOARD, arc = 120, reach = 4, n = 1 })
			local seg, last, hits = 1, pts[1], 0
			local seen = {}
			S.anim(0.75, function(a)
				local f = a * 3
				local i = math.min(3, math.floor(f) + 1)
				if i ~= seg then
					seg = i
					seen = {}
					S.show("label", pts[i] + UP * 2, { tx = "TOC!", c = BOARD, size = 0.6 })
					S.fx("pop", { c = ICE, pos = pts[i], r = 1.5 })
				end
				local p = pts[i]:Lerp(pts[i + 1], math.min(1, f - (i - 1)))
				if puck.Parent then
					puck.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 30, math.pi / 2)
				end
				if hits < 3 then
					local got = S.sweep(u, last, p, 1.8, 6 * k, { knock = 22, slow = 1, fx = item.fx, bag = w }, seen)
					hits = hits + #got
					for j = 1, #got do
						S.show("glyphs", got[j], { tx = "*", c = ICE, n = 4, mode = "burst" })
					end
				end
				last = p
			end, function()
				S.show("props", last, { c = ICE, n = 8, mode = "cube", size = 0.3 })
				S.fade(puck, 0.3)
				G.after(0.4, function()
					S.fade(ice, 0.4)
					S.fade(far, 0.4)
					S.fade(bl, 0.4)
					S.fade(br, 0.4)
				end, "hockey")
			end)
		end, "hockey")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return rink(ps, item, w)
		end,
	}
end
