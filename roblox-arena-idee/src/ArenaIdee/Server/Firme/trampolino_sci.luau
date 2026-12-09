-- TRAMPOLINO DA SCI (stella R, move): il volo dal trampolino con atterraggio sulla folla resta. Ma al
-- decollo ti scappano gli sci! "SCI IN FUGA!": scivolano da soli verso il nemico su due binari di neve
-- accesi ai suoi lati, poi all'ultimo si chiudono a forbice sotto i suoi piedi, "INCROCIATI!", e lo fanno
-- inciampare. Infine fanno un saltino insieme e gli atterrano addosso in perfetto stile: "TELEMARK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(235, 245, 255)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(40, 90, 220)
		local c2 = item.colors[2] or Color3.new(1, 1, 1)
		local c = G.fxColor(item.fx, c1)
		local O = S.ground(G.pos(u))
		local L = 3.2
		local ski, tip = {}, {}
		for i = 1, 2 do
			ski[i] = S.part({ size = Vector3.new(0.6, 0.18, 5), color = c1, life = L })
			tip[i] = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.5, 0.8), color = c2, life = L })
		end
		local st = { pos = O, d = S.dir(u, ps.aim), off = 1, yaw = 0, y = 0.2, spin = 0 }
		S.loop(function()
			if not ski[1].Parent then
				return false
			end
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local cf = S.face(st.pos + side * s * st.off + UP * st.y, st.d) * CFrame.Angles(st.spin, st.yaw * s, 0)
				ski[i].CFrame = cf
				tip[i].CFrame = cf * CFrame.new(0, 0.3, -2.8)
			end
			return true
		end, L)
		S.say(O + UP * 4, "SCI IN FUGA!", c1, 0.7)
		G.after(0.2, function()
			local e = S.enemy(u, 55)
			if not (e and u.alive) then
				for i = 1, 2 do
					S.fade(ski[i], 0.3)
					S.fade(tip[i], 0.3)
				end
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(O, P)
			if d.Magnitude < 0.1 then
				d = st.d
			end
			st.d = d
			local side = Vector3.new(-d.Z, 0, d.X)
			local len = (P - O).Magnitude
			for s = -1, 1, 2 do
				S.part({ size = Vector3.new(1, 0.1, math.max(1, len)), color = SNOW, neon = true, transp = 0.3,
					cf = S.face((O + P) / 2 + side * s * 2.5 + UP * 0.1, d), life = 1.3 })
			end
			S.warn(P, 3.2, 1.2, c)
			S.anim(1.2, function(a)
				st.pos = O:Lerp(P, a)
				st.off = (a < 0.7) and 2.5 or 2.5 * (1 - (a - 0.7) / 0.3)
				st.yaw = (a < 0.7) and 0 or math.rad(28) * (a - 0.7) / 0.3
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "INCROCIATI!", c = c1, size = 1 })
				S.hit(u, P, 3.2, 5 * k, { knock = 4, up = 6, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 3.6, 0.7, c)
				S.anim(0.7, function(a)
					st.y = 0.2 + 9 * 4 * a * (1 - a)
					st.yaw = math.rad(28) * (1 - a)
					st.off = 0.6 * a
					st.spin = a * math.pi * 2
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TELEMARK!", c = c2, size = 1.3 })
					S.show("smoke", P + UP, { c = SNOW, n = 6 })
					S.fx("quake", { pos = P, r = 5 })
					S.hit(u, P, 3.6, 8 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
					G.after(0.5, function()
						for i = 1, 2 do
							S.fade(ski[i], 0.35)
							S.fade(tip[i], 0.35)
						end
					end, "sci via")
				end)
			end)
		end, "trampolino_sci mira")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			go(ps, item)
		end,
	}
end
