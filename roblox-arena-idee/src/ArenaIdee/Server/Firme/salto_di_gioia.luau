-- SALTO DI GIOIA (stella O, aura): il salto che cura te e chi ti sta vicino resta. In piu' la gioia e'
-- CONTAGIOSA: sotto i piedi del nemico spunta una MOLLA arcobaleno (il cerchio avvisa) e lui, che lo voglia
-- o no, fa tre salti di gioia sempre piu' alti, "BOING! BOING! BOOOING!", gridando "YUPPI?!". Al terzo
-- ricade a pancia in giu' in mezzo ai coriandoli: "CHE GIOIA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 165, 60), Color3.fromRGB(255, 230, 70),
		Color3.fromRGB(90, 210, 100), Color3.fromRGB(80, 160, 255), Color3.fromRGB(190, 110, 255),
	}

	local function contagio(ps, item)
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
		local cY = item.colors[1] or Color3.fromRGB(255, 220, 60)
		local cP = item.colors[2] or Color3.fromRGB(255, 120, 190)
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local R = 3.6
		local L = 3.2
		-- la molla: anelli colorati + piattello in cima; st.h = altezza della molla
		local rings = {}
		for i = 1, #RAINBOW do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = RAINBOW[i], neon = true, life = L })
		end
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = cY, life = L })
		local st = { h = 0.2, wob = 0 }
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			for i = 1, #rings do
				local y = st.h * (i - 0.5) / #rings
				local x = math.sin(i * 1.7 + t * 9) * 0.25 * st.wob
				rings[i].CFrame = CFrame.new(P + UP * y + Vector3.new(x, 0, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			plate.CFrame = CFrame.new(P + UP * (st.h + 0.2)) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(P + UP * 6, "GIOIA CONTAGIOSA!", cY, 0.9)
		S.warn(P, R, 2.3, c)
		S.anim(0.4, function(a)
			st.h = 0.2 + 1.3 * S.ease.back(a)
		end)
		-- tre salti sempre piu' alti
		local jumps = { { 0.7, 3, 14, "BOING!" }, { 1.3, 3, 20, "BOING!" }, { 1.95, 4, 28, "BOOOING!" } }
		for j = 1, #jumps do
			local jp = jumps[j]
			G.after(jp[1] - 0.15, function()
				if not (u.alive and plate.Parent) then
					return
				end
				S.anim(0.15, function(a)
					st.h = 1.5 - 1.1 * a
				end, function()
					if not (u.alive and plate.Parent) then
						return
					end
					st.wob = 1
					S.anim(0.25, function(a)
						st.h = 0.4 + (1.6 + j * 0.5) * S.ease.elastic(a)
					end)
					S.show("label", P + UP * (5 + j), { tx = jp[4], c = RAINBOW[j * 2], size = 0.8 + j * 0.2 })
					local _, list = S.hit(u, P, R, jp[2] * k, { knock = 1, up = jp[3], fx = item.fx, bag = bag })
					for n = 1, #(list or {}) do
						if j == 1 then
							S.say(list[n].u.model or P, "YUPPI?!", cP, 0.8)
						end
					end
				end)
			end, "salto_di_gioia molla")
		end
		S.seq({
			{ 2.1, function()
				S.warn(P, R + 0.6, 0.6, c)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CHE GIOIA...", c = cY, size = 1.2 })
				S.show("confetti", P + UP * 2, { c = cY, c2 = cP, n = 16 })
				S.fx("thud", { pos = P, r = R })
				S.hit(u, P, R + 0.6, 6 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
				for i = 1, #rings do
					S.fade(rings[i], 0.4)
				end
				S.fade(plate, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			contagio(ps, item)
		end,
	}
end
