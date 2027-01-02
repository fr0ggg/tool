-- TAPPO DELLA VASCA (stella N, throw): il tappo con la catenella che ti riporta il nemico vola come sempre.
-- In piu' sopra il nemico cala un TAPPO GIGANTE appeso alla sua catenella che scende dal cielo (il cerchio
-- e' l'avviso): "TAPPATO!", gli si schiaccia addosso come una ventosa. "TIRA..." la catenella si tende e
-- "SCHLUP!" lo strappa su in aria attaccato al tappo; lassu' si stacca, "PLOP!", e lui ricade con un tonfo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(60, 60, 70)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RUBBER
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local TOP = P + UP * 34
				local L = 3.4
				local plug = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 5, 5), color = cR, mat = "SmoothPlastic", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5.6, 5.6), color = cR, life = L })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = cS, mat = "Metal", life = L })
				local links = {}
				for i = 1, N do
					links[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cS, mat = "Metal", life = L })
				end
				local st = { y = 18, sq = 1, wob = 0, off = Vector3.new() }
				local VERT = CFrame.Angles(0, 0, math.pi / 2)
				S.loop(function(dt, t)
					if not plug.Parent then
						return false
					end
					local B = P + UP * st.y + st.off
					local wob = math.sin(t * 20) * 0.15 * st.wob
					plug.Size = Vector3.new(1.6 * st.sq, 5 / math.sqrt(st.sq), 5 / math.sqrt(st.sq))
					plug.CFrame = CFrame.new(B + UP * 0.8 * st.sq) * CFrame.Angles(wob, 0, 0) * VERT
					rim.CFrame = CFrame.new(B + UP * 1.6 * st.sq) * VERT
					local R = B + UP * (1.6 * st.sq + 0.6)
					ring.CFrame = CFrame.new(R) * CFrame.Angles(0, t, 0)
					for i = 1, N do
						local f = i / N
						links[i].CFrame = CFrame.new(R:Lerp(TOP, f) + Vector3.new(math.sin(t * 6 + i) * 0.3 * st.wob, 0, 0))
					end
					return true
				end, L)
				-- il tappo cala dondolando (avviso), poi si schiaccia sul nemico
				S.warn(P, 3.2, 0.75, c)
				S.say(P + UP * 9, "TAPPO!", cS, 0.6)
				S.anim(0.6, function(a)
					st.y = 18 - 12 * a
					st.wob = 1
				end)
				S.seq({
					{ 0.75, function()
						S.anim(0.1, function(a)
							st.y = 6 * (1 - a)
						end, function()
							st.sq = 0.6
							st.wob = 0
							S.anim(0.25, function(a)
								st.sq = 0.6 + 0.4 * S.ease.elastic(a)
							end)
						end)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TAPPATO!", c = cR, size = 1.1 })
						S.fx("thud", { pos = P, r = 3 })
						local _, list = S.hit(u, P, 3.2, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 0.9, 1, u)
						end
						S.warn(P, 3.2, 0.6, cS)
						S.say(links[3], "TIRA...", cS, 0.6)
						st.wob = 1
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.show("label", P + UP * 5, { tx = "SCHLUP!", c = c, size = 1.3 })
						S.fx("pop", { c = c, pos = P + UP, r = 3 })
						S.hit(u, P, 3.4, 5 * k, { knock = 0, up = 32, fx = item.fx, bag = rec })
						S.anim(0.35, function(a)
							st.y = 12 * S.ease.out(a)
						end)
					end },
					{ 1.85, function()
						S.show("label", P + UP * 16, { tx = "PLOP!", c = cS, size = 1 })
						S.warn(P, 4, 0.7, c)
						S.anim(0.6, function(a)
							st.off = Vector3.new(0, 10 * a, 0)
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "TONF!", c = cR, size = 1.1 })
						S.fx("quake", { pos = P, r = 4 })
						S.hit(u, P, 4, 4 * k, { knock = 12, stun = 0.4, fx = item.fx, bag = rec })
						S.fade(plug, 0.4)
						S.fade(rim, 0.4)
						S.fade(ring, 0.4)
						for i = 1, N do
							S.fade(links[i], 0.4)
						end
					end },
				})
			end, "tappo vasca")
		end,
	}
end
