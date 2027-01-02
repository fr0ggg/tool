-- ANICE STELLATO (stella P, shoot): le stelline di spezia che trapassano restano. Al primo tiro e poi ogni
-- sei, un ANICE STELLATO GIGANTE si mette in piedi sulle sue otto punte e parte a ruota verso il nemico:
-- "TOC! TOC! TOC!", ogni punta che tocca terra alza uno sbuffo. Arrivato fa un saltello, "OPLA'!", e gli
-- cade addosso piatto come un frisbee (il cerchio e' l'avviso): "PLAF!". Poi tutti i semini lucidi saltano
-- fuori dalle punte come popcorn e schizzano tutto attorno (anello d'avviso). Resta solo un "PROFUMINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(140, 80, 40)
	local DARKB = Color3.fromRGB(80, 45, 20)
	local SEED = Color3.fromRGB(190, 120, 60)
	local N = 8

	local function wheel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.aniT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BROWN
		local cD = item.colors[2] or DARKB
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u) + d * 3)
		local R = 3.6
		local L = 3.1
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.2, 2.2), color = cD, mat = "Wood", life = L })
		local pods, seeds = {}, {}
		for i = 1, N do
			pods[i] = S.part({ size = Vector3.new(1.2, 2.6, 1.5), color = cB, mat = "Wood", life = L })
			seeds[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SEED, mat = "SmoothPlastic", life = L })
		end
		local st = { pos = A + UP * R, roll = 0, tilt = 0, lastStep = 0, seedsOut = false }
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			local F = S.face(st.pos, d) * CFrame.Angles(0, 0, st.tilt * math.pi / 2) * CFrame.Angles(-st.roll, 0, 0)
			hub.CFrame = F
			for i = 1, N do
				local spoke = F * CFrame.Angles(i * 2 * math.pi / N, 0, 0)
				pods[i].CFrame = spoke * CFrame.new(0, 2.3, 0)
				if not st.seedsOut then
					seeds[i].CFrame = spoke * CFrame.new(0, 2.5, 0)
				end
			end
			return u.alive
		end, L)
		S.warn(P, 3.6, 1.55, c)
		S.say(G.pos(u) + UP * 5, "IN PIEDI!", cB, 0.5)
		S.seq({
			{ 0.2, function()
				local dist = (P - A).Magnitude
				S.anim(0.95, function(a)
					local s = dist * a
					st.pos = A + d * s + UP * R
					st.roll = s / R
					local step = math.floor(st.roll / (2 * math.pi / N))
					if step > st.lastStep then
						st.lastStep = step
						S.fx("thud", { pos = S.ground(st.pos), r = 1.5 })
						if step % 3 == 1 then
							S.show("label", st.pos + UP * 4, { tx = "TOC!", c = cB, size = 0.6 })
						end
					end
				end)
			end },
			{ 1.2, function()
				S.say(P + UP * 9, "OPLA'!", cB, 0.4)
				local from = st.pos
				S.anim(0.5, function(a)
					st.tilt = S.ease.out(a)
					st.pos = from:Lerp(P + UP * 0.8, a) + UP * (5 * math.sin(a * math.pi))
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLAF!", c = cB, size = 1.2 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 3.6, 6 * k, { stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 7, 0.6, c)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				st.seedsOut = true
				for i = 1, N do
					local s = seeds[i]
					local from = s.Position
					local out = G.flatDir(P, from)
					if out.Magnitude < 0.1 then
						out = d
					end
					S.fly(s, from, S.ground(P + out * 7.5) + UP * 0.4, 0.4, 3)
				end
				S.show("label", P + UP * 6, { tx = "POP POP POP!", c = SEED, size = 0.9 })
				S.hit(u, P, 7, 5 * k, { knock = 14, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.say(P + UP * 4, "PROFUMINO!", cB, 0.4)
				S.show("sparkle", P + UP, { c = c, n = 8 })
				S.fade(hub, 0.35)
				for i = 1, N do
					S.fade(pods[i], 0.35)
					S.fade(seeds[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.aniT or 0) then
				return
			end
			wheel(ps, item, w)
		end,
	}
end
