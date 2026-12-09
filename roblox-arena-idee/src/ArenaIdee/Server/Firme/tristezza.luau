-- TRISTEZZA (stella R, aura): una nuvoletta di pioggia ti segue e bagna e rallenta chi ti sta vicino, come
-- sempre. In piu' sopra di te arriva una NUVOLETTA GRIGIA tutta giu' di morale, "SNIF...", che pioviggina
-- con gli occhioni bassi. Tu la consoli con due carezze, "SU, SU!", e lei si fa bianca e rosa dalla gioia.
-- Contenta vola dal nemico (il cerchio e' l'avviso) e gli fa un acquazzone allegro, "PLIC! PLOC!", fino
-- allo "SPLASH!" finale. Poi le spunta un arcobalenino e ti saluta: "GRAZIE, ORA STO MEGLIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 150, 170)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local BLUSH = Color3.fromRGB(255, 150, 180)
	local RAIN = Color3.fromRGB(90, 160, 255)
	local BOW = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 200, 60), Color3.fromRGB(110, 210, 110), Color3.fromRGB(90, 160, 255), Color3.fromRGB(170, 110, 240) }
	local PUFF = { { 0, 0, 1.8 }, { 1.4, -0.3, 1.4 }, { -1.4, -0.3, 1.4 }, { 0.7, 0.8, 1.3 }, { -0.7, 0.8, 1.3 } }

	local function sad(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RAIN
		local c = G.fxColor(item.fx, cR)
		local L = 4.6
		local puffs, bow = {}, {}
		for i = 1, #PUFF do
			local d = PUFF[i][3] * 1.3
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(d, d, d), color = item.colors[1] or GREY, life = L })
		end
		local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.45, 0.25, 0.45), color = Color3.new(0.1, 0.1, 0.15), life = L }), S.part({ shape = "Ball", size = Vector3.new(0.45, 0.25, 0.45), color = Color3.new(0.1, 0.1, 0.15), life = L }) }
		for i = 1, #BOW do
			bow[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = BOW[i], neon = true, transp = 1, life = L })
		end
		local st = { pos = G.pos(u) + UP * 7, glad = 0, bow = 0 }
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			local bob = UP * math.sin(t * 3) * 0.3
			local cf = CFrame.new(st.pos + bob)
			for i = 1, #PUFF do
				puffs[i].CFrame = cf * CFrame.new(PUFF[i][1] * 1.3, PUFF[i][2] * 1.3, 0)
				puffs[i].Color = (item.colors[1] or GREY):Lerp(WHITE, st.glad)
			end
			-- occhi: bassi e schiacciati da tristi, tondi e su da contenti
			local eh = 0.25 + 0.3 * st.glad
			for j = 1, 2 do
				eyes[j].Size = Vector3.new(0.45, eh, 0.45)
				eyes[j].CFrame = cf * CFrame.new((j == 1) and -0.6 or 0.6, -0.2 + 0.4 * st.glad, -1.9)
			end
			for i = 1, #BOW do
				local th = math.pi * (i - 1) / (#BOW - 1)
				bow[i].CFrame = cf * CFrame.new(math.cos(th) * 2.6, 1 + math.sin(th) * 2.6, 0.5)
				bow[i].Transparency = 1 - st.bow
			end
			if st.glad < 0.5 then
				st.pos = G.pos(u) + UP * 7
			end
			return true
		end, L)
		S.say(puffs[1], "SNIF...", GREY, 1)
		S.show("smoke", st.pos - UP * 1.5, { c = cR, n = 3 })
		S.seq({
			{ 0.5, function()
				S.say(u.model, "SU, SU!", BLUSH, 0.8)
				S.show("sparkle", st.pos, { c = BLUSH, n = 5 })
				S.anim(0.5, function(a)
					st.glad = S.ease.out(a) * 0.9
				end)
			end },
			{ 0.95, function()
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				st.P = P
				st.glad = 1
				S.say(puffs[1], "EVVIVA!", BLUSH, 0.6)
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a))
				end)
				S.warn(P, 3.6, 1.0, c)
			end },
			{ 1.5, function()
				S.show("label", st.P + UP * 5, { tx = "PLIC!", c = cR, size = 0.9 })
				S.show("smoke", st.P + UP * 4, { c = cR, n = 4 })
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", st.P + UP * 5, { tx = "PLOC!", c = cR, size = 1 })
				S.hit(u, st.P, 3.6, 5 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(st.P, 4.4, 0.6, c)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("label", st.P + UP * 7, { tx = "SPLASH!", c = cR, size = 1.4 })
				S.fx("geyser", { c = cR, pos = st.P, r = 4 })
				S.hit(u, st.P, 4.4, 8 * k, { knock = 16, up = 12, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.anim(0.4, function(a)
					st.bow = a
				end)
				S.say(puffs[1], "GRAZIE, ORA STO MEGLIO!", BLUSH, 1.3)
				S.show("sparkle", st.pos, { c = WHITE, n = 6 })
			end },
			{ 4.1, function()
				for i = 1, #PUFF do
					S.fade(puffs[i], 0.4)
				end
				S.anim(0.4, function(a)
					st.bow = 1 - a
				end)
				S.fade(eyes[1], 0.4)
				S.fade(eyes[2], 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				sad(ps, item)
			end, "tristezza")
		end,
	}
end
