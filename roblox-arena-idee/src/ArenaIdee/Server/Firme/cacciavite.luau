-- CACCIAVITE (stella H, mischia): le due punture rapide restano. Al primo colpo e poi ogni quattro, sopra
-- il nemico cala una vite gigante con un cacciavite giallo infilato nella testa (cerchio d'avviso).
-- La punta si pianta per terra e il cacciavite gira: "CRIC! CRIC! CRIC!", la vite affonda e il nemico
-- resta incollato sul posto. All'ultimo giro il cacciavite svita al contrario: "SVITATO!" e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 40, 45)
	local TURNS = { "CRIC!", "CRAC!", "CRIC!" }

	local function screw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local yellow = item.colors[1] or Color3.fromRGB(250, 210, 40)
		local steel = item.colors[2] or Color3.fromRGB(185, 190, 200)
		local fxc = G.fxColor(item.fx, yellow)
		local P = S.ground(G.pos(e))
		local R = 3.2
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		local VERT = CFrame.Angles(0, 0, math.pi / 2)
		local st = { y = 16, rot = 0 }
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.3, 1.3), color = steel, mat = "Metal", life = 3 })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), color = steel, mat = "Metal", life = 3 })
		local slot = S.part({ size = Vector3.new(3, 0.3, 0.5), color = DARK, life = 3 })
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.45, 0.45), color = steel, mat = "Metal", life = 3 })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3, 1.3), color = yellow, life = 3 })
		S.loop(function()
			if not grip.Parent then
				return false
			end
			local base = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.rot, 0)
			shaft.CFrame = base * CFrame.new(0, 3, 0) * VERT
			head.CFrame = base * CFrame.new(0, 6.2, 0) * VERT
			slot.CFrame = base * CFrame.new(0, 6.4, 0)
			bar.CFrame = base * CFrame.new(0, 8, 0) * VERT
			grip.CFrame = base * CFrame.new(0, 10.8, 0) * VERT
			return true
		end, 3)
		S.warn(P, R, 2.3, fxc)
		S.say(P + UP * 13, "UN GIRO DI VITE...", yellow, 0.8)
		S.anim(0.8, function(a)
			st.y = 16 - 16.5 * a * a
			st.rot = a * 3
		end, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.fx("thud", { pos = P, r = 2.5 })
			S.shake(P, 0.6)
			local _, list = S.hit(u, P, R, 4 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.5)
			end
		end)
		for i = 1, 3 do
			G.after(0.8 + i * 0.3, function()
				if not (u.alive and grip.Parent) then
					return
				end
				local y0 = st.y
				S.anim(0.25, function(a)
					st.rot = st.rot + 0.4
					st.y = y0 - 0.6 * a
				end)
				S.show("label", P + UP * 6 + Vector3.new(0, i * 0.6, 0), { tx = TURNS[i], c = steel, size = 0.8 })
				S.hit(u, P, R, 2.5 * k, { knock = 0, fx = item.fx, bag = w })
			end, "cacciavite giro")
		end
		G.after(2.2, function()
			if not (u.alive and grip.Parent) then
				return
			end
			S.anim(0.5, function(a)
				st.rot = st.rot - 0.6
				st.y = -2.3 + 14 * a
			end, function()
				S.fade(shaft, 0.3)
				S.fade(head, 0.3)
				S.fade(slot, 0.3)
				S.fade(bar, 0.3)
				S.fade(grip, 0.3)
			end)
			S.show("label", P + UP * 6, { tx = "SVITATO!", c = fxc, size = 1.3 })
			S.fx("uproot", { pos = P, r = 3 })
			S.hit(u, P, R, 6 * k, { knock = 30, up = 40, fx = item.fx, bag = w })
		end, "cacciavite svita")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			screw(ps, item, w)
		end,
	}
end
