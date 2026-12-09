-- PELLICCIA (stella R, buff): la coperta di pelo preistorica, soffice e calda, ti ripara e ti rimette in
-- sesto come sempre. In piu' te la avvolgi sulle spalle, "CHE CALDUCCIO!", e il pelo e' cosi' folto che i
-- colpi in volo che ti arrivano addosso SI PERDONO NEL PELO ("PERSO NEL PELO!"). Poi fai una grande
-- SCROLLATA, come un cane bagnato: dalla coperta partono batuffoli di pelo verso il nemico (il cerchio e'
-- l'avviso), "PUF! PUF! PUF!", uno in piu' per ogni colpo che il pelo aveva inghiottito, e l'ultimo
-- sbuffo "SOFFICE!" lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(245, 225, 190)
	local WARM = Color3.fromRGB(255, 190, 120)

	local function cozy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or Color3.fromRGB(150, 100, 60)
		local cL = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, WARM)
		local L = 3.2
		local cape = S.part({ size = Vector3.new(3.4, 3.4, 0.45), color = cF, mat = "Fabric", life = L })
		local fluff = {}
		for i = 1, 6 do
			fluff[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and cF or cL, mat = "Fabric", life = L })
		end
		local st = { flap = 0, eaten = 0, puff = 0 }
		S.loop(function(dt, t)
			if not (cape.Parent and u.alive and u.root) then
				return false
			end
			local cf = u.root.CFrame
			cape.CFrame = cf * CFrame.new(0, 0.6, 0.85) * CFrame.Angles(0.15 + st.flap, 0, 0) * CFrame.new(0, -0.6, 0)
			for i = 1, 6 do
				local a = (i - 1) / 5
				local s = 1 + st.puff * 0.25 + math.sin(t * 6 + i) * 0.08
				fluff[i].Size = Vector3.new(s, s, s)
				fluff[i].CFrame = cf * CFrame.new(-1.6 + 3.2 * a, 1.9 + math.sin(a * math.pi) * 0.25, 0.55 + st.flap * 1.5)
			end
			-- i colpi in volo vicino a te si perdono nel pelo (al massimo 3)
			if t < 1.6 and st.eaten < 3 then
				local list = S.projectiles(u, u.root.Position, 7)
				for i = 1, #list do
					if st.eaten < 3 then
						S.absorb(list[i])
						st.eaten = st.eaten + 1
						st.puff = st.eaten
						S.say(u.model, "PERSO NEL PELO!", cL, 0.6)
						S.show("props", u.model, { c = cL, n = 5, mode = "ball", dur = 0.4 })
					end
				end
			end
			return t < L
		end, L)
		S.say(u.model, "CHE CALDUCCIO!", WARM, 0.8)
		S.show("sparkle", u.model, { c = WARM, n = 8 })
		local e = S.enemy(u, 60)
		local O = G.pos(u)
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 16))
		S.warn(P, 3.8, 1.5, c)
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.say(u.model, "SCROLLATA!", cF, 0.7)
				S.anim(0.8, function(a)
					st.flap = math.sin(a * math.pi * 6) * 0.7 * (1 - a * 0.5)
				end, function()
					st.flap = 0
				end)
				S.warn(P, 3.8, 1.2, c)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				local n = 3 + st.eaten
				for i = 1, n do
					G.after((i - 1) * 0.14, function()
						if not (u.alive and u.root) then
							return
						end
						local from = u.root.Position + UP * 2
						local ang = i * 2.4
						local to = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.2 + UP * 0.8
						local tuft = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = (i % 2 == 0) and cF or cL, mat = "Fabric", life = 1.6, cf = CFrame.new(from) })
						S.fly(tuft, from, to, 0.45, 5, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * (5 + i * 0.4), { tx = "PUF!", c = cL, size = 0.8 })
							S.show("smoke", to, { c = cL, n = 4 })
							local dmg = (i <= 3) and 3 or 2.5
							S.hit(u, P, 3.8, dmg * k, { knock = 4, slow = 0.8, fx = item.fx, bag = bag })
							S.fade(tuft, 0.3)
						end)
					end, "pelliccia batuffolo")
				end
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.8, 3 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
				S.show("label", P + UP * 7, { tx = "SOFFICE!", c = WARM, size = 1.2 })
				S.show("confetti", P, { c = cL, c2 = cF, n = 10 })
			end },
			{ 2.8, function()
				S.fade(cape, 0.35)
				for i = 1, 6 do
					S.fade(fluff[i], 0.35)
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
			cozy(ps, item)
		end,
	}
end
