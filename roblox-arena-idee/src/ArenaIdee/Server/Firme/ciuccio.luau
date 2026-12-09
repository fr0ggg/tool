-- CIUCCIO (stella S, buff): diventi piccolissimo e difficile da colpire, come sempre ("PICCOLO MA
-- FURBO!"). In piu' accanto al nemico piomba un CIUCCIO gigante che si pianta per terra con la tettarella,
-- come una ventosa. "CIUC... CIUC... CIUC!": a ogni ciucciata risucchia l'aria, e il nemico con lei, sempre
-- piu' forte (il cerchio grande e' l'avviso). Poi "PLOP!": si stacca da terra con un gran rimbalzo che
-- sbalza via chi gli sta attaccato, fa una capriola in aria e sparisce in uno sbuffo di borotalco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 190, 240)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local TEAT = Color3.fromRGB(255, 215, 150)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function suck(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKY
		local cR = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP).Unit
		local C = S.ground(P + side * 4.5)
		local L = 3.6
		local tip = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = TEAT, transp = 0.15, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.5, 1.5), color = TEAT, transp = 0.15, life = L })
		local shield = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 5.6, 5.6), color = cS, life = L })
		local button = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.2, 2.2), color = cR, life = L })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 3.4, 3.4), color = cR, life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.2, 2.2), color = cS, life = L })
		local st = { y = 16, sq = 0, flip = 0, wag = 0 }
		S.loop(function(dt, t)
			if not shield.Parent then
				return false
			end
			local base = S.face(C + UP * st.y, d) * CFrame.Angles(st.flip, 0, 0)
			local h = 1 - st.sq * 0.35
			tip.CFrame = base * CFrame.new(0, 1.2 * h, 0)
			neck.CFrame = base * CFrame.new(0, 2.3 * h, 0) * V
			shield.CFrame = base * CFrame.new(0, 3.1 * h, 0) * V
			button.CFrame = base * CFrame.new(0, 3.7 * h, 0) * V
			local RC = base * CFrame.new(0, 3.9 * h + 1.6, 0) * CFrame.Angles(0, math.sin(t * 4) * 0.3 + st.wag, 0)
			ring.CFrame = RC
			hole.CFrame = RC
			return u.alive
		end, L)
		S.say(u.model, "PICCOLO MA FURBO!", cS, 0.8)
		S.warn(C, 9, 1.1, c)
		S.anim(0.3, function(a)
			st.y = 16 * (1 - a * a)
		end, function()
			S.show("label", C + UP * 6, { tx = "CIUC!", c = cS, size = 0.9 })
			S.fx("thud", { pos = C, r = 3 })
		end)
		S.fx("vortex", { c = WHITE, pos = C + UP, r = 8, time = 1.7 })
		local PULLS = { 0.65, 1.1, 1.55 }
		for i = 1, 3 do
			G.after(PULLS[i], function()
				if not u.alive then
					return
				end
				S.say(button, (i == 3) and "CIUC!" or "CIUC...", cS, 0.4)
				S.anim(0.35, function(a)
					st.sq = math.sin(a * math.pi) * (0.4 + i * 0.15)
				end)
				S.show("glyphs", C + UP * 3, { tx = "~", c = WHITE, n = 4 + i * 2, mode = "swirl" })
				S.hit(u, C, 9, 2 * k, { knock = -(10 + i * 6), fx = item.fx, bag = bag })
			end, "ciuccio ciuc")
		end
		S.seq({
			{ 1.75, function()
				S.warn(C, 5.5, 0.7, c)
				S.anim(0.6, function(a)
					st.sq = 0.6 * a
					st.wag = math.sin(a * 30) * 0.4
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				st.sq = 0
				st.wag = 0
				S.show("label", C + UP * 7, { tx = "PLOP!", c = cS, size = 1.4 })
				S.fx("pop", { c = cR, pos = C + UP, r = 5 })
				S.hit(u, C, 5.5, 10 * k, { knock = 18, up = 30, fx = item.fx, bag = bag })
				S.anim(0.7, function(a)
					st.y = 9 * math.sin(a * math.pi * 0.85)
					st.flip = a * math.pi * 2
				end)
			end },
			{ 3.15, function()
				S.fx("poof", { c = WHITE, pos = C + UP * 5, r = 4 })
				for _, p in ipairs({ tip, neck, shield, button, ring, hole }) do
					S.fade(p, 0.25)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				suck(ps, item)
			end, "ciuccio")
		end,
	}
end
