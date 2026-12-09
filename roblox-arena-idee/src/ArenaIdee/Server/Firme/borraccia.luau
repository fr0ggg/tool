-- BORRACCIA (stella L, shoot): gli spruzzi d'acqua fresca che spingono restano. Al primo colpo e poi ogni
-- otto, accanto al nemico si pianta una BORRACCIA gigante: "LANCIO PERFETTO?". Fa la sfida della bottiglia:
-- salta in aria, gira su se stessa una volta tonda e atterra dritta in piedi sopra di lui (il cerchio e'
-- l'avviso): "PERFETTO!", un'onda d'acqua a cerchio. Poi il tappo trema e "POP!": parte un geyser che lo lancia su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(80, 160, 230)
	local WATER = Color3.fromRGB(150, 210, 255)
	local CAP = Color3.fromRGB(240, 240, 245)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - d * 7 + side * 2)
		local L = 3
		local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 2.6, 2.6), color = cB, mat = "Glass", transp = 0.35, life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.3, 2.3), color = cW, transp = 0.2, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.4, 1.4), color = cB, mat = "Glass", transp = 0.35, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.6, 1.6), color = CAP, life = L })
		local jet = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.8, 1.8), color = cW, transp = 1, life = L })
		-- pos = punto a terra sotto la borraccia; ang = capriola; capOff = tappo che salta
		local st = { pos = Q, ang = 0, lift = 0, squash = 0, capOff = 0, jet = 0, slosh = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local sq = 1 - 0.25 * st.squash
			local f = CFrame.new(st.pos + UP * (2.5 * sq + st.lift)) * CFrame.fromAxisAngle(side, st.ang)
			body.Size = Vector3.new(5 * sq, 2.6, 2.6)
			body.CFrame = f * VERT
			water.CFrame = f * CFrame.new(0, -0.9 * sq + math.sin(t * 20) * 0.15 * st.slosh, 0) * VERT
			neck.CFrame = f * CFrame.new(0, 2.9 * sq, 0) * VERT
			cap.CFrame = f * CFrame.new(math.sin(t * 50) * 0.08 * st.slosh, 3.6 * sq + st.capOff, 0) * VERT
			if st.jet > 0 then
				local h = 12 * st.jet
				jet.Transparency = 0.25
				jet.Size = Vector3.new(h, 1.8, 1.8)
				jet.CFrame = CFrame.new(st.pos + UP * (3.6 + h / 2)) * VERT
			else
				jet.Transparency = 1
			end
			return true
		end, L)
		S.say(body, "LANCIO PERFETTO?", c, 0.8)
		st.slosh = 1
		S.warn(P, 4.5, 0.95, c)
		S.seq({
			{ 0.35, function()
				st.slosh = 0
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P, a)
					st.lift = 9 * 4 * a * (1 - a)
					st.ang = -math.pi * 2 * S.ease.inOut(a)
				end)
			end },
			{ 0.95, function()
				st.ang = 0
				st.lift = 0
				S.anim(0.3, function(a)
					st.squash = math.sin(a * math.pi)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PERFETTO!", c = c, size = 1.2 })
				S.show("ring", P + UP * 0.5, { c = c, r = 6 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.hit(u, P, 4.5, 5 * k, { knock = 16, fx = item.fx, bag = w })
			end },
			{ 1.2, function()
				st.slosh = 1.5
				S.warn(P, 3.5, 0.7, c)
				S.say(cap, "...BLUB BLUB...", cW, 0.6)
			end },
			{ 1.9, function()
				st.slosh = 0
				S.anim(0.5, function(a)
					st.capOff = 14 * S.ease.out(a)
				end)
				S.anim(0.2, function(a)
					st.jet = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "POP!", c = CAP, size = 1.2 })
				S.show("props", P + UP * 8, { mode = "ball", c = cW, c2 = CAP, n = 10, size = 0.4 })
				S.hit(u, P, 3.5, 4 * k, { knock = 4, up = 30, fx = item.fx, bag = w })
			end },
			{ 2.3, function()
				S.anim(0.3, function(a)
					st.jet = 1 - a
				end)
				S.fade(body, 0.5)
				S.fade(water, 0.5)
				S.fade(neck, 0.5)
				S.fade(cap, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 or G.now() - (w.flipT or -10) < 3.5 then
				return
			end
			w.flipT = G.now()
			play(ps, item, w)
		end,
	}
end
