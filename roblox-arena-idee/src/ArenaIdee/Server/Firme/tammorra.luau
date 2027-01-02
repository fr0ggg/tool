-- TAMMORRA (stella K, throw): il tamburo a cornice lanciato come un frisbee che torna a ritmo resta. Al
-- primo lancio e poi ogni quarto vola sopra il nemico una TAMMORRA grande coi nastri rossi, che si ferma in
-- piedi, e una mano la batte a festa: "TUM-ta-ta! TUM-ta-ta!". A ogni TUM un'onda di suono scende a terra,
-- e intanto i sonagli di latta si staccano dalla cornice e gli ballano attorno in girotondo. All'ultimo
-- "E SALTA!" tutti i sonagli saltano insieme, e lui con loro, che gira tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local SKIN = Color3.fromRGB(240, 225, 190)
	local TIN = Color3.fromRGB(230, 200, 90)
	local RED = Color3.fromRGB(220, 40, 40)
	local HAND = Color3.fromRGB(235, 190, 150)
	local NJ = 6

	local function feast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local C = P + UP * 7
		local turn = CFrame.Angles(0, math.pi / 2, 0)
		local frame = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 6, 6), color = item.colors[1] or WOOD, mat = "Wood", life = 3.4 })
		local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.85, 5.4, 5.4), color = item.colors[2] or SKIN, mat = "Fabric", life = 3.4 })
		local hand = S.part({ size = Vector3.new(1.8, 2.2, 0.6), color = HAND, life = 3.4 })
		local rib1 = S.part({ size = Vector3.new(0.5, 3, 0.1), color = c, mat = "Fabric", life = 3.4 })
		local rib2 = S.part({ size = Vector3.new(0.5, 2.6, 0.1), color = c, mat = "Fabric", life = 3.4 })
		local jing = {}
		for i = 1, NJ do
			jing[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1, 1), color = TIN, mat = "Metal", life = 3.4 })
		end
		local st = { pos = G.pos(u) + UP * 3, wob = 0, hit = 0, off = 0, bob = 0, jump = 0, ring = 0 }
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			st.wob = st.wob * 0.85
			st.bob = st.bob * 0.88
			local f = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, math.sin(t * 7) * 0.08 + st.wob * 0.15)
			frame.CFrame = f * turn
			skin.CFrame = f * turn
			hand.CFrame = f * CFrame.new(1, -0.5, 1.6 - st.hit * 1.1) * CFrame.Angles(-0.4 + st.hit * 0.4, 0, 0)
			rib1.CFrame = f * CFrame.new(-2.2, -3.6, 0) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.3)
			rib2.CFrame = f * CFrame.new(-1.4, -3.9, 0) * CFrame.Angles(0, 0, math.sin(t * 9 + 1) * 0.3)
			for i = 1, NJ do
				local a = (i - 1) * math.pi * 2 / NJ + t * 2.4
				local home = f * CFrame.new(math.cos(a) * 3, math.sin(a) * 3, 0)
				local dance = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6 + UP * (1 + st.bob * 1.5 + st.jump * 6))
				local cf = home:Lerp(dance, st.ring)
				jing[i].CFrame = cf * CFrame.Angles(t * 6, 0, 0)
			end
			return true
		end, 3.4)
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(C, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
		end)
		S.say(u.model, "A RITMO!", c, 0.8)
		S.warn(P, 4.5, 1.0, c)
		local function beat(at, big)
			S.seq({ { at, function()
				if not u.alive then
					return
				end
				S.anim(0.14, function(a)
					st.hit = math.sin(a * math.pi)
				end)
				st.wob = big and 1 or 0.4
				st.bob = big and 1 or 0.5
				if big then
					S.show("ring", P + UP * 0.3, { c = c, r = 4.5 })
					S.show("label", C + UP * 4, { tx = "TUM!", c = c, size = 1 })
					S.hit(u, P, 4.5, 3 * k, { knock = 4, stun = 0.2, fx = item.fx, bag = w })
				else
					S.show("label", C + UP * 3.5, { tx = "ta", c = TIN, size = 0.6 })
				end
			end } })
		end
		S.seq({ { 0.5, function()
			S.anim(0.4, function(a)
				st.ring = S.ease.inOut(a)
			end)
		end } })
		beat(1.0, true)
		beat(1.2, false)
		beat(1.4, false)
		S.seq({ { 1.0, function()
			S.warn(P, 4.5, 1.4, c)
		end } })
		beat(1.65, true)
		beat(1.85, false)
		beat(2.05, false)
		S.seq({
			{ 2.4, function()
				if not u.alive then
					return
				end
				st.hit = 1
				st.wob = 1.5
				S.anim(0.45, function(a)
					st.jump = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 6, { tx = "E SALTA!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = c, c2 = TIN, n = 14 })
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 8, up = 30, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
			end },
			{ 2.9, function()
				S.fade(frame, 0.4)
				S.fade(skin, 0.4)
				S.fade(hand, 0.3)
				S.fade(rib1, 0.3)
				S.fade(rib2, 0.3)
				for i = 1, NJ do
					S.fade(jing[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.tamT or -10) < 3 then
				return
			end
			w.tamT = G.now()
			feast(ps, item, w)
		end,
	}
end
