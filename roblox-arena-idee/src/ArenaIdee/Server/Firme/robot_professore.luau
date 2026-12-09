-- ROBOT PROFESSORE (stella R, beam): il raggio delle equazioni che manda in tilt resta. In piu' a ogni uso
-- accanto al nemico spunta un PALLOTTOLIERE gigante e la voce gentile del professore: "CONTIAMO INSIEME!".
-- L'asta si allunga fin sopra la testa del nemico (il cerchio e' l'avviso) e le palline colorate scorrono
-- una alla volta, "UNO! DUE! TRE! QUATTRO!", e cascano giu' dall'ultima tacca: TOC in testa. La quinta e'
-- enorme: "...E CINQUE!", e alla fine il professore regala a tutti la stellina dorata: "BRAVISSIMI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 110, 60)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local BEADS = {
		Color3.fromRGB(240, 70, 70), Color3.fromRGB(255, 170, 40), Color3.fromRGB(250, 230, 60),
		Color3.fromRGB(90, 210, 100), Color3.fromRGB(80, 150, 255),
	}
	local NUM = { "UNO!", "DUE!", "TRE!", "QUATTRO!" }

	local function abacus(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		w.anT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 7
		local Y = 7
		local L = 3.3
		local post = S.part({ shape = "Cylinder", size = Vector3.new(Y, 0.5, 0.5), color = cW, mat = "Wood", cf = CFrame.new(Q + UP * (Y / 2 - Y)) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local foot = S.part({ size = Vector3.new(2.4, 0.5, 2.4), color = cW, mat = "Wood", cf = CFrame.new(Q + UP * 0.25), life = L })
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.25, 0.25), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		local beads = {}
		for i = 1, 5 do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BEADS[i], transp = 1, life = L })
		end
		local top = Q + UP * Y
		local tip = P + UP * Y - side * 0.6
		S.anim(0.3, function(a)
			post.CFrame = CFrame.new(Q + UP * (Y / 2 - Y * (1 - S.ease.back(a)))) * CFrame.Angles(0, 0, math.pi / 2)
		end, function()
			S.anim(0.25, function(a)
				local b = top:Lerp(tip, a)
				rod.Size = Vector3.new(math.max(0.5, (b - top).Magnitude), 0.25, 0.25)
				rod.CFrame = CFrame.lookAt((top + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
				for i = 1, 5 do
					beads[i].Transparency = 0
					beads[i].CFrame = CFrame.new(top - side * (0.3 + (5 - i) * 1.15))
				end
			end)
		end)
		S.say(u.model or foot, "CONTIAMO INSIEME!", c, 0.9)
		S.warn(P, 3.2, 0.75, c)
		for i = 1, 4 do
			G.after(0.55 + (i - 1) * 0.35, function()
				if not (beads[i].Parent and u.alive and w.item == item) then
					return
				end
				local from = beads[i].Position
				S.anim(0.18, function(a)
					beads[i].CFrame = CFrame.new(from:Lerp(tip, a))
				end, function()
					S.anim(0.18, function(a)
						beads[i].CFrame = CFrame.new(tip:Lerp(P + UP * 1.5, a * a))
					end, function()
						S.show("label", P + UP * (4 + i * 0.5), { tx = NUM[i], c = BEADS[i], size = 0.75 })
						S.hit(u, P, 3.2, 2 * k, { knock = 0, fx = item.fx, bag = bag })
						S.fly(beads[i], P + UP * 1.5, S.ground(P + side * (i - 2.5) * 1.5 - d * 2) + UP * 0.5, 0.35, 2, function()
							S.fade(beads[i], 0.4)
						end)
					end)
				end)
			end, "pallottoliere pallina")
		end
		S.seq({
			{ 1.95, function()
				if not (beads[5].Parent and u.alive and w.item == item) then
					return
				end
				S.warn(P, 4, 0.6, BEADS[5])
				S.say(foot, "...E CINQUE!", BEADS[5], 0.6)
				local from = beads[5].Position
				S.anim(0.4, function(a)
					local s = 1.1 + 2.6 * a
					beads[5].Size = Vector3.new(s, s, s)
					beads[5].CFrame = CFrame.new(from:Lerp(tip + UP * 1.5, a))
				end)
			end },
			{ 2.55, function()
				if not (beads[5].Parent and u.alive and w.item == item) then
					return
				end
				S.anim(0.15, function(a)
					beads[5].CFrame = CFrame.new((tip + UP * 1.5):Lerp(P + UP * 2, a * a))
				end, function()
					S.show("label", P + UP * 7, { tx = "TOC! BRAVISSIMI!", c = c, size = 1.2 })
					S.show("sparkle", P + UP * 3, { c = GOLD, c2 = Color3.new(1, 1, 1), n = 12 })
					S.hit(u, P, 4, 6 * k, { knock = 10, up = 14, stun = 0.5, fx = item.fx, bag = bag })
					S.fade(beads[5], 0.4)
					if u.alive then
						S.show("glyphs", G.pos(u) + UP * 3, { tx = "*", c = GOLD, n = 6, r = 1.5, dur = 0.8, mode = "rise" })
					end
				end)
			end },
			{ 2.9, function()
				for _, p in ipairs({ post, foot, rod }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.anT or 0) then
				return
			end
			abacus(ps, item, w)
		end,
	}
end
