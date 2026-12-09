-- MEGAFONO (stella D, arma di forza): gli urli normali restano. Al primo urlo e poi ogni 3, le
-- PAROLE PESANTI: "EHI! EHI! EHI!" e dal megafono escono tre lettere vere, grandi blocchi con la lettera
-- sopra (E, H, I). Per terra si accende la corsia (l'avviso), poi i blocchi cadono a terra e rotolano
-- a capriole lungo la corsia, travolgendo chi c'e'. Per ultimo il punto esclamativo: un palo con la
-- sua pallina vola ad arco e si pianta sul nemico piu' vicino ("TUNK!"), col suo cerchio prima.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LETTERS = { "E", "H", "I" }

	local function words(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(240, 240, 240)
		local c2 = item.colors[2] or Color3.fromRGB(230, 50, 50)
		local dir = S.dir(u, ps.aim)
		local a0 = S.ground(G.pos(u) + dir * 3)
		local L = 22
		S.say(u.model, "EHI! EHI! EHI!", c2, 1)
		-- avviso: tre cerchi lungo la corsia
		for i = 1, 3 do
			S.warn(a0 + dir * (L * i / 3 - 3), 3.2, 0.8, c2)
		end
		local mouth = G.pos(u) + UP * 1.5 + dir * 2
		for i = 1, 3 do
			local B = 2.6
			local blk = S.part({ size = Vector3.new(B, B, B), color = (i % 2 == 1) and c1 or c2, life = 3 })
			blk.CFrame = CFrame.new(mouth)
			S.say(blk, LETTERS[i], (i % 2 == 1) and c2 or c1, 2.8)
			local side = Vector3.new(-dir.Z, 0, dir.X) * ((i - 2) * 1.2)
			local land = a0 + side + dir * (i * 1.5) + UP * (B / 2)
			-- esce dal megafono e cade a terra
			S.fly(blk, mouth, land, 0.3 + i * 0.15, 3)
			local seen = {}
			S.seq({
				{ 0.8, function()
					if not (u.alive and blk.Parent) then
						return
					end
					local last = land
					S.anim(1.1, function(a)
						if not blk.Parent then
							return
						end
						local p = land + dir * (L - i * 1.5) * a
						blk.CFrame = S.face(p, dir) * CFrame.Angles(-a * math.pi * 5, 0, 0)
						S.sweep(u, last, p, B / 2 + 0.6, 5 * k, { fx = item.fx, knock = 40, bag = w }, seen)
						last = p
					end, function()
						S.fx("poof", { pos = blk.Position, r = 2, c = c1 })
						S.fade(blk, 0.3)
					end)
				end },
			})
		end
		-- il punto esclamativo
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 30)
				local spot = e and S.ground(G.pos(e)) or (a0 + dir * L)
				S.warn(spot, 3, 0.7, c2)
				local pole = S.part({ size = Vector3.new(0.8, 4, 0.8), color = c2, life = 3 })
				local dot = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c2, life = 3 })
				local from = mouth + UP * 2
				S.anim(0.7, function(a)
					if not pole.Parent then
						return
					end
					local p = from:Lerp(spot + UP * 2.6, a) + UP * (8 * 4 * a * (1 - a))
					local cf = CFrame.new(p) * CFrame.Angles(0, 0, (1 - a) * math.pi * 3)
					pole.CFrame = cf * CFrame.new(0, 0.8, 0)
					dot.CFrame = cf * CFrame.new(0, -2, 0)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", spot + UP * 6, { tx = "TUNK!", c = c2 })
					S.shake(spot, 1)
					S.hit(u, spot, 3, 7 * k, { fx = item.fx, knock = 20, stun = 0.7, bag = w })
					S.fade(pole, 0.8)
					S.fade(dot, 0.8)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return words(ps, item, w)
		end,
	}
end
