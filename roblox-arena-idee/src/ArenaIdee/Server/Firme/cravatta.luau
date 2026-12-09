-- CRAVATTA (stella R, melee): le frustate con la cravatta che confondono restano. Al primo colpo e poi ogni
-- quattro la cravatta si annoda da sola in un PAPILLON gigante... che e' proprio un FARFALLINO: sbatte le ali
-- e vola dal nemico, "FARFALLINO!". Gli svolazza tre volte attorno alla testa (lui gira confuso a guardarlo),
-- poi gli si posa davanti al naso (il cerchio e' l'avviso) e sbatte le ali cosi' forte da alzare una raffica
-- di vento: "FRRRUSH!", che lo spazza via. Il farfallino fa un inchino e vola via in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local NAVY = Color3.fromRGB(30, 40, 90)

	local function bow(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.bowT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or NAVY
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local knot = S.part({ size = Vector3.new(0.9, 1.1, 0.9), color = c2, mat = "Fabric", life = L })
		local wings, stripes = {}, {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(2.6, 2.4, 0.4), color = c1, mat = "Fabric", life = L })
			stripes[i] = S.part({ size = Vector3.new(0.5, 2.5, 0.45), color = c2, mat = "Fabric", life = L })
		end
		-- pos = centro del farfallino, look = dove guarda, flap = ampiezza del battito, rate = velocita'
		local st = { pos = u.root.Position + UP * 2, look = d, flap = 0.6, rate = 10, tilt = 0 }
		S.loop(function(dt, t)
			if not knot.Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(st.tilt, 0, 0)
			knot.CFrame = base
			local fl = math.sin(t * st.rate) * st.flap
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local hinge = base * CFrame.Angles(0, s * fl, 0)
				wings[i].CFrame = hinge * CFrame.new(s * 1.5, 0, 0)
				stripes[i].CFrame = hinge * CFrame.new(s * 2.2, 0, 0)
			end
			return true
		end, L)
		S.say(knot, "FARFALLINO!", c1, 0.7)
		local from = st.pos
		local H = UP * 5.5
		S.anim(0.55, function(a)
			st.pos = from:Lerp(P + H - d * 3.5, a) + UP * math.sin(a * math.pi * 3) * 1.2
		end)
		S.seq({
			{ 0.55, function()
				S.warn(P, 3.8, 1.45, c)
				local list = S.targets(u.team, P, 3.8)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.anim(1, function(a)
					local ang = -math.pi / 2 + a * math.pi * 6
					local off = Vector3.new(-d.Z, 0, d.X) * math.cos(ang) + d * math.sin(ang)
					st.pos = P + H + off * 3.5 + UP * math.sin(a * math.pi * 9) * 0.6
					st.look = Vector3.new(-off.Z, 0, off.X)
				end)
			end },
			{ 1.6, function()
				st.look = d
				st.rate = 30
				st.flap = 0.9
				S.say(P + UP * 8, "FRRR...", c2, 0.4)
				local p0 = st.pos
				S.anim(0.25, function(a)
					st.pos = p0:Lerp(P - d * 3 + UP * 3.5, a)
				end)
			end },
			{ 2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FRRRUSH!", c = c1, size = 1.3 })
				S.fx("cone", { c = Color3.fromRGB(235, 240, 255), dir = d, from = P - d * 3 + UP * 2, range = 10 })
				S.hit(u, P - d * 1.6, 4.2, 9 * k, { knock = 20, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				st.rate = 10
				st.flap = 0.5
				S.anim(0.2, function(a)
					st.tilt = 0.6 * math.sin(a * math.pi)
				end)
			end },
			{ 2.5, function()
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.pos = p0 + UP * 12 * a
				end)
				S.fade(knot, 0.5)
				for i = 1, 2 do
					S.fade(wings[i], 0.5)
					S.fade(stripes[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bowT or 0) then
				return
			end
			G.after(0.1, function()
				bow(ps, item, w)
			end, "cravatta")
		end,
	}
end
