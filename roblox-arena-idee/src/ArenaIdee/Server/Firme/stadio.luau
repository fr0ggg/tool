-- STADIO (stella F, colpo): attorno al nemico spuntano da terra le quattro torri dei riflettori dello
-- stadio. "TUNK! TUNK! TUNK! TUNK!": si accendono una alla volta e i loro fasci di luce si stringono
-- su di lui, mentre il tabellone sopra fa "3... 2... 1..." (il cerchio a terra e' l'avviso). Poi il
-- BOATO del pubblico: un'onda d'urto parte dalle quattro torri e scaraventa in aria chi e' nel mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAMP = Color3.fromRGB(255, 250, 210)
	local POLE = Color3.fromRGB(150, 155, 165)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(230, 60, 60))
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 9 * sz
			local TR = 12 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 60); print("DBG0", t and G.pos(t), G.pos(u))
				local at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
				local towers = {}
				for i = 1, 4 do
					local ang = (i - 0.5) * math.pi / 2
					local base = S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * TR)
					local pole = S.part({ size = Vector3.new(0.6, 12, 0.6), cf = CFrame.new(base - UP * 6), color = POLE, mat = "Metal", life = 4 })
					local lamp = S.part({ size = Vector3.new(3, 2, 0.5), cf = CFrame.lookAt(base - UP * 0.5, at), color = Color3.fromRGB(60, 60, 70), life = 4 })
					towers[i] = { base = base, pole = pole, lamp = lamp }
				end
				-- le torri salgono da terra
				S.anim(0.4, function(a)
					local e = S.ease.back(a)
					for i = 1, 4 do
						local tw = towers[i]
						if tw.pole.Parent then
							tw.pole.CFrame = CFrame.new(tw.base + UP * (12 * e - 6))
							local top = tw.base + UP * (12 * e + 0.5)
							tw.lamp.CFrame = CFrame.lookAt(top, at)
						end
					end
				end)
				S.fx("quake", { pos = at, r = TR })
				local board = S.part({ size = Vector3.new(5, 2.6, 0.3), cf = S.face(at + UP * 14, dir or Vector3.new(0, 0, -1)), color = Color3.fromRGB(20, 25, 30), life = 3.6 })
				local lock
				local steps = {}
				for i = 1, 4 do
					steps[#steps + 1] = { 0.35 + i * 0.18, function()
						local tw = towers[i]
						if not (S.alive(rec) and tw.lamp.Parent) then
							return
						end
						tw.lamp.Color = LAMP
						tw.lamp.Material = Enum.Material.Neon
						S.say(tw.lamp, "TUNK!", LAMP, 0.5)
						local top = tw.lamp.Position
						local len = (at - top).Magnitude
						local beam = S.part({ size = Vector3.new(1.4, 1.4, len), cf = CFrame.lookAt(top:Lerp(at, 0.5), at), color = LAMP, neon = true, transp = 0.75, life = 2.4 - i * 0.18 })
						tw.beam = beam
					end }
				end
				steps[#steps + 1] = { 0.9, function()
					if S.alive(rec) then
						lock = at
						S.warn(lock, R, 1.1, c)
						S.say(board, "3", LAMP, 0.35)
					end
				end }
				steps[#steps + 1] = { 1.25, function()
					S.say(board, "2", LAMP, 0.35)
				end }
				steps[#steps + 1] = { 1.6, function()
					S.say(board, "1", LAMP, 0.35)
				end }
				steps[#steps + 1] = { 2.0, function()
					if not (lock and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", lock + UP * 8, { tx = "BOATO!", c = c })
					S.show("ring", lock, { c = LAMP, r = R + 3, n = 3 })
					S.show("confetti", lock + UP * 6, { c = c, c2 = LAMP, n = 30 })
					for i = 1, 4 do
						S.fx("line", { from = towers[i].base + UP, to = lock + UP, c = LAMP, w = 1 })
					end
					S.shake(lock, 3)
					local tt = S.enemy(u, 80); print("DBG", tt and (G.pos(tt) - lock).Magnitude, lock, G.pos(u)); S.hit(u, lock, R, 15 * k, { knock = 60, up = 60, stun = 0.4, fx = item.fx, bag = rec })
				end }
				steps[#steps + 1] = { 2.6, function()
					S.remove(board)
					S.anim(0.6, function(a)
						for i = 1, 4 do
							local tw = towers[i]
							if tw.pole.Parent then
								tw.pole.CFrame = CFrame.new(tw.base + UP * (6 - 12 * a))
								tw.lamp.CFrame = CFrame.lookAt(tw.base + UP * (12.5 - 12 * a), at)
							end
						end
					end, function()
						for i = 1, 4 do
							S.remove(towers[i].pole)
							S.remove(towers[i].lamp)
						end
					end)
				end }
				S.seq(steps)
			end, "stadio")
		end,
	}
end
