-- RACCHETTA DA TENNIS (stella R, shoot): le palline a raffica restano. Al primo colpo e poi ogni quattro la
-- racchetta diventa TELESCOPICA: si pianta dritta davanti a te e il manico si allunga verso il cielo,
-- "ALLUNGA... ALLUNGA...", mentre per terra si accende la corsia fino al nemico (l'avviso). Poi cade in
-- avanti come un albero: "TOOONG!", il piatto corde schiaccia il nemico e ne schizzano fuori le palline.
-- Il manico rientra con uno scatto: "...FORSE TROPPO LUNGA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(220, 240, 60)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local c2 = item.colors[2] or Color3.new(1, 1, 1)
		local c = G.fxColor(item.fx, c1)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = O + d * 1.5
		local HMAX = math.max(4, (P - B).Magnitude - 2.5)
		local L = 3.2
		local handle = S.part({ size = Vector3.new(0.6, 1, 0.6), color = Color3.fromRGB(60, 60, 65), life = L })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 5, 5), color = c1, life = L })
		local sA = S.part({ size = Vector3.new(0.45, 4.4, 0.15), color = c2, neon = true, life = L })
		local sB = S.part({ size = Vector3.new(0.45, 0.15, 4.4), color = c2, neon = true, life = L })
		local lane = S.part({ size = Vector3.new(1.2, 0.1, (P - B).Magnitude), color = c, neon = true, transp = 0.4,
			cf = CFrame.lookAt((B + P) / 2 + UP * 0.1, P + UP * 0.1), life = 1.5 })
		local st = { th = 0, h = 2 }
		S.loop(function()
			if not head.Parent then
				return false
			end
			local dir = UP * math.cos(st.th) + d * math.sin(st.th)
			local ax = d * math.cos(st.th) - UP * math.sin(st.th)
			handle.Size = Vector3.new(0.6, st.h, 0.6)
			handle.CFrame = CFrame.fromMatrix(B + dir * (st.h / 2 + 0.5), ax, dir)
			local hc = CFrame.fromMatrix(B + dir * (st.h + 3), ax, dir)
			head.CFrame = hc
			sA.CFrame = hc
			sB.CFrame = hc
			return true
		end, L)
		S.say(u.model, "ALLUNGA... ALLUNGA...", c1, 0.9)
		S.warn(P, 4, 1.4, c)
		S.anim(0.9, function(a)
			st.h = 2 + (HMAX - 2) * S.ease.out(a)
		end)
		S.seq({
			{ 0.95, function()
				S.anim(0.45, function(a)
					st.th = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TOOONG!", c = c1, size = 1.3 })
					S.show("props", P + UP * 1.5, { c = YELLOW, n = 7, mode = "ball" })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.35)
					S.line(u, B, P, 1.5, 4 * k, { knock = 6, fx = item.fx, bag = bag })
					S.hit(u, P, 4, 9 * k, { knock = 16, up = 12, stun = 0.5, fx = item.fx, bag = bag })
					S.fade(lane, 0.3)
				end)
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.h = HMAX + (2 - HMAX) * a
				end)
				if u.alive then
					S.say(u.model, "...FORSE TROPPO LUNGA.", c2, 0.8)
				end
			end },
			{ 2.6, function()
				for _, p in ipairs({ handle, head, sA, sB }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.telT or 0) then
				return
			end
			w.telT = G.now() + 3.5
			G.after(0.1, function()
				go(ps, item)
			end, "racchetta_tennis")
		end,
	}
end
