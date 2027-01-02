-- CUFFIE ANTIRUMORE (stella Q, buff): silenzio totale, niente storditi e niente confusione, come sempre.
-- In piu' le cuffie gialle funzionano cosi' bene che ACCHIAPPANO i rumori: tutto attorno a te le parole
-- "BLA BLA", "CLANG!", "DRIIIN!", "BRUUUM!" volano dentro i padiglioni, che si gonfiano: "SILENZIO, PREGO!".
-- Poi le cuffie puntano il nemico (il cerchio e' l'avviso) e gli restituiscono tutto in un colpo solo:
-- "BRRRAAANG!", e lui resta frastornato. Tu invece: "AAAH... CHE PACE.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 30)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WORDS = { "BLA BLA", "CLANG!", "DRIIIN!", "BRUUUM!", "TOC TOC!" }
	local WCOL = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 120, 80), Color3.fromRGB(140, 255, 140), Color3.fromRGB(255, 120, 220), Color3.fromRGB(255, 230, 90) }

	local function absorb(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cY)
		local L = 3.4
		local cups = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.5, 1.5), color = cY, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.5, 1.5), color = cY, life = L }),
		}
		local band = S.part({ size = Vector3.new(2.6, 0.3, 0.4), color = cB, life = L })
		-- puff = quanto sono gonfi i padiglioni; wob = tremano perche' sono pieni
		local st = { puff = 0, wob = 0 }
		S.loop(function(dt, t)
			if not (band.Parent and u.root) then
				return false
			end
			local rc = u.root.CFrame
			local s = 1 + st.puff * 0.9 + math.sin(t * 25) * 0.08 * st.wob
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				cups[i].Size = Vector3.new(0.7 + 0.4 * st.puff, 1.5 * s, 1.5 * s)
				cups[i].CFrame = rc * CFrame.new(sg * (1.1 + 0.3 * st.puff), 2.1, 0)
			end
			band.CFrame = rc * CFrame.new(0, 3 + 0.4 * st.puff, 0)
			band.Size = Vector3.new(2.6 + 0.8 * st.puff, 0.3, 0.4)
			return u.alive
		end, L)
		S.say(u.model, "SILENZIO, PREGO!", cY, 0.7)
		-- i rumori arrivano da ogni parte e finiscono nei padiglioni
		local carriers = {}
		for i = 1, #WORDS do
			local a = i / #WORDS * math.pi * 2
			local from = G.pos(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * 11 + UP * (3 + (i % 2) * 2)
			local p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WCOL[i], neon = true, cf = CFrame.new(from), life = L })
			carriers[i] = p
			G.after(0.1 + i * 0.12, function()
				if not (p.Parent and u.alive) then
					return
				end
				S.say(p, WORDS[i], WCOL[i], 0.6)
				S.fly(p, from, cups[(i % 2) + 1].Position, 0.5, 1.5, function()
					p.Transparency = 1
					st.puff = math.min(1, st.puff + 0.2)
					S.show("label", G.pos(u) + UP * 5, { tx = "GLOMP!", c = WCOL[i], size = 0.6 })
				end)
			end, "cuffie rumore")
		end
		G.after(1.3, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				st.puff = 0
				return S.say(u.model, "AAAH... CHE PACE.", cY, 0.8)
			end
			local P = S.ground(G.pos(e))
			st.wob = 1
			S.say(u.model, "PIENE DI RUMORE!", cY, 0.6)
			S.warn(P, 4, 0.85, c)
			S.show("meter", G.pos(u) + UP * 5, { tx = "VOLUME", c = c, dur = 0.8 })
			G.after(0.65, function()
				if not u.alive then
					return
				end
				S.say(u.model, "TUTTO A TE!", cY, 0.5)
				for i = 1, #carriers do
					local p = carriers[i]
					if p.Parent then
						p.Transparency = 0
						S.fly(p, cups[(i % 2) + 1].Position, P + UP * (1.5 + i * 0.4), 0.2 + i * 0.02, 1)
					end
				end
				st.wob = 0
				S.anim(0.3, function(a)
					st.puff = 1 - a
				end)
			end, "cuffie spara")
			G.after(0.88, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BRRRAAANG!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = c, r = 6 })
				S.shake(P, 0.6)
				local n, list = S.hit(u, P, 4, 9 * k, { knock = 24, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
				end
				for i = 1, #carriers do
					S.fade(carriers[i], 0.3)
				end
			end, "cuffie bang")
			G.after(1.5, function()
				if u.alive then
					S.say(u.model, "AAAH... CHE PACE.", cY, 0.8)
				end
			end, "cuffie pace")
		end, "cuffie_antirumore")
		G.after(3, function()
			S.fade(cups[1], 0.3)
			S.fade(cups[2], 0.3)
			S.fade(band, 0.3)
		end, "cuffie via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				absorb(ps, item)
			end, "cuffie_antirumore")
		end,
	}
end
