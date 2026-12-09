-- IMBUTO (stella I, forza): il vortice normale resta. Al primo uso e poi ogni quarto, davanti a te si
-- sdraia un IMBUTO GIGANTE con la bocca larga verso il nemico e comincia a girare: "GLU-GLU-GLU...",
-- anelli d'aria corrono dentro di lui e tutto quello che c'e' davanti viene tirato verso la bocca.
-- Chi ci finisce dentro esce dal beccuccio stretto con un "PLOP!": spremuto, rimpicciolito per un po'
-- e sputato di lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local N = 5

	local function funnel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 120, 255))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, G.pos(e))
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local spout = O + d * 4 + UP * 3
		local mouth = O + d * 10 + UP * 3
		local catchP = S.ground(O + d * 13)
		-- dischi sempre piu' larghi dal beccuccio alla bocca (un cono a gradini)
		local discs = {}
		for i = 1, N do
			local r = (1 + i * 1.1) * sz
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, r * 2, r * 2), color = (i % 2 == 0) and c1 or c1:Lerp(Color3.new(1, 1, 1), 0.3), mat = "Metal", transp = 1, life = 3 })
		end
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.2 * sz, 1.2 * sz), color = c1, mat = "Metal", transp = 1, life = 3 })
		local st = { grow = 0, spin = 0 }
		local function draw()
			for i = 1, N do
				local p = spout:Lerp(mouth, i / N) + UP * (1 - st.grow) * -3
				discs[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin + i * 0.3, 0, 0)
				discs[i].Transparency = 1 - st.grow
			end
			local tp = spout - d * 1.5 + UP * (1 - st.grow) * -3
			tube.CFrame = CFrame.lookAt(tp, tp + d) * CFrame.Angles(0, math.pi / 2, 0)
			tube.Transparency = 1 - st.grow
		end
		draw()
		S.say(u.model, "GLU-GLU-GLU...", c, 1)
		S.warn(catchP, 5.5 * sz, 1.8, c)
		S.fx("cone", { c = c, dir = d, from = mouth, range = 16 })
		S.loop(function(dt, t)
			if not (tube.Parent and u.alive) then
				return false
			end
			st.grow = math.min(1, t / 0.35)
			st.spin = st.spin + dt * (4 + t * 6)
			draw()
			if t > 0.4 and t < 1.8 then
				-- risucchio verso la bocca dell'imbuto
				local list = S.targets(u.team, mouth + d * 8, 10 * sz)
				for i = 1, #list do
					local v = list[i].u
					local off = (mouth + d * 2) - G.pos(v)
					local fl = Vector3.new(off.X, 0, off.Z)
					if fl.Magnitude > 1 then
						G.pull(v, fl.Unit * math.min(fl.Magnitude - 1, 9 * dt))
					end
				end
				if math.floor(t * 4) ~= math.floor((t - dt) * 4) then
					S.show("ring", mouth + d * 3, { c = c, r = 3 * sz, dur = 0.4 })
				end
			end
			return t < 2.4
		end, 2.5)
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.cone(u, mouth, d, 14, 50, 2 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end },
			{ 1.8, function()
				if not (u.alive and tube.Parent) then
					return
				end
				S.show("label", spout + UP * 4, { tx = "PLOP!", c = c, size = 1.3 })
				S.fx("poof", { c = c1, pos = spout - d * 2, r = 3 })
				local _, list = S.hit(u, catchP, 5.5 * sz, 9 * k, { knock = 30, up = 18, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "shrink", 2.5, 1, u)
					S.show("label", G.pos(list[i].u) + UP * 4, { tx = "SPREMUTO!", c = c1, size = 0.9 })
				end
				S.flash(spout, c, 10)
			end },
			{ 2.2, function()
				for i = 1, N do
					S.fade(discs[i], 0.3)
				end
				S.fade(tube, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.imbT or -10) < 3 then
				return
			end
			w.imbT = G.now()
			funnel(ps, item, w)
		end,
	}
end
