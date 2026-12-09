-- TUTINA DA DINOSAURO (stella Q, transform): chiudi la zip e diventi un dinosauro che morde, come sempre.
-- In piu' sopra il nemico cala il CAPPUCCIO della tutina, gigante e morbido, con gli occhi a bottone e i
-- dentini di feltro: "CAPPUCCIO SU!" (il cerchio avvisa). "GNAM!": si chiude su di lui come una bocca di
-- peluche e lo masticchia tutto confuso, "GNAM GNAM...", poi "PTUI!": lo sputa via in una nuvola di imbottitura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 190, 90)
	local YELLOW = Color3.fromRGB(255, 220, 70)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local DARK = Color3.fromRGB(30, 30, 30)

	local function go(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		local parts = {}
		local function mk(shape, size, color, mat)
			local p = S.part({ shape = shape, size = size, color = color, mat = mat or "Fabric", life = L })
			parts[#parts + 1] = p
			return p
		end
		local top = mk("Ball", Vector3.new(6.5, 4.5, 6.5), cG)
		local jaw = mk("Cylinder", Vector3.new(0.8, 6.5, 6.5), cG)
		local eyes, pupils, teeth, spikes = {}, {}, {}, {}
		for i = 1, 2 do
			eyes[i] = mk("Ball", Vector3.new(1.4, 1.4, 1.4), WHITE, "SmoothPlastic")
			pupils[i] = mk("Ball", Vector3.new(0.7, 0.7, 0.7), DARK, "SmoothPlastic")
		end
		for i = 1, 4 do
			teeth[i] = mk("Wedge", Vector3.new(0.6, 0.9, 0.6), WHITE)
		end
		for i = 1, 3 do
			spikes[i] = mk("Wedge", Vector3.new(0.4, 1.4, 1.6), cY)
		end
		local st = { y = 14, open = 0.9, wob = 0 }
		local F = CFrame.lookAt(P, P - d)
		S.loop(function()
			if not top.Parent then
				return false
			end
			local base = CFrame.new(P + UP * (0.4 + st.y)) * (F - F.Position) * CFrame.Angles(0, 0, st.wob)
			jaw.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			-- la parte di sopra si apre come una bocca (cerniera dietro)
			local hinge = base * CFrame.new(0, 0.4, 3) * CFrame.Angles(st.open, 0, 0)
			local cf = hinge * CFrame.new(0, 0.6, -3)
			top.CFrame = cf
			for i = 1, 2 do
				local sx = (i == 1) and -1.4 or 1.4
				eyes[i].CFrame = cf * CFrame.new(sx, 1.9, -2)
				pupils[i].CFrame = cf * CFrame.new(sx, 2, -2.6)
			end
			for i = 1, 4 do
				local a = (i - 2.5) * 0.45
				teeth[i].CFrame = cf * CFrame.new(math.sin(a) * 2.6, -0.5, -math.cos(a) * 2.6) * CFrame.Angles(math.pi, 0, 0)
			end
			for i = 1, 3 do
				spikes[i].CFrame = cf * CFrame.new(0, 2.4 - math.abs(i - 2) * 0.3, (i - 2) * 1.6)
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 5, "CAPPUCCIO SU!", cY, 0.8)
		S.warn(P, 4, 0.9, c)
		S.anim(0.8, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.open = 0.9 * (1 - a)
				end)
				S.show("label", P + UP * 7, { tx = "GNAM!", c = cG, size = 1.3 })
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.warn(P, 4, 1.2, c)
				S.anim(1, function(a)
					st.wob = math.sin(a * math.pi * 6) * 0.12
					st.open = 0.15 * math.abs(math.sin(a * math.pi * 4))
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.say(top, "GNAM GNAM...", cY, 0.7)
				S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.open = 1.1 * a
				end)
				S.show("label", P + UP * 8, { tx = "PTUI!", c = cY, size = 1.3 })
				S.show("props", P + UP * 2, { c = WHITE, n = 10, mode = "ball" })
				S.fx("poof", { c = WHITE, pos = P + UP * 2, r = 4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 40, up = 18, fx = item.fx, bag = bag })
			end },
			{ 2.35, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.35)
					end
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
				go(ps, item)
			end, "tutina_dinosauro")
		end,
	}
end
