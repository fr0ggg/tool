-- BUCO NEL MURO (stella Q, move): fai un buco nel muro e ci passi attraverso, come sempre. In piu' ai due lati
-- del nemico spuntano due pezzi di muro, ognuno col suo buchetto. Da un buco sbuca un occhione curioso:
-- "CHI C'E'?". Poi esce una manina che gli batte sulla spalla, "TOC TOC!", e quando si gira... e' l'altro buco:
-- "DI QUA!" (lui resta tutto confuso). Alla fine le due manine escono insieme: "SPINTARELLA!" (ogni scherzo ha
-- il suo cerchio). I muretti rientrano nel pavimento salutando: "CHIUSO PER RESTAURO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(175, 172, 165)
	local HOLE = Color3.fromRGB(20, 20, 22)
	local MITT = Color3.fromRGB(255, 210, 120)

	local function peek(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WALL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local W, H, A, M = {}, {}, {}, {}
		for i = 1, 2 do
			W[i] = S.part({ size = Vector3.new(0.6, 6, 4), color = cW, mat = "Concrete", life = L })
			H[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = HOLE, life = L })
			A[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = MITT, life = L })
			M[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = MITT, mat = "Fabric", life = L })
		end
		local eye = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = Color3.new(1, 1, 1), life = L })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = HOLE, life = L })
		local st = { y = -6, ext = { 0, 0 }, eye = 1, eo = 0 }
		S.loop(function(dt, t)
			if not eye.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i * 2 - 3)
				local wp = P + side * s * 3.4 + UP * (3 + st.y)
				local inward = -side * s
				W[i].CFrame = CFrame.lookAt(wp, wp + inward) * CFrame.Angles(0, math.pi / 2, 0)
				local hp = wp + UP * 0.6 + inward * 0.32
				H[i].CFrame = CFrame.lookAt(hp, hp + inward) * CFrame.Angles(0, math.pi / 2, 0)
				local len = 0.1 + st.ext[i] * 2.4
				A[i].Size = Vector3.new(len, 0.5, 0.5)
				A[i].CFrame = CFrame.lookAt(hp + inward * len / 2, hp + inward * len) * CFrame.Angles(0, math.pi / 2, 0)
				M[i].CFrame = CFrame.new(hp + inward * (len + 0.3))
				if st.eye == i then
					local ep = hp + inward * (st.eo * 0.6 - 0.4)
					eye.CFrame = CFrame.new(ep)
					pupil.CFrame = CFrame.new(ep + (inward + side * math.sin(t * 6) * 0.5).Unit * 0.4)
				end
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.y = -6 * (1 - S.ease.out(a))
		end)
		local function poke(i, a0, a1, t)
			S.anim(t, function(a)
				st.ext[i] = a0 + (a1 - a0) * a
			end)
		end
		local function joke(tx, dmg, opts, pos)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = tx, c = c, size = 1 })
			-- il colpo parte dal lato della manina (raggio largo: arriva fino al nemico e un po' oltre)
			local _, list = S.hit(u, pos, 5.5, dmg * k, opts)
			if opts.confuse then
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", opts.confuse)
				end
			end
		end
		S.warn(P, 3.2, 1.0, c)
		S.seq({
			{ 0.35, function()
				S.anim(0.2, function(a)
					st.eo = a
				end)
				S.say(eye, "CHI C'E'?", c, 0.6)
			end },
			{ 0.85, function()
				st.eo = 0
				poke(1, 0, 1, 0.15)
			end },
			{ 1.0, function()
				joke("TOC TOC!", 3, { knock = 4, fx = item.fx, bag = bag, confuse = 1.2 }, P - side * 3)
				poke(1, 1, 0, 0.2)
				S.warn(P, 3, 0.6, c)
				st.eye = 2
				S.anim(0.2, function(a)
					st.eo = a
				end)
			end },
			{ 1.6, function()
				poke(2, 0, 1, 0.12)
				joke("DI QUA!", 3, { knock = 4, fx = item.fx, bag = bag, confuse = 1.4 }, P + side * 3)
				st.eo = 0
				S.warn(P, 3.2, 0.7, c)
			end },
			{ 1.85, function()
				poke(2, 1, 0, 0.2)
			end },
			{ 2.15, function()
				S.say(P + UP * 7, "PRONTI...", c, 0.4)
			end },
			{ 2.3, function()
				poke(1, 0, 1, 0.12)
				poke(2, 0, 1, 0.12)
				S.show("confetti", P + UP * 3, { c = MITT, c2 = cW, n = 10 })
				joke("SPINTARELLA!", 8, { knock = 28, up = 7, fx = item.fx, bag = bag }, P - d * 3)
			end },
			{ 2.8, function()
				S.say(P + UP * 7, "CHIUSO PER RESTAURO!", MITT, 0.6)
				poke(1, 1, 0, 0.3)
				poke(2, 1, 0, 0.3)
				S.anim(0.6, function(a)
					st.y = -6 * a * a
				end)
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
				peek(ps, item)
			end, "buco_nel_muro")
		end,
	}
end
