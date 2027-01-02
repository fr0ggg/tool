-- SNOWBOARD (stella F, potere): lo scatto normale resta, ma alla fine freni di traverso: "FRSSSH!".
-- La tavola alza un muro di neve che parte in avanti verso il nemico come un'onda (la striscia bianca a
-- terra e' l'avviso) e travolge chi incontra, lasciandogli in testa un cappello di neve che lo rallenta.
-- Per ogni nemico preso tre giudici alzano il voto: "9.5!", "10!"...
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local VOTES = { "8.5!", "9.0!", "9.5!", "10!" }

	local function carve(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or Color3.fromRGB(150, 80, 220)
		local snow = item.colors[2] or SNOW
		local fxc = G.fxColor(item.fx, snow)
		local e = S.enemy(u, 45)
		local p0 = S.ground(G.pos(u))
		local dir = e and G.flatDir(p0, G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local L = 24
		-- la tavola si mette di traverso sotto i piedi
		local board = S.part({ size = Vector3.new(1, 0.25, 5), color = c, life = 1 })
		S.anim(0.35, function(a)
			if board.Parent and u.root then
				board.CFrame = CFrame.lookAt(G.pos(u) - UP * 2.8, G.pos(u) - UP * 2.8 + dir) * CFrame.Angles(0, math.rad(90) * S.ease.out(a), math.rad(-15))
			end
		end, function()
			S.fade(board, 0.4)
		end)
		S.say(u.model, "FRSSSH!", snow, 0.7)
		S.show("smoke", p0 + dir * 2, { c = snow, n = 6 })
		-- la striscia d'avviso (mira bloccata qui)
		local lane = S.part({ size = Vector3.new(8, 0.1, L), cf = CFrame.lookAt(p0 + dir * (L / 2 + 1) + UP * 0.08, p0 + dir * (L + 1) + UP * 0.08), color = fxc, neon = true, transp = 0.55, life = 0.7 })
		S.warn(p0 + dir * 13, 3, 0.6, fxc)
		local seen = {}
		S.seq({ { 0.6, function()
			S.remove(lane)
			if not u.alive then
				return
			end
			local wall = S.part({ size = Vector3.new(8, 1, 2), color = snow, mat = "Snow", life = 1 })
			local prev = p0 + dir * 2 + UP * 2
			S.anim(0.6, function(a)
				if not wall.Parent then
					return
				end
				local cur = p0 + dir * (2 + (L - 2) * a) + UP * 2
				local h = 1 + 4 * math.sin(a * math.pi)
				wall.Size = Vector3.new(8, h, 2)
				wall.CFrame = CFrame.lookAt(cur - UP * (2 - h / 2), cur - UP * (2 - h / 2) + dir) * CFrame.Angles(math.rad(-15), 0, 0)
				if u.alive then
					local hit = S.sweep(u, prev, cur, 3.5, 9 * k, { knock = 35, up = 10, slow = 2, fx = item.fx, bag = bag }, seen)
					for i = 1, #hit do
						local o = hit[i]
						S.show("label", G.pos(o) + UP * 4, { tx = "SPLOFF!", c = snow, size = 0.9 })
						-- il cappello di neve
						local hat = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.4, 2.2), color = snow, mat = "Snow", life = 2.2 })
						S.anim(2, function()
							if hat.Parent and o.alive then
								hat.CFrame = CFrame.new(G.pos(o) + UP * 2.6)
							end
						end, function()
							S.fade(hat, 0.2)
						end)
						-- i voti dei giudici
						for j = 1, 3 do
							S.seq({ { 0.3 + j * 0.25, function()
								S.show("label", p0 + side * ((j - 2) * 3) + UP * 6, { tx = VOTES[math.random(1, #VOTES)], c = c, size = 0.7 })
							end } })
						end
					end
				end
				prev = cur
			end, function()
				S.fx("poof", { c = snow, pos = prev, r = 4 })
				S.fade(wall, 0.2)
			end)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- dopo lo scatto normale (0,3 s)
			G.after(0.35, function()
				carve(ps, item)
			end, "snowboard frenata")
		end,
	}
end
