-- SMERIGLIATRICE (stella I, shoot): la fontana di scintille resta. Al primo colpo e poi ogni quattro
-- il disco si stacca, "SI E' STACCATO IL DISCO!", e vola a piantarsi in piedi sul nemico (cerchio
-- d'avviso). Li' gira come una girandola da festa e spruzza scintille a spirale: tre vampate, "FRIIIZZ!".
-- Poi saltella in alto e ricade di taglio con uno scoppio di fuochi d'artificio: "PAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPARK = Color3.fromRGB(255, 190, 60)
	local DISC = Color3.fromRGB(110, 110, 120)
	local NS = 8

	local function wheel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cD = item.colors[1] or DISC
		local cS = G.fxColor(item.fx, SPARK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local R = 1.8 * sz
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cD, mat = "Metal", life = 3.2 })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.8, 0.8), color = item.colors[2] or Color3.fromRGB(30, 30, 35), life = 3.2 })
		local stake = S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = Color3.fromRGB(140, 100, 60), mat = "Wood", life = 3.2, transp = 1 })
		local sp = {}
		for i = 1, NS do
			sp[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cS, neon = true, transp = 1, life = 3.2 })
		end
		local st = { c = G.pos(u) + UP * 1.5, spin = 0, rate = 10, spray = false }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local cf = CFrame.lookAt(st.c, st.c + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
			disc.CFrame = cf
			hub.CFrame = cf
			stake.CFrame = CFrame.new(st.c - UP * (R + 0.6))
			for i = 1, NS do
				if st.spray then
					local a = st.spin * 0.5 + i * (math.pi * 2 / NS)
					local rr = R + ((t * 7 + i * 0.6) % 4)
					sp[i].Transparency = 0
					sp[i].CFrame = CFrame.new(st.c + Vector3.new(math.cos(a), 0, math.sin(a)) * rr - UP * (rr - R) * 0.4)
				else
					sp[i].Transparency = 1
				end
			end
			return true
		end, 3.2)
		S.say(u.model, "SI E' STACCATO IL DISCO!", cS, 0.8)
		S.warn(P, 5.5, 1, cS)
		local C = P + UP * (R + 0.8)
		S.anim(0.45, function(a)
			st.c = (G.pos(u) + UP * 1.5):Lerp(C, a) + UP * (16 * a * (1 - a))
		end, function()
			stake.Transparency = 0
			st.rate = 30
			st.spray = true
			S.fx("thud", { pos = P, r = 2 })
		end)
		local function burst(i)
			G.after(1 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				S.show("sparkle", C, { c = cS, n = 10 })
				if i == 1 then
					S.show("label", C + UP * 4, { tx = "FRIIIZZ!", c = cS, size = 1.1 })
				end
				S.hit(u, P, 5.5, 3 * k, { knock = 4, fx = item.fx, bag = w })
			end, "smerigliatrice vampata")
		end
		for i = 1, 3 do
			burst(i)
		end
		S.seq({
			{ 1.9, function()
				st.spray = false
				stake.Transparency = 1
				S.warn(P, 6, 0.6, cS)
				S.anim(0.6, function(a)
					st.c = C + UP * (9 * math.sin(a * math.pi))
					st.rate = 30 + a * 30
				end)
			end },
			{ 2.5, function()
				st.c = C
				for i = 1, NS do
					S.remove(sp[i])
				end
				S.fade(disc, 0.4)
				S.fade(hub, 0.4)
				S.remove(stake)
				if not u.alive then
					return
				end
				S.show("firework", P + UP * 2, { c = cS, c2 = cD, n = 5 })
				S.show("label", P + UP * 6, { tx = "PAM!", c = cS, size = 1.4 })
				S.shake(P, 0.8)
				S.hit(u, P, 6, 7 * k, { knock = 26, up = 9, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			wheel(ps, item, w)
		end,
	}
end
