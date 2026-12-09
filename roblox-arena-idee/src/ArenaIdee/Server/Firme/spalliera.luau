-- SPALLIERA (stella K, buff): l'allenamento che fa saltare altissimo resta. In piu' alle spalle del nemico
-- spunta da terra una spalliera di legno, "ALLA SPALLIERA!", che si inclina all'indietro come uno scivolo
-- al contrario. Poi "PIOLI A RULLO!": tutti i pioli cominciano a girare come rulli, "RRRRR...", e lui viene
-- tirato su per la rampa, "SU!", "SU!" (il cerchio avvisa), finche' in cima viene sparato via: "E VIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 115)
	local DARK = Color3.fromRGB(150, 105, 60)
	local GREEN = Color3.fromRGB(110, 220, 120)
	local NR = 6

	local function spalliera(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, GREEN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Bp = P + d * 1.8
		local hinge = S.face(Bp, d)
		local L = 3
		local posts, rungs, stripes = {}, {}, {}
		for sx = 1, 2 do
			posts[sx] = S.part({ size = Vector3.new(0.45, 7, 0.45), color = cD, mat = "Wood", life = L })
		end
		for i = 1, NR do
			rungs[i] = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 0.4, 0.4), color = cW, mat = "Wood", life = L })
			stripes[i] = S.part({ size = Vector3.new(4.25, 0.12, 0.12), color = cD, life = L })
		end
		-- rise: quanto e' ancora sotto terra; ang: inclinazione della rampa; spin: rotazione dei pioli
		local st = { ang = 0, rise = -7.2, spin = 0, speed = 0 }
		S.loop(function(dt, t)
			if not posts[1].Parent then
				return false
			end
			st.spin = st.spin + st.speed * dt
			local base = hinge * CFrame.new(0, st.rise, 0) * CFrame.Angles(st.ang, 0, 0)
			posts[1].CFrame = base * CFrame.new(-2.1, 3.5, 0)
			posts[2].CFrame = base * CFrame.new(2.1, 3.5, 0)
			for i = 1, NR do
				local cf = base * CFrame.new(0, i * 1.05, 0) * CFrame.Angles(st.spin + i, 0, 0)
				rungs[i].CFrame = cf
				stripes[i].CFrame = cf * CFrame.new(0, 0.17, 0)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = -7.2 * (1 - S.ease.back(a))
		end)
		S.fx("uproot", { pos = Bp, r = 3 })
		S.say(u.model, "ALLA SPALLIERA!", c, 0.8)
		S.warn(P, 3.5, 0.8, c)
		-- spinta "da dietro": il colpo parte dal lato opposto alla rampa, cosi' lo spinge verso la spalliera
		local function pull(dmg, knock, up, text, size)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = text, c = c, size = size })
			S.show("smoke", P, { c = cW, n = 3 })
			S.hit(u, P - d * 2, 4, dmg * k, { knock = knock, up = up, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.35, function()
				S.say(rungs[NR], "CRIIIC...", cD, 0.6)
				S.anim(0.45, function(a)
					st.ang = -0.85 * S.ease.out(a)
				end)
			end },
			{ 0.7, function()
				st.speed = 14
				S.say(rungs[3], "PIOLI A RULLO!", cW, 0.8)
				S.show("glyphs", Bp + UP * 3, { tx = "R", c = cD, n = 5 })
			end },
			{ 0.8, function()
				pull(3, 10, 6, "SU!", 0.9)
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.4, function()
				st.speed = 26
				pull(3, 12, 9, "SU!", 1.1)
				S.warn(P + d * 0.5, 4, 0.6, c)
			end },
			{ 2.0, function()
				st.speed = 40
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "E VIA!", c = c, size = 1.5 })
				S.show("ring", Bp + UP * 2, { c = c, n = 3 })
				S.shake(Bp, 0.8)
				S.hit(u, P - d * 2.5, 5, 8 * k, { knock = 30, up = 22, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				st.speed = 0
				for i = 1, NR do
					S.fade(rungs[i], 0.4)
					S.fade(stripes[i], 0.4)
				end
				S.fade(posts[1], 0.4)
				S.fade(posts[2], 0.4)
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
				spalliera(ps, item)
			end, "spalliera")
		end,
	}
end
