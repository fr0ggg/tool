-- TRAPANO DEL VICINO (stella Q, aura): il baccano che non fa pensare nessuno resta. In piu' dietro al
-- nemico sale una PARETE di casa con l'orologio fermo sulle sette di domenica mattina. Da dietro il muro
-- arrivano "BZZZ!", "BRRRR!", "TRRRRRR!": a ogni ronzata la parete trema, le lancette saltano e un'onda di
-- rumore parte dal muro (ogni cerchio e' l'avviso), sempre piu' grande. Alla fine dal muro esce solo uno
-- sbuffo di polvere d'intonaco e una voce gentile: "FINITO! BUONA DOMENICA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLASTER = Color3.fromRGB(240, 230, 210)
	local CLOCK = Color3.fromRGB(250, 250, 250)
	local HAND = Color3.fromRGB(30, 30, 35)
	local PULSES = {
		{ 0.9, "BZZZ!", 3.6, 3 },
		{ 1.5, "BRRRR!", 4.4, 4 },
		{ 2.1, "TRRRRRR!", 5.2, 6 },
	}

	local function noise(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(80, 200, 90)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Wp = P + d * 3.5
		local C = P + d * 1
		local L = 3.6
		local wall = S.part({ size = Vector3.new(9, 7, 0.8), color = PLASTER, mat = "SmoothPlastic", life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 2.2), color = CLOCK, life = L })
		local hh = S.part({ size = Vector3.new(0.2, 0.6, 0.12), color = HAND, life = L })
		local mh = S.part({ size = Vector3.new(0.15, 0.9, 0.12), color = HAND, life = L })
		local st = { rise = 0, shake = 0, minute = 0, hour = math.pi * 7 / 6 }
		local base = CFrame.lookAt(Wp, Wp - d)
		S.loop(function(dt, t)
			if not wall.Parent then
				return false
			end
			local j = st.shake * math.sin(t * 60) * 0.25
			local cf = base * CFrame.new(j, -3.6 + 7.1 * st.rise, 0)
			wall.CFrame = cf
			local fc = cf * CFrame.new(0, 1.6, -0.5)
			face.CFrame = fc * CFrame.Angles(0, math.pi / 2, 0)
			hh.CFrame = fc * CFrame.new(0, 0, -0.15) * CFrame.Angles(0, 0, st.hour) * CFrame.new(0, 0.3, 0)
			mh.CFrame = fc * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, st.minute) * CFrame.new(0, 0.45, 0)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.out(a)
		end)
		S.say(Wp + UP * 8, "DOMENICA, ORE 7:00", HAND, 0.8)
		for i = 1, #PULSES do
			local pu = PULSES[i]
			G.after(pu[1] - 0.6, function()
				S.warn(C, pu[3], 0.6, c)
			end, "trapano avviso")
			G.after(pu[1], function()
				if not u.alive then
					return
				end
				st.shake = 1
				st.minute = st.minute - 0.8
				G.after(0.35, function()
					st.shake = 0
				end, "trapano fermo")
				S.show("label", Wp + UP * (7 + i), { tx = pu[2], c = c, size = 0.8 + i * 0.2 })
				S.show("ring", C + UP * 2, { c = c, r = pu[3], dur = 0.4 })
				local _, list = S.hit(u, C, pu[3], pu[4] * k, { knock = 6 + i * 3, fx = item.fx, bag = bag })
				for n = 1, #list do
					S.status(list[n].u, "confuse", 0.8)
				end
			end, "trapano ronzio")
		end
		G.after(2.2, function()
			S.warn(C, 4.5, 0.6, c)
		end, "trapano avviso polvere")
		G.after(2.8, function()
			if not u.alive then
				return
			end
			S.show("smoke", C + UP * 2, { c = PLASTER, n = 8 })
			S.show("props", Wp + UP * 2, { mode = "cube", c = PLASTER, n = 6, size = 0.3 })
			S.say(Wp + UP * 9, "FINITO! BUONA DOMENICA!", cG, 0.9)
			S.hit(u, C, 4.5, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				st.rise = 1 - a
			end)
			S.fade(wall, 0.5)
			S.fade(face, 0.5)
			S.fade(hh, 0.5)
			S.fade(mh, 0.5)
		end, "trapano fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				noise(ps, item)
			end, "trapano_del_vicino")
		end,
	}
end
