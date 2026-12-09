-- CIMINIERA (stella T, strike): niente fumo nero. Sotto il nemico spunta da terra un COMIGNOLO di mattoni
-- che sale a cannocchiale e se lo chiude dentro: "SU IL FUMAIOLO!" (il cerchio e' l'avviso). Poi la
-- ciminiera prende fiato, "FIUUU...", i mattoni si gonfiano e dal fondo parte il TIRAGGIO: il nemico sale
-- su per la canna come uno sbuffo e schizza fuori dalla cima in un anello di vapore bianco e pulito:
-- "SBUFFO PULITO!". La ciminiera fa l'occhiolino, "ZERO FULIGGINE!", e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(175, 75, 55)
	local RIM = Color3.fromRGB(90, 60, 55)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local N = 8
	local R = 2.7
	local H = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cB = item.colors[1] or BRICK
			local cR = item.colors[3] or RIM
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.7
				local slabs, rims, puffs = {}, {}, {}
				local w = 2 * R * math.tan(math.pi / N) + 0.15
				for i = 1, N do
					slabs[i] = S.part({ size = Vector3.new(w, 1, 0.7), color = cB, mat = "Brick", life = L })
					rims[i] = S.part({ size = Vector3.new(w + 0.2, 0.6, 1), color = cR, mat = "Brick", life = L })
				end
				for i = 1, 4 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = WHITE, transp = 1, life = L })
				end
				-- h = altezza della canna, bulge = quanto si gonfia, sink = quanto e' ancora sotto terra
				local st = { h = 0.2, bulge = 0 }
				S.loop(function()
					if not slabs[1].Parent then
						return false
					end
					local r = R + st.bulge
					for i = 1, N do
						local a = i * 2 * math.pi / N
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local ctr = P + o * r + UP * (st.h / 2)
						slabs[i].Size = Vector3.new(w + st.bulge, math.max(0.2, st.h), 0.7)
						slabs[i].CFrame = CFrame.lookAt(ctr, ctr + o)
						local top = P + o * (r + 0.1) + UP * (st.h + 0.3)
						rims[i].CFrame = CFrame.lookAt(top, top + o)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.2, 1.0, c)
				S.fx("uproot", { pos = P, r = 3 })
				S.anim(0.6, function(a)
					st.h = 0.2 + H * S.ease.back(a)
				end)
				S.say(P + UP * (H + 3), "SU IL FUMAIOLO!", cB, 0.8)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					end },
					{ 0.85, function()
						S.say(P + UP * (H + 3), "FIUUU...", WHITE, 0.6)
						S.warn(P, 3.2, 0.7, c)
						S.anim(0.55, function(a)
							st.bulge = 0.8 * math.sin(a * math.pi * 0.5)
						end)
						for i = 1, 4 do
							puffs[i].Transparency = 0.25
							puffs[i].CFrame = CFrame.new(P + UP * 0.6 + Vector3.new(math.cos(i * 1.6), 0, math.sin(i * 1.6)) * 0.8)
						end
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.bulge = 0
						for i = 1, 4 do
							G.after((i - 1) * 0.05, function()
								S.fly(puffs[i], puffs[i].Position, P + UP * (H + 3 + i), 0.3, 0)
							end, "ciminiera sbuffo")
						end
						local top = P + UP * (H + 2)
						S.show("label", top + UP * 2, { tx = "SBUFFO PULITO!", c = WHITE, size = 1.2 })
						S.show("ring", top, { c = WHITE, r = 5 })
						S.show("smoke", top, { c = WHITE, n = 8 })
						S.hit(u, P, 3.2, 9 * k, { knock = 4, up = 36, fx = item.fx, bag = rec })
					end },
					{ 2.15, function()
						S.say(P + UP * (H + 3), "ZERO FULIGGINE!", cB, 0.7)
						S.show("sparkle", P + UP * (H + 1), { c = WHITE, n = 8 })
						for i = 1, 4 do
							S.fade(puffs[i], 0.4)
						end
					end },
					{ 2.8, function()
						S.anim(0.6, function(a)
							st.h = 0.2 + H * (1 - a)
						end, function()
							for i = 1, N do
								S.fade(slabs[i], 0.2)
								S.fade(rims[i], 0.2)
							end
						end)
					end },
				})
			end, "ciminiera")
		end,
	}
end
