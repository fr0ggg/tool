-- LANCIACALZINI (stella I, shoot): i calzini a parabola restano. Al primo colpo e poi ogni terzo parte
-- un CALZINONE GIGANTE che atterra in piedi accanto al nemico ("PLOF!"). Dalla sua bocca escono due nastri
-- di puzza verde ondeggianti che vanno ad agganciare il naso del nemico: "SNIFF?"... e lo tirano verso il
-- calzino ("SNIFF SNIFF!"). Il calzino si gonfia, a terra si accende il cerchio e poi "PUZZONE!": uno
-- sbuffo verde che lo sbalza in aria tutto stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 238, 225)
	local OLIVE = Color3.fromRGB(130, 140, 60)
	local STINK = Color3.fromRGB(140, 220, 70)
	local NB = 6

	local function stink(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, STINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 4.5)
		local leg = S.part({ size = Vector3.new(1.8, 3.4, 1.8), color = item.colors[1] or WHITE, mat = "Fabric", life = 3.2 })
		local band = S.part({ size = Vector3.new(1.9, 0.5, 1.9), color = item.colors[2] or OLIVE, mat = "Fabric", life = 3.2 })
		local foot = S.part({ size = Vector3.new(1.8, 1.4, 3), color = item.colors[1] or WHITE, mat = "Fabric", life = 3.2 })
		local st = { pos = G.pos(u) + UP * 2, sc = 1, rot = 0 }
		local function draw()
			local cf = S.face(st.pos, -side) * CFrame.Angles(st.rot, 0, 0)
			leg.Size = Vector3.new(1.8 * st.sc, 3.4, 1.8 * st.sc)
			leg.CFrame = cf * CFrame.new(0, 2.4, 0)
			band.CFrame = cf * CFrame.new(0, 3.8, 0)
			foot.CFrame = cf * CFrame.new(0, 0.7, -0.6)
		end
		draw()
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(Q, a) + UP * (9 * 4 * a * (1 - a))
			st.rot = (1 - a) * math.pi * 4
			draw()
		end, function()
			if not u.alive then
				return
			end
			S.show("label", Q + UP * 5, { tx = "PLOF!", c = WHITE, size = 0.9 })
			S.fx("thud", { pos = Q, r = 2 })
		end)
		-- due nastri di puzza fatti di palline verdi
		local blobs = {}
		for i = 1, NB * 2 do
			blobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, transp = 1, life = 2.4 })
		end
		local mouth = Q + UP * 4.2
		local function ribbons(len, t)
			local nose = S.ground(G.pos(e)) + UP * 4
			for r = 0, 1 do
				for j = 1, NB do
					local f = j / NB * len
					local p = mouth:Lerp(nose, f)
					local wob = math.sin(t * 9 + j * 1.3 + r * math.pi) * 0.9 * (1 - f * 0.5)
					local b = blobs[r * NB + j]
					if b.Parent then
						b.Transparency = 0.25
						b.CFrame = CFrame.new(p + UP * wob + side * (r - 0.5) * 0.8)
					end
				end
			end
		end
		S.seq({
			{ 0.55, function()
				if not (u.alive and e.alive) then
					return
				end
				S.warn(P, 3, 0.6, c)
				S.say(P + UP * 6, "SNIFF?", c, 0.6)
				S.anim(0.55, function(a, dt)
					ribbons(a, a * 3)
				end)
			end },
			{ 1.15, function()
				if not (u.alive and e.alive) then
					return
				end
				S.say(P + UP * 6, "SNIFF SNIFF!", c, 0.7)
				S.hitOne(u, e, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				local pull = G.flatDir(G.pos(e), Q)
				G.knock(e, pull * 28 + UP * 8)
				S.warn(Q, 5.5, 1, c)
				S.anim(0.5, function(a)
					ribbons(1 - a, 3 + a * 2)
					st.sc = 1 + 0.6 * a
					draw()
				end, function()
					for i = 1, #blobs do
						S.remove(blobs[i])
					end
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 7, { tx = "PUZZONE!", c = c, size = 1.3 })
				S.fx("cloud", { c = c, pos = Q + UP * 2, r = 6, time = 1.4 })
				S.show("smoke", Q + UP * 1, { c = c, n = 12, r = 5 })
				local _, list = S.hit(u, Q, 5.5, 8 * k, { knock = 10, up = 26, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.4, 1, u)
				end
				S.anim(0.4, function(a)
					st.sc = 1.6 - 0.9 * a
					st.rot = -a * 1.4
					draw()
				end, function()
					S.fade(leg, 0.4)
					S.fade(band, 0.4)
					S.fade(foot, 0.4)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.calzT or -10) < 3.2 then
				return
			end
			w.calzT = G.now()
			stink(ps, item)
		end,
	}
end
