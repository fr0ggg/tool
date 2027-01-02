-- FRAPPE' (stella E, arma forza): invece della solita aspirata pianti davanti a te una cannuccia gigante a
-- strisce. Un cerchio d'avviso, poi "SLUUURP!": un vortice bianco e rosa tira verso la cannuccia tutto
-- quello che c'e' attorno. Poi in cima alla cannuccia si gonfia una bolla di latte sempre piu' grossa
-- (secondo avviso): "BLOP!" scoppia, rispedisce lontano chi era stato risucchiato e lo lascia
-- appiccicoso e lento di latte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local MILK = Color3.fromRGB(250, 248, 240)

	local function slurp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cols = item.colors or {}
		local pink = G.fxColor(item.fx, cols[1] or PINK)
		local milk = cols[2] or MILK
		local R = 14 * math.clamp(item.size or 1, 0.8, 1.5)
		local d = S.dir(u, ps.aim)
		local at = S.ground(G.pos(u) + d * 6)
		item.ready = math.max(item.ready or 0, G.now() + 3.6)
		-- la cannuccia: tre tronchi a strisce un po' inclinati
		local straw = {}
		for i = 1, 3 do
			straw[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 1, 1), color = (i % 2 == 1) and pink or milk, life = 3.8 })
		end
		local function placeStraw(h)
			for i = 1, 3 do
				if straw[i].Parent then
					straw[i].CFrame = CFrame.new(at + UP * (h * (i - 0.5) / 3 * 6)) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0.15, 0, 0)
				end
			end
		end
		S.anim(0.4, function(a)
			placeStraw(S.ease.back(a))
		end)
		S.warn(at, R, 0.6, pink)
		S.say(u.model, "PRONTI...", pink, 0.6)
		local top = at + UP * 6.5
		-- 1) il vortice risucchia
		S.seq({
			{ 0.6, function()
				if not (u.alive and straw[1].Parent) then
					return
				end
				S.show("label", top + UP * 2, { tx = "SLUUURP!", c = pink, size = 1.3 })
				S.fx("vortex", { c = milk, pos = at, r = R, time = 1.4 })
				S.show("glyphs", at, { tx = "~", c = pink, n = 10, mode = "swirl", r = R * 0.7, dur = 1.4 })
				S.anim(1.4, function(a)
					if not (u.alive and straw[1].Parent) then
						return
					end
					local list = S.targets(u.team, at, R)
					for j = 1, #list do
						local t = list[j].u
						local v = G.flatDir(G.pos(t), at)
						if (G.pos(t) - at).Magnitude > 3 then
							G.knock(t, v * 22)
						end
					end
				end)
			end },
			-- 2) la bolla di latte si gonfia in cima (avviso)
			{ 2.0, function()
				if not (u.alive and straw[1].Parent) then
					return
				end
				S.warn(at, 7, 0.7, milk)
				S.say(top, "BLUB BLUB...", milk, 0.7)
				local bubble = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = milk, mat = "Glass", transp = 0.25, cf = CFrame.new(top), life = 1 })
				S.anim(0.7, function(a)
					if bubble.Parent then
						local s = 1 + 8 * a
						bubble.Size = Vector3.new(s, s, s)
						bubble.CFrame = CFrame.new(top + UP * (s * 0.3))
					end
				end, function()
					S.remove(bubble)
					if not u.alive then
						return
					end
					S.show("label", top + UP * 3, { tx = "BLOP!", c = milk, size = 1.5 })
					S.show("props", top, { mode = "ball", c = milk, c2 = pink, n = 14, r = 8, size = 0.6 })
					S.fx("pop", { c = milk, pos = top, r = 7 })
					local _, list = S.hit(u, at, 7, 9 * k, { knock = 85, up = 30, slow = 2, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.show("tint", list[j].u, { c = milk, dur = 1.8 })
						S.status(list[j].u, "sticky", 1.5, 1, u)
					end
				end)
			end },
			{ 3.0, function()
				for i = 1, 3 do
					if straw[i].Parent then
						S.fade(straw[i], 0.5)
					end
				end
			end },
		})
		return true
	end

	return {
		replaceUse = function(ps, item, w)
			if not w then
				return false
			end
			return slurp(ps, item, w)
		end,
	}
end
