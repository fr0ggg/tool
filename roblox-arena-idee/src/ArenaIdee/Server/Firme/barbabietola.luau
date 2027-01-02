-- BARBABIETOLA (stella S, throw): il succo che macchia tutto resta. In piu' accanto al nemico atterra una
-- BARBABIETOLA gigante col ciuffo, che sbatte le ciglia e gli fa un complimento: "CHE BEL TIPO!". Lui
-- arrossisce dai piedi alla testa, sempre di piu', mentre sopra di lui sale la barra dell'IMBARAZZO (il
-- cerchio e' l'avviso). Quando e' piena gli esce il vapore dalle orecchie: "ROSSO COME UNA BARBABIETOLA!",
-- e il rossore scoppia fuori in un'onda magenta. Alla fine arrossisce anche lei: "...ANCHE IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEET = Color3.fromRGB(150, 30, 90)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local INK = Color3.fromRGB(25, 20, 25)
	local PINK = Color3.fromRGB(230, 60, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEET
				local cL = item.colors[2] or LEAF
				local c = G.fxColor(item.fx, PINK)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 4
				local L = 3.4
				local beet = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cB, life = L })
				local tuft = {}
				for i = 1, 2 do
					tuft[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 2.6, 1.4), color = cL, mat = "Grass", life = L })
				end
				local eyes, lash = {}, {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = INK, life = L })
					lash[i] = S.part({ size = Vector3.new(0.6, 0.1, 0.1), color = INK, life = L })
				end
				-- y: salto; blink: battito di ciglia; bow: inchino timido
				local st = { y = 12, blink = 0, bow = 0 }
				S.loop(function(dt, t)
					if not beet.Parent then
						return false
					end
					local p = B + UP * (1.5 + st.y)
					local cf = CFrame.lookAt(p, p - side) * CFrame.Angles(-st.bow, 0, 0)
					beet.CFrame = cf
					for i = 1, 2 do
						tuft[i].CFrame = cf * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, (i - 1.5) * 0.7 + math.sin(t * 6) * 0.12)
						eyes[i].CFrame = cf * CFrame.new((i - 1.5) * 0.9, 0.5, -1.35)
						lash[i].CFrame = cf * CFrame.new((i - 1.5) * 0.9, 0.8 - 0.25 * st.blink, -1.4) * CFrame.Angles(0, 0, (i - 1.5) * -0.6)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = 12 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = B, r = 2 })
				end)
				S.warn(P, 4.5, 1.6, c)
				S.seq({
					{ 0.35, function()
						S.show("bubble", beet, { tx = "CHE BEL TIPO!", c = c })
						S.anim(0.5, function(a)
							st.blink = math.abs(math.sin(a * math.pi * 3))
						end)
					end },
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("meter", P + UP * 6.5, { tx = "IMBARAZZO", c = c, dur = 1.1 })
						local tgt = S.targets(u.team, P, 4.5)
						for i = 1, #tgt do
							S.show("tint", tgt[i].u.model or G.pos(tgt[i].u), { c = c, dur = 1.6 })
							S.status(tgt[i].u, "slow", 1.2, 0.5, u)
						end
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", P + UP * 4.5, { c = Color3.new(1, 1, 1), n = 4 })
						S.show("label", P + UP * 7, { tx = "ROSSO COME UNA BARBABIETOLA!", c = c, size = 1 })
						S.show("ring", P + UP * 0.5, { c = c, r = 5 })
						S.shake(P, 0.4)
						local _, list = S.hit(u, P, 4.5, 11 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "stun", 0.6, 1, u)
						end
					end },
					{ 2.1, function()
						beet.Color = PINK
						S.say(beet, "...ANCHE IO!", c, 0.7)
						S.anim(0.4, function(a)
							st.bow = 0.5 * math.sin(a * math.pi)
						end)
					end },
					{ 2.8, function()
						S.fade(beet, 0.4)
						for i = 1, 2 do
							S.fade(tuft[i], 0.4)
							S.fade(eyes[i], 0.4)
							S.fade(lash[i], 0.4)
						end
					end },
				})
			end, "barbabietola")
		end,
	}
end
