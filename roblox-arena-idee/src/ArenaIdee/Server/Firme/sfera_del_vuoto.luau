-- SFERA DEL VUOTO (stella M, shoot): la pallina di nulla che insegue e ruba vita resta. Al primo tiro e poi
-- ogni tre fa il SOTTOVUOTO: sul nemico cala un sacchetto di plastica trasparente gigante con la sfera nera
-- come tappo (il cerchio e' l'avviso). La sfera risucchia l'aria, "FFFSSSHHT!", il sacchetto si stringe
-- addosso a lui e lo rallenta, arriva l'etichetta "SIGILLATO!"... ma era troppo pieno: "POP!", scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOID = Color3.fromRGB(25, 10, 45)
	local INDIGO = Color3.fromRGB(90, 60, 200)
	local PLASTIC = Color3.fromRGB(215, 230, 245)

	local function vacuum(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		w.vuotoT = G.now() + 2.8
		local k = S.mul(item)
		local cV = item.colors[1] or VOID
		local cI = item.colors[2] or INDIGO
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local L = 2.6
		local bag = S.part({ size = Vector3.new(6, 7, 6), color = PLASTIC, mat = "Glass", transp = 0.6, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.6, 1.6), color = PLASTIC, mat = "Glass", transp = 0.4, life = L })
		local orb = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cV, neon = true, life = L })
		local halo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.4, 3.4), color = cI, neon = true, transp = 0.4, life = L })
		local tag = S.part({ size = Vector3.new(2.6, 1.2, 0.1), color = Color3.fromRGB(255, 220, 80), transp = 1, life = L })
		-- drop = il sacchetto che cala, squeeze = quanto e' stretto, wob = tremolio prima dello scoppio
		local st = { drop = 0, squeeze = 0, wob = 0 }
		S.loop(function(dt, t)
			if not bag.Parent then
				return false
			end
			local s = 1 - 0.55 * st.squeeze
			local wob = 1 + math.sin(t * 40) * 0.05 * st.wob
			local W, H = 6 * s * wob, 7 * (1 - 0.3 * st.squeeze) * wob
			local base = P + UP * ((1 - st.drop) * 14)
			bag.Size = Vector3.new(W, H, W)
			bag.CFrame = CFrame.new(base + UP * (H / 2))
			neck.CFrame = CFrame.new(base + UP * (H + 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
			orb.CFrame = CFrame.new(base + UP * (H + 1.9)) * CFrame.Angles(0, t * 6, 0)
			halo.CFrame = CFrame.new(base + UP * (H + 1.9)) * CFrame.Angles(0, t * 4, math.pi / 2 + 0.3)
			tag.CFrame = CFrame.new(base + UP * (H * 0.55) + Vector3.new(0, 0, W / 2 + 0.06))
			return true
		end, L)
		S.anim(0.35, function(a)
			st.drop = S.ease.bounce(a)
		end)
		S.warn(P, 3.5, 0.9, c)
		S.say(P + UP * 11, "SOTTOVUOTO!", cI, 0.8)
		S.seq({
			{ 0.4, function()
				S.show("meter", P + UP * 9, { tx = "ARIA", c = cI, dur = 0.6 })
				S.show("glyphs", P + UP * 3, { tx = "~", c = cI, n = 8, mode = "swirl" })
				S.anim(0.5, function(a)
					st.squeeze = S.ease.inOut(a)
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FFFSSSHHT!", c = cI, size = 1 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
			end },
			{ 1.1, function()
				tag.Transparency = 0
				S.say(tag, "SIGILLATO!", Color3.fromRGB(255, 220, 80), 0.6)
				S.warn(P, 4.5, 0.65, c)
				S.anim(0.65, function(a)
					st.wob = a
					st.squeeze = 1 - 0.4 * a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "POP!", c = Color3.new(1, 1, 1), size = 1.5 })
				S.show("props", P + UP * 3, { c = PLASTIC, n = 10, mode = "wedge", dur = 0.6 })
				S.fx("pop", { c = cI, pos = P + UP * 3, r = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 30, up = 12, stun = 0.4, fx = item.fx, bag = w })
				bag.Transparency = 1
				neck.Transparency = 1
				tag.Transparency = 1
				S.fade(orb, 0.4)
				S.fade(halo, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.vuotoT or 0) then
				return
			end
			vacuum(ps, item, w)
		end,
	}
end
