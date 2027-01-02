-- PISTOLA PER SILICONE (stella N, beam): il cordone bianco che appiccica resta. Al primo colpo e poi uno si'
-- e uno no la pistola si INTASA: accanto a te compare la cartuccia gigante, "SI E' INTASATA...", lo
-- stantuffo spinge, spinge, e la cartuccia si gonfia tremando come un palloncino ("NNNGH!"). Sotto il
-- nemico si accende il cerchio e "PLOFF!": un BLOB di silicone gli piomba addosso e si allarga in una
-- cupola bianca che lo sigilla lento e appiccicato. Poi la cupola si sgonfia con un "PFFFT!" e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local BLUE = Color3.fromRGB(50, 110, 210)
	local GREY = Color3.fromRGB(150, 155, 165)

	local function clog(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.siliconeT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local me = G.pos(u)
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local T = me + side * 2.5 + UP * 3.5
		local st = { swell = 0, shake = 0, push = 0 }
		-- la cartuccia: tubo bianco, tappo blu, beccuccio, stantuffo
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.6, 1.6), color = cW, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = cB, life = L })
		local nozzle = S.part({ size = Vector3.new(0.5, 0.5, 2), color = cW, life = L })
		local rod = S.part({ size = Vector3.new(0.3, 0.3, 3), color = GREY, mat = "Metal", life = L })
		S.loop(function(dt, t)
			if not tube.Parent then
				return false
			end
			local jig = side * (math.sin(t * 60) * 0.15 * st.shake) + UP * (math.cos(t * 47) * 0.1 * st.shake)
			local f = CFrame.lookAt(T + jig, T + jig + d)
			local r = 1.6 + st.swell
			tube.Size = Vector3.new(4 - st.swell * 0.4, r, r)
			tube.CFrame = f * CFrame.Angles(0, math.pi / 2, 0)
			cap.CFrame = f * CFrame.new(0, 0, 2.1) * CFrame.Angles(0, math.pi / 2, 0)
			nozzle.CFrame = f * CFrame.new(0, 0, -3) * CFrame.Angles(0.12, 0, 0)
			rod.CFrame = f * CFrame.new(0, 0, 3.6 - st.push)
			return true
		end, L)
		S.say(tube, "SI E' INTASATA...", cB, 0.7)
		S.warn(P, 4, 1.3, c)
		S.anim(0.8, function(a)
			st.swell = 1.6 * a
			st.push = 1.2 * a
			st.shake = a
		end)
		G.after(0.45, function()
			if tube.Parent then
				S.say(tube, "NNNGH!", cB, 0.4)
			end
		end, "silicone spinge")
		-- PLOFF: il blob parte
		local blob
		G.after(0.85, function()
			if not (u.alive and tube.Parent) then
				return
			end
			st.swell = 0
			st.shake = 0
			S.show("label", T + UP * 2, { tx = "PLOFF!", c = cB, size = 1 })
			S.fx("muzzle", { c = cW, pos = T + d * 3.5 })
			blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cW, life = L - 0.85 })
			S.fly(blob, T + d * 3.5, P + UP * 1.5, 0.45, 6, function()
				if not (u.alive and blob.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SIGILLATO!", c = cB, size = 1.1 })
				S.fx("pop", { c = cW, pos = P + UP, r = 4 })
				local _, list = S.hit(u, P, 4, 7 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 2, 1, u)
				end
				S.anim(0.25, function(a)
					if blob.Parent then
						local s = 2.6 + 5.4 * S.ease.back(a)
						blob.Size = Vector3.new(s, s * 0.8, s)
						blob.CFrame = CFrame.new(P + UP * (s * 0.15))
						blob.Transparency = 0.25 * a
					end
				end)
			end)
		end, "silicone ploff")
		-- la cupola trema e si sgonfia
		G.after(1.9, function()
			if blob and blob.Parent and u.alive then
				S.warn(P, 4.5, 0.6, c)
				S.say(P + UP * 7, "PFFF...", cB, 0.5)
			end
		end, "silicone sgonfia")
		G.after(2.5, function()
			S.fade(tube, 0.4)
			S.fade(cap, 0.4)
			S.fade(nozzle, 0.4)
			S.fade(rod, 0.4)
			if not (blob and blob.Parent and u.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "PFFFT!", c = cB, size = 1.2 })
			S.show("smoke", P + UP * 2, { c = cW, n = 6, r = 4 })
			S.hit(u, P, 4.5, 4 * k, { knock = 20, up = 12, fx = item.fx, bag = bag })
			local s0 = blob.Size
			S.anim(0.4, function(a)
				if blob.Parent then
					blob.Size = s0 * (1 - 0.85 * a)
					blob.CFrame = CFrame.new(P + UP * (0.5 + 4 * a))
				end
			end)
			S.fade(blob, 0.5)
		end, "silicone pffft")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.siliconeT or 0) then
				return
			end
			clog(ps, item, w)
		end,
	}
end
