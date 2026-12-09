-- MASCOTTE (stella S, transform): diventi la mascotte grossa e pelosa come sempre. In piu' tiri fuori il
-- CANNONE SPARA-MAGLIETTE dei giorni di festa: "MAGLIETTE GRATIS!". Due magliette arrotolate volano ad arco
-- sul nemico (ogni cerchio avvisa dove cadono), "PUF!", "PUF!". Poi carichi la TAGLIA XXL: il cannone si
-- gonfia e trema, "POMPF!", e la maglia gigante si spiega in volo come una vela e si porta via il nemico.
-- La mascotte saluta il pubblico con le manone: "UN APPLAUSO ALLA MASCOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TUBE = Color3.fromRGB(70, 90, 200)
	local SHIRT = Color3.fromRGB(255, 210, 40)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SHIRT
		local cT = item.colors[2] or TUBE
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.4, 1.4), color = cT, mat = "SmoothPlastic", life = L })
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = cS, life = L })
		local st = { puff = 1, kick = 0 }
		S.loop(function(dt, t)
			if not (tube.Parent and u.alive) then
				return false
			end
			local o = G.pos(u) + side * 2.2 + UP * 1.2 - d * st.kick
			local s = st.puff
			local sh = (s > 1.05) and math.sin(t * 50) * 0.08 or 0
			local cf = CFrame.lookAt(o, o + d + UP * 0.35) * CFrame.new(sh, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			tube.Size = Vector3.new(3.4, 1.4 * s, 1.4 * s)
			tube.CFrame = cf
			mouth.Size = Vector3.new(0.4, 1.8 * s, 1.8 * s)
			mouth.CFrame = cf * CFrame.new(-1.8, 0, 0)
			return true
		end, L)
		S.say(u.model, "MAGLIETTE GRATIS!", cS, 0.8)
		local function shot(target, dmg)
			local from = G.pos(u) + side * 2.2 + UP * 1.8 + d * 1.8
			local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.8, 0.8), color = cS, life = 1 })
			S.show("smoke", from, { c = Color3.fromRGB(235, 235, 235), n = 3 })
			st.kick = 0.6
			S.anim(0.2, function(a)
				st.kick = 0.6 * (1 - a)
			end)
			S.fly(roll, from, target + UP * 0.5, 0.45, 5, function()
				if not u.alive then
					return
				end
				S.show("label", target + UP * 3, { tx = "PUF!", c = cS, size = 0.9 })
				S.fx("pop", { c = cS, pos = target, r = 3 })
				S.hit(u, target, 3, dmg, { knock = 8, fx = item.fx, bag = bag })
				S.remove(roll, 0.1)
			end, 2)
		end
		local P2 = P
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.3, function()
				shot(P, 4 * k)
			end },
			{ 0.45, function()
				P2 = S.ground(e.alive and G.pos(e) or P)
				S.warn(P2, 3, 0.75, c)
			end },
			{ 0.75, function()
				shot(P2, 4 * k)
			end },
			{ 1.25, function()
				S.show("meter", G.pos(u) + UP * 5, { tx = "TAGLIA XXL", c = cS, dur = 0.8 })
				S.anim(0.8, function(a)
					st.puff = 1 + 0.7 * a
				end)
				st.P3 = S.ground(e.alive and G.pos(e) or P2)
				S.warn(st.P3, 4, 0.85, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.puff = 1
				S.show("label", G.pos(u) + UP * 5, { tx = "POMPF!", c = cT, size = 1.2 })
				local O = G.pos(u) + d * 2.5 + UP * 2
				local P3 = st.P3
				local dd = G.flatDir(O, P3)
				if dd.Magnitude < 0.1 then
					dd = d
				end
				local E = P3 + dd * 9 + UP * 2
				local torso = S.part({ size = Vector3.new(1, 1, 0.2), color = cS, mat = "Fabric", life = 1.2 })
				local slL = S.part({ size = Vector3.new(1, 1, 0.2), color = cS, mat = "Fabric", life = 1.2 })
				local slR = S.part({ size = Vector3.new(1, 1, 0.2), color = cS, mat = "Fabric", life = 1.2 })
				local seen = {}
				local prev = O
				S.anim(0.6, function(a)
					local p = O:Lerp(E, a)
					local w = 0.5 + 0.5 * S.ease.out(math.min(1, a * 2.5))
					local f = S.face(p, dd)
					torso.Size = Vector3.new(6 * w, 5 * w, 0.2)
					torso.CFrame = f
					slL.Size = Vector3.new(2.4 * w, 2 * w, 0.2)
					slR.Size = slL.Size
					slL.CFrame = f * CFrame.new(-4.1 * w, 1.4 * w, 0) * CFrame.Angles(0, 0, 0.5)
					slR.CFrame = f * CFrame.new(4.1 * w, 1.4 * w, 0) * CFrame.Angles(0, 0, -0.5)
					S.sweep(u, prev, p, 3.5, 9 * k, { knock = 34, up = 8, fx = item.fx, bag = bag }, seen)
					prev = p
				end, function()
					S.fade(torso, 0.3)
					S.fade(slL, 0.3)
					S.fade(slR, 0.3)
				end)
			end },
			{ 2.8, function()
				if u.alive then
					S.say(u.model, "UN APPLAUSO ALLA MASCOTTE!", cT, 0.8)
					S.show("confetti", G.pos(u) + UP * 4, { c = cS, c2 = cT, n = 10 })
				end
				S.fade(tube, 0.3)
				S.fade(mouth, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "mascotte")
		end,
	}
end
