-- GROVIGLIO DI CAVI (stella O, trap): i cavi dietro la scrivania dove si resta impigliati restano. In piu'
-- da te rimbalza via una matassa di cavi con le spine che penzolano: "SCUSATE IL DISORDINE!". Atterra sul
-- nemico (il cerchio e' l'avviso) e gli si avvolge attorno a spirale, dai piedi alla pancia: "AGGROVIGLIATO!".
-- Poi spunta una spina in cima, qualcuno la tira, "TIRO QUESTA...", e il groviglio si srotola di colpo
-- facendolo girare come una trottola: "SROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 32)
	local GREY = Color3.fromRGB(80, 82, 88)
	local PLUG = Color3.fromRGB(235, 235, 235)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or BLACK
			local c2 = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local L = 3.8
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = c1, mat = "Fabric", life = 1.2 })
				local N = 14
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = (i % 2 == 0) and c2 or c1, transp = 1, life = L })
				end
				local plug = S.part({ size = Vector3.new(0.8, 0.5, 1.2), color = PLUG, transp = 1, life = L })
				local st = { shown = 0, top = N, r = 3.2, spin = 0, rate = 1 }
				local function pt(i)
					local a = st.spin + i * 0.95
					return P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (0.4 + i * 0.27)
				end
				S.loop(function(dt)
					if not segs[1].Parent then
						return false
					end
					st.spin = st.spin + dt * st.rate
					for i = 1, N do
						local s = segs[i]
						if i <= st.shown and i <= st.top then
							local a, b = pt(i - 1), pt(i)
							s.Transparency = 0
							s.Size = Vector3.new(0.35, 0.35, (b - a).Magnitude + 0.2)
							s.CFrame = CFrame.lookAt((a + b) / 2, b)
						else
							s.Transparency = 1
						end
					end
					if plug.Transparency < 1 then
						local tip = pt(math.min(st.top, N))
						plug.CFrame = CFrame.lookAt(tip + UP * 0.8, tip + UP * 3)
					end
					return S.alive(rec)
				end, L)
				-- la matassa rimbalza fino al nemico
				local O = S.ground(G.pos(u)) + UP * 1.3
				S.say(ball, "SCUSATE IL DISORDINE!", c2, 0.8)
				S.fly(ball, O, P + UP * 4, 0.35, 3, function()
					S.fly(ball, P + UP * 4, P + UP * 1.3, 0.3, 3)
				end, 2)
				S.warn(P, 3.5, 0.75, c)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(ball)
						S.anim(0.35, function(a)
							st.shown = math.floor(N * a + 0.5)
						end)
						S.anim(0.6, function(a)
							st.r = 3.2 - 1.8 * S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "AGGROVIGLIATO!", c = c2, size = 1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						plug.Transparency = 0
						S.say(plug, "TIRO QUESTA...", PLUG, 0.7)
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.rate = 25
						S.anim(0.5, function(a)
							st.top = math.floor(N * (1 - a) + 0.5)
							st.r = 1.4 + 2 * a
						end)
						S.fly(plug, plug.Position, P + UP * 9, 0.4, 0, function()
							S.fade(plug, 0.3)
						end)
						S.show("label", P + UP * 7, { tx = "SROTOLATO!", c = c, size = 1.2 })
						S.show("ring", P + UP * 1, { c = c2, r = 5 })
						S.hit(u, P, 4.5, 10 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.say(P + UP * 6, "COME UNA TROTTOLA!", c2, 0.7)
					end },
				})
			end, "groviglio_cavi")
		end,
	}
end
