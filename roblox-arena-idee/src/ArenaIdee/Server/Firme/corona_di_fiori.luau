-- CORONA DI FIORI (stella S, trap): la ghirlanda che mette radici attorno ai nemici resta. In piu' una
-- coroncina gigante gli cade attorno e diventa un OROLOGIO DI FIORI: dodici boccioli al posto delle ore e
-- due lancette di stelo verde che girano a tutta velocita', "TIC TAC TIC TAC!", come se il tempo volasse
-- (il cerchio e' l'avviso). Le lancette rallentano e si fermano insieme sulle dodici: "MEZZOGIORNO!", e
-- tutti i boccioli sbocciano di colpo in un'esplosione di petali che lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 130, 180)
	local YELLOW = Color3.fromRGB(250, 220, 70)
	local LEAF = Color3.fromRGB(80, 170, 70)
	local N, RR = 12, 5.2

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cP = item.colors[1] or PINK
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local buds, hands = {}, {}
				for i = 1, N do
					buds[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LEAF, life = L })
				end
				hands[1] = S.part({ size = Vector3.new(0.5, 0.3, 4.4), color = LEAF, life = L })
				hands[2] = S.part({ size = Vector3.new(0.7, 0.35, 3), color = LEAF:Lerp(Color3.new(0, 0, 0), 0.3), life = L })
				local pin = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cY, life = L })
				local face = CFrame.lookAt(P + UP * 0.35, P + UP * 0.35 + d)
				-- drop = caduta dal cielo, m/h = angoli delle lancette, bloom = sboccio
				local st = { drop = 12, m = 0, h = 0, bloom = 0 }
				S.loop(function(dt, t)
					if not pin.Parent then
						return false
					end
					local base = CFrame.new(UP * st.drop) * face
					for i = 1, N do
						local a = i * 2 * math.pi / N
						local s = 1 + 1.4 * st.bloom
						buds[i].Size = Vector3.new(s, s, s)
						local wob = math.sin(t * 8 + i) * 0.1
						buds[i].CFrame = base * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0.3 + wob + st.bloom * 0.6, -RR)
					end
					hands[1].CFrame = base * CFrame.Angles(0, -st.m, 0) * CFrame.new(0, 0.1, -2.2)
					hands[2].CFrame = base * CFrame.Angles(0, -st.h, 0) * CFrame.new(0, 0.25, -1.5)
					pin.CFrame = base * CFrame.new(0, 0.4, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.drop = 12 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 4 })
				end)
				S.warn(P, RR, 0.9, c)
				S.seq({
					{ 0.4, function()
						S.say(P + UP * 6, "TIC TAC TIC TAC!", LEAF, 0.9)
						S.anim(1.8, function(a)
							local s = S.ease.out(a)
							st.m = s * math.pi * 24
							st.h = s * math.pi * 2
						end)
					end },
					{ 0.9, function()
						if S.alive(rec) and u.alive then
							S.show("glyphs", P + UP * 2, { tx = "~", c = LEAF, mode = "orbit", r = 4, n = 8, dur = 1 })
							S.hit(u, P, RR, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						end
					end },
					{ 1.6, function()
						S.warn(P, RR, 0.7, c)
						S.say(P + UP * 6, "QUASI...", cY, 0.6)
					end },
					{ 2.3, function()
						for i = 1, N do
							buds[i].Color = (i % 2 == 0) and cY or cP
						end
						S.anim(0.25, function(a)
							st.bloom = S.ease.back(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "MEZZOGIORNO!", c = cY, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cP, n = 18 })
						S.hit(u, P, RR, 9 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, N do
							S.fade(buds[i], 0.4)
						end
						S.fade(hands[1], 0.4)
						S.fade(hands[2], 0.4)
						S.fade(pin, 0.4)
					end },
				})
			end, "corona_di_fiori")
		end,
	}
end
