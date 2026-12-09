-- FUMAROLA (stella K, trappola): i buchi che sbuffano zolfo restano. In piu' accanto al nemico si apre una
-- bocca fumante tra i cristalli gialli che fa "PFF... PFF..." e soffia ANELLI DI FUMO perfetti, come al
-- gioco del lancio degli anelli. I primi due gli cadono attorno, "POF!" (ognuno col suo cerchio). Il terzo,
-- grande grande, scende sopra di lui e si stringe come un lazo: "CENTRO!", lo blocca e lo fa tossire.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(235, 215, 70)
	local GREY = Color3.fromRGB(200, 200, 190)
	local ROCK = Color3.fromRGB(90, 85, 80)
	local NB = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, cY)
			local L = 3.4
			local st = { P = nil, V = nil }
			local vent, cr1, cr2

			-- un anello di sbuffi: vola dalla bocca a sopra il nemico, poi scende e (se stretto) si chiude
			local function ring(n, big, onLand)
				if not (S.alive(rec) and u.alive and st.P) then
					return
				end
				local balls = {}
				local r0 = big and 1.4 or 1
				for i = 1, NB do
					local s = big and 1.1 or 0.8
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cG, transp = 0.25, life = 1.6 })
				end
				local from = st.V + UP * 1.5
				local top = st.P + UP * 6
				local function place(center, r, spin)
					for i = 1, NB do
						local a = spin + i * (math.pi * 2 / NB)
						if balls[i].Parent then
							balls[i].CFrame = CFrame.new(center + Vector3.new(math.cos(a), 0, math.sin(a)) * r)
						end
					end
				end
				S.say(vent, "PFF!", cY, 0.4)
				S.anim(0.4, function(a)
					place(from:Lerp(top, a) + UP * (3 * a * (1 - a)), r0 + (big and 2.2 or 1.6) * a, a * 3)
				end, function()
					local rTop = r0 + (big and 2.2 or 1.6)
					S.anim(0.25, function(a)
						local r = big and (rTop - (rTop - 0.9) * a * a) or rTop
						place(top:Lerp(st.P + UP * (big and 1.6 or 0.6), a * a), r, 1.2 + a * 2)
					end, function()
						if onLand then
							onLand()
						end
						for i = 1, NB do
							S.fade(balls[i], big and 0.6 or 0.3)
						end
					end)
				end)
			end

			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P = P
					st.V = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 5)
					vent = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = ROCK, mat = "Slate", life = L,
						cf = CFrame.new(st.V + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
					cr1 = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.4, 0.8), color = cY, neon = true, life = L,
						cf = CFrame.new(st.V + Vector3.new(1.4, 0.6, 0.4)) })
					cr2 = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1, 0.7), color = cY, neon = true, life = L,
						cf = CFrame.new(st.V + Vector3.new(-1.2, 0.5, -0.6)) * CFrame.Angles(0, 2, 0) })
					S.say(st.V + UP * 4, "PFF... PFF...", cY, 0.8)
					S.show("smoke", st.V + UP, { c = cY, n = 4, r = 1 })
					S.warn(P, 3, 0.7, c)
				end },
				{ 0.3, function()
					ring(1, false, function()
						S.show("label", st.P + UP * 5, { tx = "POF!", c = cG, size = 0.9 })
						S.hit(u, st.P, 3, 3 * k, { fx = item.fx, bag = rec })
					end)
				end },
				{ 0.85, function()
					if st.P then
						S.warn(st.P, 3, 0.6, c)
					end
				end },
				{ 0.8, function()
					ring(2, false, function()
						S.show("label", st.P + UP * 5.5, { tx = "POF!", c = cG, size = 1 })
						S.hit(u, st.P, 3, 4 * k, { fx = item.fx, bag = rec })
					end)
				end },
				{ 1.4, function()
					if not st.P then
						return
					end
					S.say(st.V + UP * 4.5, "ORA IL GRANDE!", cY, 0.7)
					S.warn(st.P, 3.6, 0.85, Color3.fromRGB(255, 150, 40))
				end },
				{ 1.6, function()
					ring(3, true, function()
						S.show("label", st.P + UP * 6, { tx = "CENTRO!", c = cY, size = 1.4 })
						S.fx("poof", { c = cY, pos = st.P + UP, r = 3 })
						S.hit(u, st.P, 3.6, 7 * k, { stun = 1, knock = 4, fx = item.fx, bag = rec })
						S.say(st.P + UP * 7, "COF COF!", cG, 0.6)
					end)
				end },
				{ 2.9, function()
					if vent then
						S.fade(vent, 0.4)
						S.fade(cr1, 0.4)
						S.fade(cr2, 0.4)
					end
				end },
			})
		end,
	}
end
