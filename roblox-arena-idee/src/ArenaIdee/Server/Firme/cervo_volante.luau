-- CERVO VOLANTE (stella H, melee): le cornate che sollevano restano. Al primo colpo e poi ogni 4, ai due
-- lati del nemico spuntano dal terreno due corna giganti da cervo volante, che scricchiolano aprendosi
-- ("CRI... CRI...") sopra il cerchio d'avviso. "SCROC!": si chiudono come una tenaglia e lo stringono,
-- poi salgono insieme e lo lanciano in alto ("SU!") prima di rientrare sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HORN = Color3.fromRGB(90, 50, 30)
	local GLOSS = Color3.fromRGB(200, 120, 60)

	local function pinch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, GLOSS)
		local dir = S.dir(u, ps.aim)
		local e = S.enemy(u, 28)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 12))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		-- ogni corno: un fusto e una punta ricurva verso il centro
		local horns = {}
		for i = 1, 2 do
			horns[i] = {
				S.part({ size = Vector3.new(0.9, 4.5, 0.9) * sz, color = item.colors[1] or HORN, mat = "SmoothPlastic", life = 2.6 }),
				S.part({ shape = "Wedge", size = Vector3.new(0.8, 0.8, 2.4) * sz, color = item.colors[2] or HORN, life = 2.6 }),
			}
		end
		local st = { rise = 0, close = 0, lift = 0 }
		local function put()
			for i = 1, 2 do
				local side = (i == 1) and 1 or -1
				local h = horns[i]
				if h[1].Parent then
					local gap = 4.2 - 2.6 * st.close
					local base = P + right * side * gap * sz + UP * (-4.5 + 6.5 * st.rise + 5 * st.lift) * sz
					local cf = CFrame.lookAt(base, base - right * side)
					h[1].CFrame = cf * CFrame.Angles(math.rad(-15 - 20 * st.close), 0, 0)
					h[2].CFrame = h[1].CFrame * CFrame.new(0, 2.3 * sz, -0.9 * sz)
				end
			end
		end
		put()
		S.warn(P, 3, 0.85, c)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
			put()
		end)
		S.say(P + UP * 5, "CRI... CRI...", c, 0.8)
		S.seq({
			-- SCROC! la tenaglia si chiude
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.close = a
					put()
				end)
				S.show("label", P + UP * 5, { tx = "SCROC!", c = c, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 6 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
			end },
			-- su insieme: lo lancia in alto
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.lift = S.ease.out(a)
					st.close = 1 - a * 0.6
					put()
				end)
				S.show("label", P + UP * 7, { tx = "SU!", c = c, size = 1.2 })
				S.hit(u, P, 3.2, 5 * k, { knock = 5, up = 55, fx = item.fx, bag = w })
			end },
			-- rientrano sotto terra
			{ 1.9, function()
				S.anim(0.5, function(a)
					st.lift = 1 - a
					st.rise = 1 - a
					put()
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			pinch(ps, item, w)
		end,
	}
end
