-- UOMO ORCHESTRA (stella M, aura): il baccano attorno a te resta. In piu' ti spuntano addosso gli
-- strumenti: la grancassa sulla schiena col battente, i piatti alle ginocchia, l'armonica in bocca e il
-- cappello coi campanelli. Suoni il tuo numero e ogni nota vola dal nemico (cerchio d'avviso): "BUM!",
-- "CIAK!", "TUUU!". Poi il gran finale, "TUTTI INSIEME!": tutti gli strumenti suonano assieme e un'onda
-- di note lo spinge via, confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(235, 190, 60)
	local SKIN = Color3.fromRGB(245, 235, 215)
	local BEATS = { { 0.6, "BUM!" }, { 1.0, "CIAK!" }, { 1.4, "TUUU!" } }

	local function band(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local cG = item.colors[2] or BRASS
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 200))
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + S.dir(u, ps.aim) * 14))
		local T = 3.2
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.6, 2.6), color = cR, life = T })
		local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.4, 2.4), color = SKIN, mat = "Fabric", life = T })
		local mallet = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = SKIN, life = T })
		local cymL = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.3, 1.3), color = cG, mat = "Metal", life = T })
		local cymR = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.3, 1.3), color = cG, mat = "Metal", life = T })
		local harm = S.part({ size = Vector3.new(1, 0.25, 0.3), color = Color3.fromRGB(200, 205, 215), mat = "Metal", life = T })
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.4, 1.4), color = cR, life = T })
		local bell = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG, mat = "Metal", life = T })
		local st = { bum = 0, ciak = 1, tuu = 0 }
		S.loop(function(dt, t)
			if not drum.Parent or not (u.alive and u.root) then
				return false
			end
			local b = u.root.CFrame
			drum.CFrame = b * CFrame.new(0, 0.4, 1.3) * CFrame.Angles(0, math.pi / 2, 0)
			skin.CFrame = b * CFrame.new(0, 0.4, 1.95) * CFrame.Angles(0, math.pi / 2, 0)
			local sw = 0.9 - st.bum * 0.9
			mallet.CFrame = b * CFrame.new(0.6, 0.6 + sw * 0.7, 2.3 + sw * 0.6)
			local gap = 0.25 + 0.5 * st.ciak
			cymL.CFrame = b * CFrame.new(-gap, -1.7, -0.5)
			cymR.CFrame = b * CFrame.new(gap, -1.7, -0.5)
			harm.CFrame = b * CFrame.new(0, 1.3 + math.sin(t * 20) * 0.04 * st.tuu, -0.9)
			harm.Color = st.tuu > 0.5 and c or Color3.fromRGB(200, 205, 215)
			hat.CFrame = b * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bell.CFrame = b * CFrame.new(math.sin(t * 14) * 0.5, 4.3, 0)
			st.bum = math.max(0, st.bum - dt * 4)
			st.ciak = math.min(1, st.ciak + dt * 4)
			st.tuu = math.max(0, st.tuu - dt * 3)
			return t < T - 0.05
		end, T)
		S.say(u.model, "UNO, DUE, TRE... VIA!", cG, 0.6)
		S.warn(P, 4, 1.5, c)
		for i = 1, 3 do
			local bt = BEATS[i]
			G.after(bt[1] - 0.35, function()
				if not (u.alive and drum.Parent) then
					return
				end
				if i == 1 then
					st.bum = 1
				elseif i == 2 then
					st.ciak = 0
				else
					st.tuu = 1
				end
				local note = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i == 2) and cG or c, neon = true, life = 0.6 })
				S.fly(note, G.pos(u) + UP * 2, P + UP * 1.5, 0.35, 3, function()
					S.remove(note)
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + i * 0.6), { tx = bt[2], c = (i == 2) and cG or c, size = 0.9 })
					S.show("glyphs", P + UP * 1.5, { tx = "♪♫", c = c, c2 = cG, n = 4, mode = "burst", r = 3 })
					S.hit(u, P, 4, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				end)
			end, "orchestra nota")
		end
		S.seq({
			{ 1.6, function()
				S.warn(P, 6, 0.75, cG)
				S.say(u.model, "TUTTI INSIEME!", cG, 0.7)
			end },
			{ 2.0, function()
				st.bum = 1
				st.ciak = 0
				st.tuu = 1
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BUM-CIAK-TUUU!", c = c, size = 1.3 })
				S.show("ring", P + UP * 1, { c = cG, r = 6 })
				S.fx("pulse", { c = c, pos = P, r = 6 })
				S.shake(P, 0.7)
				local _, list = S.hit(u, P, 6, 7 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.5, 1, u)
				end
			end },
			{ 2.75, function()
				for _, p in ipairs({ drum, skin, mallet, cymL, cymR, harm, hat, bell }) do
					S.fade(p, 0.35)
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
			G.after(0.15, function()
				band(ps, item)
			end, "uomo orchestra")
		end,
	}
end
