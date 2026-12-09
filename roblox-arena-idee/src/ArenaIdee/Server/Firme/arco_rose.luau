-- ARCO DI ROSE (stella Q, build): l'arco fiorito che incanta chi gli passa vicino resta. In piu' un secondo
-- arco di rose stacca i piedi da terra e cammina tutto galante fino al nemico, dondolando a gambe larghe:
-- "PERMESSO, PERMESSO...". Arrivato davanti a lui gli fa un grande INCHINO, "PRIMA LEI!"... e la cima
-- dell'arco gli arriva dritta in testa, "TOC!" (il cerchio e' l'avviso), in una pioggia di petali. Si
-- raddrizza tutto fiero e il nemico resta li' incantato a guardarlo: "CHE CAVALIERE...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 235)
	local ROSE = Color3.fromRGB(220, 40, 70)
	local PINK = Color3.fromRGB(255, 150, 180)
	local LEAF = Color3.fromRGB(70, 140, 60)
	local HW = 2.6
	local LEG = 4.5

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
			local cA = item.colors[1] or WHITE
			local cR = item.colors[2] or ROSE
			local c = G.fxColor(item.fx, PINK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local legs, segs, roses = {}, {}, {}
				for i = 1, 2 do
					legs[i] = S.part({ size = Vector3.new(0.45, LEG, 0.45), color = cA, life = L })
				end
				for i = 1, 5 do
					segs[i] = S.part({ size = Vector3.new(1.75, 0.4, 0.45), color = cA, life = L })
				end
				for i = 1, 7 do
					roses[i] = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = (i % 3 == 0) and LEAF or cR, life = L })
				end
				local stop = S.ground(P - d * 6.6)
				local start = S.ground(stop - d * 7)
				local st = { pos = start, grow = 0, bow = 0, walk = 0 }
				S.loop(function(dt, t)
					if not legs[1].Parent then
						return false
					end
					local wob = math.sin(st.walk * 9)
					local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, math.abs(wob) * 0.6 * math.min(st.walk, 1), 0)
					local F = base * CFrame.Angles(-st.bow, 0, wob * 0.15) * CFrame.new(0, (st.grow - 1) * 8, 0)
					for i = 1, 2 do
						local sx = (i == 1) and -HW or HW
						legs[i].CFrame = F * CFrame.new(sx, LEG / 2, 0)
					end
					for i = 1, 5 do
						local phi = (i - 0.5) * math.pi / 5
						segs[i].CFrame = F * CFrame.new(HW * math.cos(phi), LEG + HW * math.sin(phi), 0) * CFrame.Angles(0, 0, phi - math.pi / 2)
					end
					for i = 1, 7 do
						local phi = (i - 1) * math.pi / 6
						local rr = HW + 0.3
						roses[i].CFrame = F * CFrame.new(rr * math.cos(phi), LEG + rr * math.sin(phi), -0.2)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(start + UP * 9, "PERMESSO, PERMESSO...", cR, 0.9)
				S.seq({
					{ 0.3, function()
						S.anim(1.05, function(a)
							st.pos = start:Lerp(stop, a)
							st.walk = a * 1.4 + 0.01
						end, function()
							st.walk = 0
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(stop + UP * 9, "PRIMA LEI!", cR, 0.7)
						S.warn(P, 3.2, 0.75, c)
						S.anim(0.75, function(a)
							st.bow = 1.38 * a * a
						end)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TOC!", c = cR, size = 1.3 })
						S.show("confetti", P + UP * 4, { c = cR, c2 = PINK, n = 14 })
						local n, list = S.hit(u, P, 3.2, 8 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "charm", 1.2)
						end
						S.anim(0.5, function(a)
							st.bow = 1.38 * (1 - S.ease.back(a))
						end)
					end },
					{ 2.75, function()
						S.show("sparkle", P + UP * 5, { c = PINK, n = 8 })
						S.say(P + UP * 6, "CHE CAVALIERE...", PINK, 0.8)
					end },
					{ 3.35, function()
						for i = 1, 2 do
							S.fade(legs[i], 0.4)
						end
						for i = 1, 5 do
							S.fade(segs[i], 0.4)
						end
						for i = 1, 7 do
							S.fade(roses[i], 0.4)
						end
					end },
				})
			end, "arco_rose")
		end,
	}
end
