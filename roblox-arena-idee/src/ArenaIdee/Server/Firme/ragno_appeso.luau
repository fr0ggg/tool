-- RAGNO APPESO (stella L, strike): il ragnone scende dal filo, ma oggi gioca allo YO-YO. Sopra il nemico
-- si srotola il filo d'argento e il ragno, a testa in giu', scende di botto e risale come un elastico:
-- "BOING!" e "BOING!" (ogni volta prima si accende il cerchio dove arriva, e lui lo insegue). Al terzo
-- salto resta giu' e gli gira attorno alle caviglie, "GIRA GIRA!", avvolgendogliele nel filo: "IMPACCHETTATO!".
-- Poi si arrampica su a tutta velocita' salutando con quattro zampe: "CIAO DA LASSU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(235, 235, 250)
	local PURPLE = Color3.fromRGB(150, 70, 200)
	local TOP = 16

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cV = item.colors[2] or PURPLE
			local c = G.fxColor(item.fx, cV)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local L = 3.8
			local ok, spider = pcall(S.model, item, { height = 2.4 * sz })
			if not ok then
				spider = nil
			end
			local body
			if not spider then
				body = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 2) * sz, color = item.colors[1] or Color3.fromRGB(30, 30, 35), life = L })
			else
				S.remove(spider, L)
			end
			local silk = S.part({ size = Vector3.new(0.12, 1, 0.12), color = item.colors[3] or SILK, neon = true, life = L })
			local rings = {}
			for i = 1, 2 do
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.1, 0.1), color = SILK, transp = 1, life = L })
			end
			local e = S.enemy(u, 60)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
			local st = { pos = P + UP * TOP, anchor = P + UP * (TOP + 2), spin = 0 }
			S.loop(function(dt, t)
				if not silk.Parent then
					return false
				end
				local cf = CFrame.new(st.pos) * CFrame.Angles(math.pi, st.spin, 0)
				if spider and spider.Parent then
					S.place(spider, cf)
				elseif body and body.Parent then
					body.CFrame = cf
				end
				local a, b = st.anchor, st.pos + UP * 1.2 * sz
				silk.Size = Vector3.new(0.12, math.max(0.2, (a - b).Magnitude), 0.12)
				silk.CFrame = CFrame.new((a + b) / 2)
				return true
			end, L)
			local function bounce(when, n)
				G.after(when, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t2 = S.enemy(u, 60)
					if t2 then
						P = S.ground(G.pos(t2))
					end
					local p0 = st.pos
					st.anchor = P + UP * (TOP + 2)
					S.warn(P, 3.6, 0.6, c)
					S.anim(0.3, function(a)
						st.pos = p0:Lerp(P + UP * (TOP - 4), a)
					end)
					G.after(0.3, function()
						local p1 = st.pos
						S.anim(0.3, function(a)
							st.pos = p1:Lerp(P + UP * 1.6, a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							if n < 3 then
								S.show("label", P + UP * 6, { tx = "BOING!", c = cV, size = 0.9 + n * 0.2 })
								S.hit(u, P, 3.6, 4 * k, { knock = 6, fx = item.fx, bag = rec })
								local p2 = st.pos
								S.anim(0.3, function(a)
									st.pos = p2:Lerp(P + UP * (TOP - 4), S.ease.out(a))
								end)
							else
								S.say(P + UP * 5, "GIRA GIRA!", cV, 0.6)
								S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
							end
						end)
					end, "ragno giu")
				end, "ragno salto")
			end
			bounce(0.2, 1)
			bounce(1.1, 2)
			bounce(2.0, 3)
			S.seq({
				{ 2.65, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local c0 = P
					S.anim(0.6, function(a)
						local ang = a * math.pi * 4
						st.pos = c0 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2 + UP * 1.6
						st.spin = ang
						for i = 1, 2 do
							local r = rings[i]
							if r.Parent and a > i * 0.35 then
								r.Transparency = 0.1
								r.Size = Vector3.new(0.3, 3.4, 3.4)
								r.CFrame = CFrame.new(c0 + UP * (0.5 + i * 0.7)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end
					end)
					S.warn(P, 3.4, 0.6, c)
				end },
				{ 3.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "IMPACCHETTATO!", c = SILK, size = 1.2 })
					local _, list = S.hit(u, P, 3.4, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.4, 1, u)
					end
					S.say(P + UP * 8, "CIAO DA LASSU'!", cV, 0.6)
					local p0 = st.pos
					st.anchor = P + UP * (TOP + 2)
					S.anim(0.4, function(a)
						st.pos = p0:Lerp(P + UP * TOP, a)
					end)
				end },
				{ 3.5, function()
					S.fade(silk, 0.2)
					for i = 1, 2 do
						S.fade(rings[i], 0.3)
					end
					if spider and spider.Parent then
						S.fade(spider, 0.2)
					end
				end },
			})
		end,
	}
end
