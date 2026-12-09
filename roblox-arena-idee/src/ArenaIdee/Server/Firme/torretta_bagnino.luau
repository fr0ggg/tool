-- TORRETTA DEL BAGNINO (stella P, build): sali sulla torretta e sorvegli l'arena, come sempre. In piu' dalla
-- torretta lanci la CORDA DEI GALLEGGIANTI, quella bianca e rossa che segna dove si puo' fare il bagno:
-- vola e si stende in cerchio attorno al nemico ("ZONA BAGNO!", il cerchio e' l'avviso). "TUTTI A RIVA!":
-- la corda si stringe e lo strizza in mezzo ai galleggianti, poi i galleggianti saltano su: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				-- i colpi seguono l'altezza vera del nemico (puo' stare su un rialzo)
				local H = e and G.pos(e) or P
				local O = G.pos(u) + UP * 1
				local L = 3.9
				local buoys = {}
				for i = 1, N do
					buoys[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and cW or cR, life = L })
				end
				local rope = {}
				for i = 1, N do
					rope[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = Color3.fromRGB(240, 230, 200), mat = "Fabric", life = L })
				end
				-- fly = 0..1 dal bagnino al cerchio, r = raggio del cerchio, hop = salto dei galleggianti
				local st = { fly = 0, r = 7, hop = 0, spin = 0 }
				S.loop(function(dt, t)
					if not buoys[1].Parent then
						return false
					end
					local pts = {}
					for i = 1, N do
						local a = i * 2 * math.pi / N + st.spin
						local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (0.6 + math.sin(t * 5 + i) * 0.2 + st.hop * ((i % 2 == 0) and 1 or 0.7))
						local f = math.clamp(st.fly * 1.4 - (i - 1) * 0.04, 0, 1)
						pts[i] = O:Lerp(ring, f) + UP * math.sin(f * math.pi) * 6
						buoys[i].CFrame = CFrame.new(pts[i])
					end
					for i = 1, N do
						local a, b = pts[i], pts[(i % N) + 1]
						local len = (b - a).Magnitude
						rope[i].Size = Vector3.new(0.15, 0.15, math.max(0.1, len))
						if len > 0.05 then
							rope[i].CFrame = CFrame.lookAt((a + b) / 2, b)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(O + UP * 2, "ZONA BAGNO!", cR, 0.7)
				S.anim(0.6, function(a)
					st.fly = a
				end)
				S.warn(P, 7, 1.1, c)
				S.seq({
					{ 0.75, function()
						S.say(O + UP * 2, "TUTTI A RIVA!", cW, 0.8)
						S.show("ring", P, { c = cR, r = 7 })
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.r = 7 - 4.5 * S.ease.out(a)
							st.spin = a * 0.6
						end)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "STRIZZ!", c = cW, size = 1.1 })
						S.hit(u, H, 3.5, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.7, c)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.5, function(a)
							st.hop = math.sin(a * math.pi) * 4
							st.r = 2.5 + a * 3
						end)
						S.show("label", P + UP * 8, { tx = "BOING!", c = cR, size = 1.4 })
						S.show("confetti", P + UP * 2, { c = cR, c2 = cW, n = 12 })
						S.hit(u, H, 4, 8 * k, { knock = 12, up = 24, fx = item.fx, bag = rec })
					end },
					{ 3.3, function()
						for i = 1, N do
							S.fade(buoys[i], 0.3)
							S.fade(rope[i], 0.3)
						end
					end },
				})
			end, "torretta_bagnino")
		end,
	}
end
