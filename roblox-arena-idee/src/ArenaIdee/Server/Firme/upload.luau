-- UPLOAD (stella O, strike): il getto che spara i nemici verso il cloud resta. In piu' sopra il nemico
-- scende una nuvola con gli occhioni e la bocca spalancata, e attorno a lui spuntano tre frecce luminose
-- che saltellano verso l'alto (il cerchio e' l'avviso): "SU! SU! SU!". Il nemico viene risucchiato in su
-- fino alla bocca, la nuvola mastica pensosa, "MMM...", poi fa una smorfia: "FORMATO NON SUPPORTATO!" e
-- lo risputa giu' con un "PTUH!" che fa tremare il suolo (secondo cerchio d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local SKY = Color3.fromRGB(90, 190, 255)
	local SICK = Color3.fromRGB(190, 220, 150)
	local INK = Color3.fromRGB(30, 30, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[2] or WHITE
			local cA = item.colors[1] or SKY
			local c = G.fxColor(item.fx, cA)
			local L = 4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local puffs = {}
				local PO = { Vector3.new(0, 0, 0), Vector3.new(-2.6, -0.6, 0), Vector3.new(2.6, -0.6, 0), Vector3.new(0, 1.4, 0.6) }
				local PS = { 4.6, 3.2, 3.2, 3.4 }
				for i = 1, 4 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(PS[i], PS[i], PS[i]), color = cW, life = L })
				end
				local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = INK, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = INK, life = L }) }
				local mouth = S.part({ size = Vector3.new(1.4, 0.3, 0.3), color = INK, life = L })
				local arrows = {}
				for i = 1, 3 do
					arrows[i] = {
						S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 1.6), color = cA, neon = true, life = L }),
						S.part({ size = Vector3.new(0.4, 1.4, 0.6), color = cA, neon = true, life = L }),
					}
				end
				local face = G.flatDir(P, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local st = { y = 30, open = 0, chew = 0, arrows = 1 }
				S.loop(function(dt, t)
					if not mouth.Parent then
						return false
					end
					local cf = CFrame.lookAt(P + UP * st.y, P + UP * st.y + face) * CFrame.new(0, math.sin(t * 14) * 0.25 * st.chew, 0)
					for i = 1, 4 do
						puffs[i].CFrame = cf * CFrame.new(PO[i])
					end
					eyes[1].CFrame = cf * CFrame.new(-0.8, 0.6, -2.1)
					eyes[2].CFrame = cf * CFrame.new(0.8, 0.6, -2.1)
					local mh = 0.3 + 1.4 * st.open + math.abs(math.sin(t * 14)) * 0.4 * st.chew
					mouth.Size = Vector3.new(1.4 + st.open, mh, 0.3)
					mouth.CFrame = cf * CFrame.new(0, -0.8, -2.2)
					for i = 1, 3 do
						local a = i * 2 * math.pi / 3
						local h = (t * 3 + i * 0.3) % 1 * 2.5
						local B = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2 + UP * (0.8 + h) - UP * 20 * (1 - st.arrows)
						local bcf = CFrame.lookAt(B, B + face)
						arrows[i][1].CFrame = bcf * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, math.pi / 2, 0)
						arrows[i][2].CFrame = bcf
					end
					return true
				end, L)
				S.anim(0.45, function(a)
					st.y = 30 - 18 * S.ease.out(a)
				end)
				S.warn(P, 4.5, 0.9, c)
				S.say(P + UP * 16, "SU! SU! SU!", cA, 0.8)
				S.seq({
					{ 0.5, function()
						S.anim(0.3, function(a)
							st.open = a
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.arrows = 0
						S.show("label", P + UP * 7, { tx = "UPLOAD!", c = cA, size = 1.2 })
						S.fx("geyser", { c = c, pos = P, r = 4 })
						S.hit(u, P, 4.5, 6 * k, { knock = 0, up = 55, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						st.open = 0
						st.chew = 1
						S.say(P + UP * 16, "MMM...", cW, 0.7)
					end },
					{ 2.0, function()
						st.chew = 0
						for i = 1, 4 do
							puffs[i].Color = SICK
						end
						S.say(P + UP * 16, "FORMATO NON SUPPORTATO!", SICK, 0.9)
						S.warn(P, 5, 0.65, c)
					end },
					{ 2.5, function()
						st.open = 0.6
						local spit = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cW, life = 1 })
						S.fly(spit, P + UP * 11, P + UP * 1, 0.15, 0, function()
							S.remove(spit)
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PTUH!", c = SICK, size = 1.3 })
						S.fx("poof", { c = cW, pos = P + UP, r = 5 })
						S.shake(P, 0.8)
						S.hit(u, P, 5, 8 * k, { knock = 16, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.anim(0.5, function(a)
							st.y = 12 + 25 * a * a
						end)
						for i = 1, 4 do
							S.fade(puffs[i], 0.5)
						end
						S.fade(mouth, 0.5)
						S.fade(eyes[1], 0.5)
						S.fade(eyes[2], 0.5)
					end },
				})
			end, "upload")
		end,
	}
end
