-- ANNAFFIARE (stella N, aura): l'annaffiata che fa rifiorire te e gli amici resta. In piu' tiri fuori
-- l'annaffiatoio e innaffi il nemico da lontano con un getto ad arco (cerchio azzurro): "CRESCI BENE!".
-- Lui METTE RADICI: gli spunta una margherita in testa e resta piantato li'. Ma tu continui a versare...
-- "TROPPA ACQUA!": sotto di lui si allarga una pozzanghera, la margherita si affloscia e "SPLOSH!" scivola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 165, 80)
	local WATER = Color3.fromRGB(90, 180, 245)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local YELLOW = Color3.fromRGB(255, 210, 50)

	local function act(ps, item)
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
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local can = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.5, 1.5), color = cG, mat = "Metal", life = L })
		local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.3, 0.3), color = cG, mat = "Metal", life = L })
		local drops = {}
		for i = 1, 8 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cW, mat = "Glass", transp = 0.2, life = L })
		end
		local stalk = S.part({ size = Vector3.new(0.2, 1.4, 0.2), color = cG, transp = 1, life = L })
		local core = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = YELLOW, transp = 1, life = L })
		local petals = {}
		for i = 1, 6 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.15, 1.1), color = WHITE, transp = 1, life = L })
		end
		local roots = {}
		for i = 1, 4 do
			roots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.3, 0.3), color = Color3.fromRGB(120, 85, 50), life = L })
		end
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.1, 0.1), color = cW, mat = "Glass", transp = 0.25, life = L })
		local st = { pour = true, flower = 0, droop = 0, root = 0, pud = 0 }
		S.loop(function(dt, t)
			if not can.Parent then
				return false
			end
			local me = G.pos(u)
			local d = G.flatDir(me, P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local hand = me + d * 1.8 + UP * 0.8
			can.CFrame = CFrame.lookAt(hand, hand + d) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0, 0, 0.4)
			local sTip = hand + d * 1.6 + UP * 0.5
			spout.CFrame = CFrame.lookAt((hand + sTip) / 2, sTip) * CFrame.Angles(0, math.pi / 2, 0)
			local goal = P + UP * 3
			for i = 1, 8 do
				local f = (t * 1.6 + i / 8) % 1
				drops[i].Transparency = st.pour and 0.2 or 1
				drops[i].CFrame = CFrame.new(sTip:Lerp(goal, f) + UP * (5 * 4 * f * (1 - f)))
			end
			local head = (e.alive and G.pos(e) or P) + UP * 3
			local show = (st.flower > 0.05) and 0 or 1
			stalk.Transparency = show
			core.Transparency = show
			local fs = st.flower
			stalk.CFrame = CFrame.new(head + UP * 0.7 * fs) * CFrame.Angles(st.droop, 0, 0)
			local top = head + UP * 1.4 * fs + Vector3.new(0, 0, -st.droop * 0.6)
			core.CFrame = CFrame.new(top)
			for i = 1, 6 do
				petals[i].Transparency = show
				petals[i].CFrame = CFrame.new(top) * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.Angles(-0.2 - st.droop, 0, 0) * CFrame.new(0, 0, -0.6 * fs)
			end
			local feet = S.ground(head)
			for i = 1, 4 do
				local a = i * math.pi / 2 + 0.4
				local len = 2.2 * st.root
				roots[i].Size = Vector3.new(math.max(0.1, len), 0.3, 0.3)
				local tip = feet + Vector3.new(math.cos(a), 0, math.sin(a)) * len
				roots[i].CFrame = CFrame.lookAt((feet + tip) / 2 + UP * 0.1, tip + UP * 0.1) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local D = 11 * st.pud
			puddle.Size = Vector3.new(0.15, math.max(0.1, D), math.max(0.1, D))
			puddle.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(u.model, "CRESCI BENE!", cG, 0.9)
		S.warn(P, 3.6, 0.8, c)
		G.after(0.8, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "RADICI!", c = cG, size = 1.1 })
			local _, list = S.hit(u, P, 3.6, 5 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.3, 1, u)
			end
			S.anim(0.35, function(a)
				st.flower = S.ease.back(a)
				st.root = a
			end)
			S.warn(P, 5.5, 1.1, c)
			S.anim(1.1, function(a)
				st.pud = a
			end)
		end, "annaffiare radici")
		G.after(1.15, function()
			if u.alive then
				S.say(G.pos(u) + UP * 6, "TROPPA ACQUA!", cW, 0.9)
				S.show("glyphs", P + UP * 4, { tx = "o", c = cW, mode = "rise", n = 6 })
				S.anim(0.7, function(a)
					st.droop = 1.2 * a
				end)
			end
		end, "annaffiare troppa")
		G.after(1.9, function()
			st.pour = false
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SPLOSH!", c = c, size = 1.3 })
			S.show("ring", P + UP * 0.3, { c = cW, r = 5.5, n = 2, dur = 0.5 })
			S.fx("geyser", { c = cW, pos = P, r = 4 })
			S.hit(u, P, 5.5, 8 * k, { knock = 26, slow = 2, fx = item.fx, bag = bag })
			st.root = 0
		end, "annaffiare splosh")
		G.after(2.4, function()
			S.fade(can, 0.4)
			S.fade(spout, 0.4)
			S.fade(stalk, 0.4)
			S.fade(core, 0.4)
			S.fade(puddle, 0.5)
			for i = 1, 8 do
				S.remove(drops[i])
			end
			for i = 1, 6 do
				S.fade(petals[i], 0.4)
			end
			for i = 1, 4 do
				S.remove(roots[i])
			end
		end, "annaffiare fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				act(ps, item)
			end, "annaffiare")
		end,
	}
end
